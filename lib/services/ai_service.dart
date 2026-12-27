import 'dart:convert';
import 'dart:io';

import '../models/models.dart';

class AiCallResult {
  const AiCallResult({
    required this.ok,
    required this.text,
    required this.latencyMs,
    this.tokensUsed = 0,
    this.statusCode,
  });

  final bool ok;
  final String text;
  final int latencyMs;
  final int tokensUsed;
  final int? statusCode;
}

class ExtractedFile {
  const ExtractedFile({
    required this.path,
    required this.content,
    required this.language,
  });

  final String path;
  final String content;
  final String language;
}

class AiService {
  AiService._();

  static Future<AiCallResult> generate({
    required ProviderConfig config,
    required String systemPrompt,
    required String userPrompt,
    int maxTokens = 1800,
    Duration timeout = const Duration(seconds: 45),
  }) async {
    final sw = Stopwatch()..start();
    final client = HttpClient()..connectionTimeout = timeout;

    try {
      if (config.provider == AiProvider.gemini) {
        return await _callGemini(
          client: client,
          config: config,
          systemPrompt: systemPrompt,
          userPrompt: userPrompt,
          maxTokens: maxTokens,
          sw: sw,
        );
      } else if (config.provider == AiProvider.claude) {
        return await _callClaude(
          client: client,
          config: config,
          systemPrompt: systemPrompt,
          userPrompt: userPrompt,
          maxTokens: maxTokens,
          sw: sw,
        );
      } else {
        return await _callOpenAiCompatible(
          client: client,
          config: config,
          systemPrompt: systemPrompt,
          userPrompt: userPrompt,
          maxTokens: maxTokens,
          sw: sw,
        );
      }
    } catch (e) {
      sw.stop();
      return AiCallResult(
        ok: false,
        text: 'Bağlantı hatası (${config.provider.shortLabel}): $e',
        latencyMs: sw.elapsedMilliseconds,
      );
    } finally {
      client.close(force: true);
    }
  }

  static Future<AiCallResult> testConnection(ProviderConfig config) async {
    return generate(
      config: config,
      systemPrompt: 'Sadece "BAĞLANDI" yaz.',
      userPrompt: 'ping',
      maxTokens: 20,
      timeout: const Duration(seconds: 15),
    );
  }

  static Future<AiCallResult> _callGemini({
    required HttpClient client,
    required ProviderConfig config,
    required String systemPrompt,
    required String userPrompt,
    required int maxTokens,
    required Stopwatch sw,
  }) async {
    final model = config.model.trim().isEmpty ? AiProvider.gemini.defaultModel : config.model.trim();
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=${config.apiKey.trim()}',
    );
    final req = await client.postUrl(uri);
    req.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
    req.write(jsonEncode({
      'system_instruction': {
        'parts': [
          {'text': systemPrompt}
        ],
      },
      'contents': [
        {
          'parts': [
            {'text': userPrompt}
          ],
        }
      ],
      'generationConfig': {
        'maxOutputTokens': maxTokens,
        'temperature': 0.5,
      },
    }));

    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    sw.stop();

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final candidates = json['candidates'] as List<dynamic>?;
      final parts = candidates?.firstOrNull?['content']?['parts'] as List<dynamic>?;
      final text = parts?.map((p) => p['text'] ?? '').join('') ?? '';
      final usage = json['usageMetadata'] as Map<String, dynamic>?;
      final totalTokens = (usage?['totalTokenCount'] as int?) ?? _estimateTokens(userPrompt + text);
      return AiCallResult(
        ok: true,
        text: text.trim(),
        latencyMs: sw.elapsedMilliseconds,
        tokensUsed: totalTokens,
        statusCode: res.statusCode,
      );
    }

    return AiCallResult(
      ok: false,
      text: _extractError(body, 'Gemini', res.statusCode),
      latencyMs: sw.elapsedMilliseconds,
      statusCode: res.statusCode,
    );
  }

  static Future<AiCallResult> _callClaude({
    required HttpClient client,
    required ProviderConfig config,
    required String systemPrompt,
    required String userPrompt,
    required int maxTokens,
    required Stopwatch sw,
  }) async {
    final model = config.model.trim().isEmpty ? AiProvider.claude.defaultModel : config.model.trim();
    final url = config.baseUrl.trim().isEmpty ? AiProvider.claude.defaultBaseUrl : config.baseUrl.trim();
    final uri = Uri.parse(url);
    final req = await client.postUrl(uri);
    req.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
    req.headers.set('x-api-key', config.apiKey.trim());
    req.headers.set('anthropic-version', '2023-06-01');
    req.write(jsonEncode({
      'model': model,
      'max_tokens': maxTokens,
      'system': systemPrompt,
      'messages': [
        {'role': 'user', 'content': userPrompt},
      ],
    }));

    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    sw.stop();

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final content = json['content'] as List<dynamic>?;
      final text = content
              ?.where((b) => b['type'] == 'text')
              .map((b) => b['text'] ?? '')
              .join('') ??
          '';
      final usage = json['usage'] as Map<String, dynamic>?;
      final tokens = ((usage?['input_tokens'] as int?) ?? 0) +
          ((usage?['output_tokens'] as int?) ?? 0);
      return AiCallResult(
        ok: true,
        text: text.trim(),
        latencyMs: sw.elapsedMilliseconds,
        tokensUsed: tokens > 0 ? tokens : _estimateTokens(userPrompt + text),
        statusCode: res.statusCode,
      );
    }

    return AiCallResult(
      ok: false,
      text: _extractError(body, 'Claude', res.statusCode),
      latencyMs: sw.elapsedMilliseconds,
      statusCode: res.statusCode,
    );
  }

  static Future<AiCallResult> _callOpenAiCompatible({
    required HttpClient client,
    required ProviderConfig config,
    required String systemPrompt,
    required String userPrompt,
    required int maxTokens,
    required Stopwatch sw,
  }) async {
    final model = config.model.trim().isEmpty ? config.provider.defaultModel : config.model.trim();
    final rawUrl = config.baseUrl.trim().isEmpty ? config.provider.defaultBaseUrl : config.baseUrl.trim();
    final uri = Uri.parse(rawUrl);
    final req = await client.postUrl(uri);
    req.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
    if (config.apiKey.trim().isNotEmpty) {
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer ${config.apiKey.trim()}');
    }
    if (config.provider == AiProvider.openrouter) {
      req.headers.set('HTTP-Referer', 'https://github.com/emir4456b5-arch/agentspace-mobile');
      req.headers.set('X-Title', 'AgentSpace Mobile');
    }

    req.write(jsonEncode({
      'model': model,
      'max_tokens': maxTokens,
      'temperature': 0.5,
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userPrompt},
      ],
    }));

    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    sw.stop();

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final choices = json['choices'] as List<dynamic>?;
      final text = (choices?.firstOrNull?['message']?['content'] as String?) ?? '';
      final usage = json['usage'] as Map<String, dynamic>?;
      final tokens = (usage?['total_tokens'] as int?) ?? _estimateTokens(userPrompt + text);
      return AiCallResult(
        ok: true,
        text: text.trim(),
        latencyMs: sw.elapsedMilliseconds,
        tokensUsed: tokens,
        statusCode: res.statusCode,
      );
    }

    return AiCallResult(
      ok: false,
      text: _extractError(body, config.provider.shortLabel, res.statusCode),
      latencyMs: sw.elapsedMilliseconds,
      statusCode: res.statusCode,
    );
  }

  static String _extractError(String body, String label, int code) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final err = json['error'];
      if (err is Map && err['message'] is String) {
        return '$label HTTP $code: ${err['message']}';
      }
      if (err is String) {
        return '$label HTTP $code: $err';
      }
    } catch (_) {}
    final short = body.length > 180 ? body.substring(0, 180) : body;
    return '$label HTTP $code: $short';
  }

  static int _estimateTokens(String s) => (s.length / 3.8).ceil().clamp(1, 200000);

  /// Extracts `<file path="foo/bar.dart">...</file>` blocks produced by AI agents.
  static List<ExtractedFile> extractFiles(String text) {
    final files = <ExtractedFile>[];
    final xmlRegex = RegExp(
      r'<file\s+path="([^"]+)"[^>]*>([\s\S]*?)<\/file>',
      multiLine: true,
    );
    for (final m in xmlRegex.allMatches(text)) {
      final path = (m.group(1) ?? '').trim();
      final content = (m.group(2) ?? '').trim();
      if (path.isNotEmpty && content.isNotEmpty) {
        files.add(ExtractedFile(
          path: path,
          content: content,
          language: _guessLanguage(path),
        ));
      }
    }
    return files;
  }

  static String _guessLanguage(String path) {
    final p = path.toLowerCase();
    if (p.endsWith('.dart')) return 'dart';
    if (p.endsWith('.kt')) return 'kotlin';
    if (p.endsWith('.ts') || p.endsWith('.tsx')) return 'typescript';
    if (p.endsWith('.js') || p.endsWith('.jsx')) return 'javascript';
    if (p.endsWith('.py')) return 'python';
    if (p.endsWith('.html')) return 'html';
    if (p.endsWith('.css')) return 'css';
    if (p.endsWith('.json')) return 'json';
    if (p.endsWith('.md')) return 'markdown';
    if (p.endsWith('.yaml') || p.endsWith('.yml')) return 'yaml';
    return 'text';
  }
}
