import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/ai_service.dart';
import '../services/storage_service.dart';

class OfficeController extends ChangeNotifier {
  OfficeController() {
    _initProviders();
    _seedInitialData();
    _restoreState();
    _startTicker();
  }

  final Random _rng = Random();
  Timer? _ticker;
  int _tickCount = 0;
  bool _autopilotRunningTask = false;

  int currentTab = 0;
  String selectedAgentId = 'nova';
  bool killSwitchActive = false;
  bool autoSwitchAccount = true;
  bool fullAccessMode = true;
  bool autopilotEnabled = false;
  bool isAssistantBusy = false;

  String companyName = 'Benim AI Şirketim';
  String companyMission =
      'Tek kişilik yapay zeka yazılım stüdyosu: uygulama, SaaS, otomasyon ve içerik üretimi.';

  ConnectionMode connectionMode = ConnectionMode.demo;
  AiProvider activeProvider = AiProvider.gemini;
  final Map<AiProvider, ProviderConfig> providerConfigs = {};

  String bridgeHost = '100.84.12.9:8787';
  String deviceToken = 'as_mob_7f9a2c41e8b3';
  bool bridgeConnected = false;

  final List<AgentModel> agents = [];
  final List<TaskItem> tasks = [];
  final List<ApprovalRequest> approvals = [];
  final List<TerminalLine> terminalLines = [];
  final List<ReportItem> reports = [];
  final List<ChatMessage> chatMessages = [];
  final List<WorkspaceFile> workspaceFiles = [];
  final List<MemoryRule> memoryRules = [];

  void _initProviders() {
    for (final p in AiProvider.values) {
      providerConfigs[p] = ProviderConfig(provider: p);
    }
  }

  String _nowHm() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  String _nowHms() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
  }

  void _seedInitialData() {
    agents.clear();
    agents.addAll([
      AgentModel(
        id: 'ada',
        name: 'Ada',
        role: 'Takım Lideri / CEO',
        department: 'Yönetim',
        engine: 'Claude / Gemini',
        provider: AiProvider.claude,
        shirtColor: const Color(0xFF8B5CF6),
        hairColor: const Color(0xFF1F2937),
        deskIndex: 0,
        isLeader: true,
        status: AgentStatus.working,
        currentTaskCode: 'DELEG-01',
        currentTaskTitle: 'Şirket planı & görev dağılımı',
        speechBubble: 'Patron emrini bekliyorum',
        systemPrompt:
            'Sen şirketin Takım Lideri ve ürün yöneticisisin. Verilen hedefi net alt-görevlere böl, ekipteki doğru uzmana ata ve sonucu Türkçe özetle.',
        tokensUsed: 182000,
        estimatedCost: 0.72,
        permissions: AgentPermissions(autoApprove: true),
      ),
      AgentModel(
        id: 'nova',
        name: 'Nova',
        role: 'Backend & API',
        department: 'Mühendislik',
        engine: 'DeepSeek / OpenAI',
        provider: AiProvider.deepseek,
        shirtColor: const Color(0xFF10B981),
        hairColor: const Color(0xFF451A03),
        deskIndex: 1,
        status: AgentStatus.working,
        currentTaskCode: 'TASK-API01',
        currentTaskTitle: 'API & veritabanı mimarisi',
        speechBubble: 'kod hazır!',
        systemPrompt:
            'Sen kıdemli Backend ve API geliştiricisisin. Temiz, güvenli, üretime hazır API/veritabanı kodu üretirsin.',
        tokensUsed: 124400,
        estimatedCost: 0.31,
      ),
      AgentModel(
        id: 'emre',
        name: 'Emre',
        role: 'Frontend & Mobil',
        department: 'Mühendislik',
        engine: 'Gemini / OpenAI',
        provider: AiProvider.gemini,
        shirtColor: const Color(0xFF38BDF8),
        hairColor: const Color(0xFF0F172A),
        deskIndex: 2,
        status: AgentStatus.idle,
        currentTaskTitle: 'görev bekliyor',
        systemPrompt:
            'Sen kıdemli Mobil (Flutter/Android) ve Web Frontend geliştiricisisin. Modern, responsive ve çalışan arayüz kodu üretirsin.',
        tokensUsed: 94800,
        estimatedCost: 0.19,
      ),
      AgentModel(
        id: 'rio',
        name: 'Rio',
        role: 'Araştırma & Büyüme',
        department: 'Büyüme',
        engine: 'OpenRouter / Grok',
        provider: AiProvider.openrouter,
        shirtColor: const Color(0xFFF59E0B),
        hairColor: const Color(0xFF3B0764),
        deskIndex: 3,
        status: AgentStatus.idle,
        currentTaskTitle: 'görev bekliyor',
        systemPrompt:
            'Sen pazar araştırma, ürün fikri, rakip analizi ve büyüme stratejistisin. Veriye dayalı aksiyon planları çıkarırsın.',
        tokensUsed: 42600,
        estimatedCost: 0.14,
      ),
      AgentModel(
        id: 'sol',
        name: 'Sol',
        role: 'QA & Otomasyon',
        department: 'Kalite',
        engine: 'Groq',
        provider: AiProvider.groq,
        shirtColor: const Color(0xFFEC4899),
        hairColor: const Color(0xFF27272A),
        deskIndex: 4,
        status: AgentStatus.idle,
        currentTaskTitle: 'görev bekliyor',
        systemPrompt:
            'Sen QA mühendisi ve test uzmanısın. Üretilen kodları inceler, hata risklerini bulur ve test senaryoları yazarsın.',
        tokensUsed: 26400,
        estimatedCost: 0.03,
      ),
    ]);

    memoryRules.clear();
    memoryRules.addAll([
      MemoryRule(
        id: 'mem-1',
        text: 'Tüm yanıtlar ve raporlar Türkçe, net ve aksiyon odaklı olsun.',
      ),
      MemoryRule(
        id: 'mem-2',
        text: 'Kod veya uygulama dosyası üretirken mutlaka <file path="dosya_adi.uzanti">...</file> etiketi kullan.',
      ),
      MemoryRule(
        id: 'mem-3',
        text: 'Her görev sonunda test ve doğrulama adımlarını kısaca belirt.',
      ),
    ]);

    tasks.clear();
    tasks.addAll([
      TaskItem(
        code: 'TASK-API01',
        title: 'Uygulama başlangıç şablonunu oluştur',
        description: 'Tek dosyalık modern HTML/JS görev yöneticisi mini uygulaması üret.',
        status: TaskStatus.pending,
        priority: TaskPriority.high,
        assignedAgentId: 'emre',
        subtaskProgress: '0/1',
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      TaskItem(
        code: 'TASK-MKT01',
        title: 'İlk ürün lansman planını çıkar',
        description: 'Hedef kitle, fiyatlandırma ve ilk 7 günlük sosyal medya stratejisini yaz.',
        status: TaskStatus.pending,
        priority: TaskPriority.medium,
        assignedAgentId: 'rio',
        subtaskProgress: '0/1',
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
    ]);

    workspaceFiles.clear();
    workspaceFiles.add(
      WorkspaceFile(
        id: 'file-welcome',
        path: 'README.md',
        language: 'markdown',
        createdBy: 'Ada',
        taskCode: 'INIT',
        createdAt: DateTime.now(),
        content: '''# $companyName

> $companyMission

## Nasıl Kullanılır?
1. **Cihaz → API Anahtar Kasası** bölümünden dilediğin AI anahtarını ekle (Gemini, Claude, OpenAI, Groq, DeepSeek, OpenRouter, Grok, Mistral veya Özel/Ollama).
2. **Asistan** sekmesinden Lider **Ada**'ya hedefini yaz (örnek: *"Bana koyu temalı bir TODO web uygulaması yap"*).
3. Ekip arkadaşların görevi **gerçek AI API** ile çalıştırır ve ürettiği tüm dosyaları bu **Dosyalar** klasörüne kaydeder!
4. **Otopilot** açıldığında bekleyen görevler sırayla otomatik işlenir.
''',
      ),
    );

    terminalLines.clear();
    terminalLines.addAll([
      TerminalLine(
        agentId: 'ada',
        text: 'agentspace company init --name "$companyName"',
        kind: LineKind.command,
        time: _nowHms(),
      ),
      TerminalLine(
        agentId: 'ada',
        text: 'PASS 5 çalışan ve ${memoryRules.length} hafıza kuralı yüklendi',
        kind: LineKind.pass,
        time: _nowHms(),
      ),
      TerminalLine(
        agentId: 'nova',
        text: 'INFO API anahtarı eklendiğinde gerçek LLM yürütme otomatik devreye girer.',
        kind: LineKind.info,
        time: _nowHms(),
      ),
    ]);

    reports.clear();
    chatMessages.clear();
    chatMessages.add(
      ChatMessage(
        id: 'msg-1',
        sender: 'Ada · Takım Lideri',
        text:
            'Hoş geldin patron! Tek kişilik AI şirketimiz hazır. Cihaz sekmesinden herhangi bir AI API anahtarı (Gemini, Claude, OpenAI, Groq, DeepSeek, OpenRouter, Grok, Mistral, Ollama) ekleyip bana hedefini yaz — ekibimiz gerçek uygulama ve dosyalar üretsin!',
        isUser: false,
        time: _nowHm(),
      ),
    );
  }

  Future<void> _restoreState() async {
    final raw = await StorageService.loadState();
    if (raw == null || raw.isEmpty) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      companyName = json['companyName'] as String? ?? companyName;
      companyMission = json['companyMission'] as String? ?? companyMission;
      fullAccessMode = json['fullAccessMode'] as bool? ?? fullAccessMode;
      autopilotEnabled = json['autopilotEnabled'] as bool? ?? autopilotEnabled;
      bridgeHost = json['bridgeHost'] as String? ?? bridgeHost;
      deviceToken = json['deviceToken'] as String? ?? deviceToken;

      final modeName = json['connectionMode'] as String?;
      if (modeName != null) {
        connectionMode = ConnectionMode.values.firstWhere(
          (e) => e.name == modeName,
          orElse: () => ConnectionMode.demo,
        );
      }

      final activeP = json['activeProvider'] as String?;
      if (activeP != null) {
        activeProvider = AiProvider.values.firstWhere(
          (e) => e.name == activeP,
          orElse: () => AiProvider.gemini,
        );
      }

      final savedProviders = json['providers'] as List<dynamic>?;
      if (savedProviders != null) {
        for (final item in savedProviders) {
          final cfg = ProviderConfig.fromJson(item as Map<String, dynamic>);
          providerConfigs[cfg.provider] = cfg;
        }
      }

      final savedAgents = json['agents'] as List<dynamic>?;
      if (savedAgents != null && savedAgents.isNotEmpty) {
        agents
          ..clear()
          ..addAll(savedAgents.map((e) => AgentModel.fromJson(e as Map<String, dynamic>)));
        selectedAgentId = agents.first.id;
      }

      final savedTasks = json['tasks'] as List<dynamic>?;
      if (savedTasks != null) {
        tasks
          ..clear()
          ..addAll(savedTasks.map((e) => TaskItem.fromJson(e as Map<String, dynamic>)));
      }

      final savedReports = json['reports'] as List<dynamic>?;
      if (savedReports != null) {
        reports
          ..clear()
          ..addAll(savedReports.map((e) => ReportItem.fromJson(e as Map<String, dynamic>)));
      }

      final savedFiles = json['workspaceFiles'] as List<dynamic>?;
      if (savedFiles != null && savedFiles.isNotEmpty) {
        workspaceFiles
          ..clear()
          ..addAll(savedFiles.map((e) => WorkspaceFile.fromJson(e as Map<String, dynamic>)));
      }

      final savedMemory = json['memoryRules'] as List<dynamic>?;
      if (savedMemory != null && savedMemory.isNotEmpty) {
        memoryRules
          ..clear()
          ..addAll(savedMemory.map((e) => MemoryRule.fromJson(e as Map<String, dynamic>)));
      }

      notifyListeners();
    } catch (_) {
      // Ignore corrupt saved state
    }
  }

  Future<void> persistState() async {
    final payload = {
      'companyName': companyName,
      'companyMission': companyMission,
      'fullAccessMode': fullAccessMode,
      'autopilotEnabled': autopilotEnabled,
      'connectionMode': connectionMode.name,
      'activeProvider': activeProvider.name,
      'bridgeHost': bridgeHost,
      'deviceToken': deviceToken,
      'providers': providerConfigs.values.map((e) => e.toJson()).toList(),
      'agents': agents.map((e) => e.toJson()).toList(),
      'tasks': tasks.map((e) => e.toJson()).toList(),
      'reports': reports.map((e) => e.toJson()).toList(),
      'workspaceFiles': workspaceFiles.map((e) => e.toJson()).toList(),
      'memoryRules': memoryRules.map((e) => e.toJson()).toList(),
    };
    await StorageService.saveState(jsonEncode(payload));
  }

  void _startTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 5), (_) {
      if (killSwitchActive) return;
      _tickCount++;

      // Autopilot: automatically execute pending tasks
      if (autopilotEnabled && !_autopilotRunningTask && !isAssistantBusy) {
        final next = tasks.where((t) => t.status == TaskStatus.pending).firstOrNull;
        if (next != null) {
          _autopilotRunningTask = true;
          runTaskWithAi(next.code).whenComplete(() => _autopilotRunningTask = false);
        }
      }

      final workingAgents = agents.where((a) => a.status == AgentStatus.working).toList();
      if (workingAgents.isEmpty) return;

      final agent = workingAgents[_tickCount % workingAgents.length];
      final bubbles = ['çalışıyor...', 'analizde', 'kod hazır', 'kontrol', 'hazır ✓'];
      if (_tickCount % 2 == 0) {
        agent.speechBubble = bubbles[_rng.nextInt(bubbles.length)];
        notifyListeners();
      }
    });
  }

  // ---- Getters ----

  int get configuredProviderCount =>
      providerConfigs.values.where((c) => c.enabled && c.isConfigured).length;

  bool get hasAnyRealApiKey => configuredProviderCount > 0;

  ProviderConfig? resolveConfigForAgent(AgentModel? agent) {
    if (agent != null) {
      final preferred = providerConfigs[agent.provider];
      if (preferred != null && preferred.enabled && preferred.isConfigured) {
        if (agent.customModel != null && agent.customModel!.trim().isNotEmpty) {
          return ProviderConfig(
            provider: preferred.provider,
            apiKey: preferred.apiKey,
            model: agent.customModel!.trim(),
            baseUrl: preferred.baseUrl,
            enabled: preferred.enabled,
          );
        }
        return preferred;
      }
    }
    final active = providerConfigs[activeProvider];
    if (active != null && active.enabled && active.isConfigured) return active;
    for (final c in providerConfigs.values) {
      if (c.enabled && c.isConfigured) return c;
    }
    return null;
  }

  AgentModel? getAgent(String id) {
    for (final a in agents) {
      if (a.id == id) return a;
    }
    return null;
  }

  AgentModel get leaderAgent =>
      agents.where((a) => a.isLeader).firstOrNull ?? agents.first;

  AgentModel get selectedAgent => getAgent(selectedAgentId) ?? agents.first;

  int get workingCount => agents.where((a) => a.status == AgentStatus.working).length;

  int get totalTokens => agents.fold<int>(0, (sum, a) => sum + a.tokensUsed);

  double get totalCost => agents.fold<double>(0, (sum, a) => sum + a.estimatedCost);

  String get formattedTotalTokens {
    final t = totalTokens;
    if (t >= 1000000) return '${(t / 1000000).toStringAsFixed(2)}M';
    if (t >= 1000) return '${(t / 1000).toStringAsFixed(1)}K';
    return '$t';
  }

  List<TerminalLine> get selectedAgentLines =>
      terminalLines.where((l) => l.agentId == selectedAgentId).toList();

  String _memoryContext() {
    final active = memoryRules.where((m) => m.enabled).map((m) => '- ${m.text}').join('\n');
    return 'Şirket: $companyName\nMisyon: $companyMission\nKurallar:\n$active';
  }

  void _log(String agentId, String text, LineKind kind) {
    terminalLines.add(TerminalLine(agentId: agentId, text: text, kind: kind, time: _nowHms()));
    if (terminalLines.length > 220) terminalLines.removeAt(0);
  }

  // ---- Navigation & Basic Controls ----

  void setTab(int index) {
    currentTab = index;
    notifyListeners();
  }

  void selectAgent(String id, {bool openWorkTab = false}) {
    selectedAgentId = id;
    if (openWorkTab) currentTab = 1;
    notifyListeners();
  }

  void setFullAccessMode(bool value) {
    fullAccessMode = value;
    persistState();
    notifyListeners();
  }

  void setAutopilot(bool value) {
    autopilotEnabled = value;
    _log(
      leaderAgent.id,
      value ? 'PASS otopilot AÇILDI · bekleyen görevler otomatik işlenecek' : 'WARN otopilot kapatıldı',
      value ? LineKind.pass : LineKind.warn,
    );
    persistState();
    notifyListeners();
  }

  void setKillSwitch(bool value) {
    killSwitchActive = value;
    if (value) autopilotEnabled = false;
    for (final a in agents) {
      if (value && a.status == AgentStatus.working) {
        a.status = AgentStatus.paused;
        a.speechBubble = 'kill-switch!';
      } else if (!value && a.status == AgentStatus.paused) {
        a.status = AgentStatus.idle;
        a.speechBubble = 'hazır';
      }
    }
    notifyListeners();
  }

  void updateCompanyInfo({required String name, required String mission}) {
    companyName = name.trim().isEmpty ? 'Benim AI Şirketim' : name.trim();
    companyMission = mission.trim();
    persistState();
    notifyListeners();
  }

  // ---- Multi-Provider API Vault ----

  void saveProviderConfig(ProviderConfig config) {
    providerConfigs[config.provider] = config;
    if (config.isConfigured) {
      connectionMode = ConnectionMode.byoKey;
      activeProvider = config.provider;
    }
    persistState();
    notifyListeners();
  }

  Future<AiCallResult> testProvider(AiProvider provider) async {
    final cfg = providerConfigs[provider];
    if (cfg == null) {
      return const AiCallResult(ok: false, text: 'Sağlayıcı bulunamadı.', latencyMs: 0);
    }
    final res = await AiService.testConnection(cfg);
    cfg.lastTestStatus = res.ok ? 'OK' : 'ERR';
    cfg.lastLatencyMs = res.latencyMs;
    persistState();
    notifyListeners();
    return res;
  }

  // ---- Hire / Edit / Fire Agents & Templates ----

  void hireAgent({
    required String name,
    required String role,
    required String department,
    required AiProvider provider,
    String? model,
    String? systemPrompt,
    Color? shirtColor,
    AgentPermissions? permissions,
    bool isLeader = false,
  }) {
    final palette = [
      const Color(0xFF10B981),
      const Color(0xFF38BDF8),
      const Color(0xFFF59E0B),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF14B8A6),
      const Color(0xFFF97316),
    ];
    final id = '${name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')}_${_rng.nextInt(999)}';
    final agent = AgentModel(
      id: id,
      name: name.trim(),
      role: role.trim(),
      department: department.trim().isEmpty ? 'Ürün' : department.trim(),
      engine: provider.shortLabel,
      provider: provider,
      customModel: (model ?? '').trim().isEmpty ? null : model!.trim(),
      systemPrompt: systemPrompt?.trim().isNotEmpty == true
          ? systemPrompt!.trim()
          : 'Sen ${companyName} şirketinde $role rolünde çalışan uzman yapay zekasın. Türkçe, net ve aksiyon odaklı çalış.',
      shirtColor: shirtColor ?? palette[agents.length % palette.length],
      hairColor: const Color(0xFF1E293B),
      deskIndex: agents.length,
      isLeader: isLeader,
      permissions: permissions ?? AgentPermissions(autoApprove: fullAccessMode),
    );
    agents.add(agent);
    _log(agent.id, 'PASS işe alındı -> ${agent.name} (${agent.role} · ${agent.engine})', LineKind.pass);
    persistState();
    notifyListeners();
  }

  void updateAgentProvider(String agentId, AiProvider provider, {String? customModel}) {
    final a = getAgent(agentId);
    if (a == null) return;
    a.provider = provider;
    a.engine = provider.shortLabel;
    a.customModel = (customModel ?? '').trim().isEmpty ? null : customModel!.trim();
    persistState();
    notifyListeners();
  }

  void removeAgent(String agentId) {
    if (agents.length <= 1) return;
    final idx = agents.indexWhere((a) => a.id == agentId);
    if (idx == -1) return;
    final removed = agents.removeAt(idx);
    if (selectedAgentId == agentId) {
      selectedAgentId = agents.first.id;
    }
    _log(leaderAgent.id, 'WARN ${removed.name} ekipten çıkarıldı', LineKind.warn);
    persistState();
    notifyListeners();
  }

  void applyTeamTemplate(String templateKey) {
    agents.clear();
    if (templateKey == 'mobile') {
      agents.addAll([
        AgentModel(
          id: 'ada',
          name: 'Ada',
          role: 'Mobil Lead / PM',
          department: 'Yönetim',
          engine: 'Claude',
          provider: AiProvider.claude,
          shirtColor: const Color(0xFF8B5CF6),
          hairColor: const Color(0xFF1F2937),
          deskIndex: 0,
          isLeader: true,
        ),
        AgentModel(
          id: 'kaan',
          name: 'Kaan',
          role: 'Flutter & Android',
          department: 'Mobil',
          engine: 'Gemini',
          provider: AiProvider.gemini,
          shirtColor: const Color(0xFF10B981),
          hairColor: const Color(0xFF0F172A),
          deskIndex: 1,
        ),
        AgentModel(
          id: 'deniz',
          name: 'Deniz',
          role: 'UI/UX Tasarım',
          department: 'Tasarım',
          engine: 'OpenAI',
          provider: AiProvider.openai,
          shirtColor: const Color(0xFF38BDF8),
          hairColor: const Color(0xFF451A03),
          deskIndex: 2,
        ),
        AgentModel(
          id: 'sol',
          name: 'Sol',
          role: 'QA & APK Test',
          department: 'Kalite',
          engine: 'Groq',
          provider: AiProvider.groq,
          shirtColor: const Color(0xFFEC4899),
          hairColor: const Color(0xFF27272A),
          deskIndex: 3,
        ),
        AgentModel(
          id: 'mert',
          name: 'Mert',
          role: 'Play Store / ASO',
          department: 'Büyüme',
          engine: 'DeepSeek',
          provider: AiProvider.deepseek,
          shirtColor: const Color(0xFFF59E0B),
          hairColor: const Color(0xFF3B0764),
          deskIndex: 4,
        ),
      ]);
    } else if (templateKey == 'agency') {
      agents.addAll([
        AgentModel(
          id: 'ada',
          name: 'Ada',
          role: 'Ajans Direktörü',
          department: 'Yönetim',
          engine: 'Gemini',
          provider: AiProvider.gemini,
          shirtColor: const Color(0xFF8B5CF6),
          hairColor: const Color(0xFF1F2937),
          deskIndex: 0,
          isLeader: true,
        ),
        AgentModel(
          id: 'zeynep',
          name: 'Zeynep',
          role: 'Metin Yazarı',
          department: 'İçerik',
          engine: 'Claude',
          provider: AiProvider.claude,
          shirtColor: const Color(0xFFEC4899),
          hairColor: const Color(0xFF451A03),
          deskIndex: 1,
        ),
        AgentModel(
          id: 'rio',
          name: 'Rio',
          role: 'SEO & Araştırma',
          department: 'Büyüme',
          engine: 'Grok',
          provider: AiProvider.grok,
          shirtColor: const Color(0xFFF59E0B),
          hairColor: const Color(0xFF0F172A),
          deskIndex: 2,
        ),
        AgentModel(
          id: 'emre',
          name: 'Emre',
          role: 'Sosyal Medya',
          department: 'Pazarlama',
          engine: 'Groq',
          provider: AiProvider.groq,
          shirtColor: const Color(0xFF38BDF8),
          hairColor: const Color(0xFF27272A),
          deskIndex: 3,
        ),
      ]);
    } else {
      _seedInitialData();
      persistState();
      notifyListeners();
      return;
    }
    selectedAgentId = agents.first.id;
    _log(leaderAgent.id, 'PASS şablon uygulandı: $templateKey (${agents.length} ajan)', LineKind.pass);
    persistState();
    notifyListeners();
  }

  // ---- Memory Rules ----

  void addMemoryRule(String text, {String scope = 'Şirket Geneli'}) {
    final t = text.trim();
    if (t.isEmpty) return;
    memoryRules.add(MemoryRule(id: 'mem-${DateTime.now().millisecondsSinceEpoch}', text: t, scope: scope));
    persistState();
    notifyListeners();
  }

  void toggleMemoryRule(String id) {
    final rule = memoryRules.where((m) => m.id == id).firstOrNull;
    if (rule == null) return;
    rule.enabled = !rule.enabled;
    persistState();
    notifyListeners();
  }

  void removeMemoryRule(String id) {
    memoryRules.removeWhere((m) => m.id == id);
    persistState();
    notifyListeners();
  }

  // ---- Approvals ----

  void approveRequest(String approvalId) {
    final idx = approvals.indexWhere((a) => a.id == approvalId);
    if (idx == -1) return;
    final req = approvals.removeAt(idx);
    final agent = getAgent(req.agentId);
    if (agent != null) {
      agent.status = AgentStatus.working;
      agent.speechBubble = 'onay alındı ✓';
      _log(agent.id, 'PASS kullanıcı onayı alındı -> ${req.actionTitle}', LineKind.pass);
    }
    notifyListeners();
  }

  void rejectRequest(String approvalId) {
    final idx = approvals.indexWhere((a) => a.id == approvalId);
    if (idx == -1) return;
    final req = approvals.removeAt(idx);
    final agent = getAgent(req.agentId);
    if (agent != null) {
      agent.status = AgentStatus.idle;
      agent.speechBubble = 'iptal edildi';
      _log(agent.id, 'WARN izin reddedildi -> ${req.actionTitle}', LineKind.warn);
    }
    notifyListeners();
  }

  void toggleAgentPause(String agentId) {
    final agent = getAgent(agentId);
    if (agent == null) return;
    if (agent.status == AgentStatus.paused || agent.status == AgentStatus.idle) {
      agent.status = AgentStatus.working;
      agent.speechBubble = 'devam ediyor';
      _log(agent.id, 'INFO oturum devam ettirildi', LineKind.info);
    } else {
      agent.status = AgentStatus.paused;
      agent.speechBubble = 'duraklatıldı';
      _log(agent.id, 'WARN kullanıcı tarafından duraklatıldı', LineKind.warn);
    }
    notifyListeners();
  }

  // ---- Real AI Terminal Execution ----

  Future<void> sendTerminalCommand(String agentId, String command) async {
    final cmd = command.trim();
    if (cmd.isEmpty) return;
    final agent = getAgent(agentId) ?? leaderAgent;
    _log(agent.id, cmd, LineKind.command);

    final cfg = resolveConfigForAgent(agent);
    if (cfg == null) {
      agent.status = AgentStatus.working;
      agent.speechBubble = 'yanıtlıyor...';
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 500));
      _log(
        agent.id,
        'INFO (Demo) API anahtarı yok. Cihaz sekmesinden bir anahtar eklersen "$cmd" gerçek AI tarafından yürütülür.',
        LineKind.warn,
      );
      agent.status = AgentStatus.idle;
      agent.speechBubble = 'API lazım';
      notifyListeners();
      return;
    }

    agent.status = AgentStatus.working;
    agent.speechBubble = '${cfg.provider.shortLabel} çalışıyor';
    notifyListeners();

    final result = await AiService.generate(
      config: cfg,
      systemPrompt:
          '${_memoryContext()}\n\nSen ${agent.name} (${agent.role}). Terminal üzerinden gelen komutu uygula. Dosya gerekiyorsa <file path="dosya">icerik</file> formatında ver.',
      userPrompt: cmd,
      maxTokens: 1600,
    );

    if (result.ok) {
      agent.tokensUsed += result.tokensUsed;
      agent.estimatedCost += result.tokensUsed * 0.000003;
      final extracted = AiService.extractFiles(result.text);
      for (final f in extracted) {
        final wf = WorkspaceFile(
          id: 'file-${DateTime.now().millisecondsSinceEpoch}-${_rng.nextInt(999)}',
          path: f.path,
          content: f.content,
          language: f.language,
          createdBy: agent.name,
          taskCode: 'TERMINAL',
          createdAt: DateTime.now(),
        );
        workspaceFiles.insert(0, wf);
        await StorageService.saveWorkspaceFile(f.path, f.content);
        _log(agent.id, 'PASS dosya kaydedildi -> ${f.path}', LineKind.pass);
      }

      final preview = result.text.length > 500 ? '${result.text.substring(0, 500)}...' : result.text;
      _log(agent.id, preview, LineKind.agent);
      _log(agent.id, 'PASS ${cfg.provider.shortLabel} (${result.latencyMs}ms · ${result.tokensUsed} jeton)', LineKind.pass);
      agent.speechBubble = 'bitti ✓';
    } else {
      _log(agent.id, 'WARN ${result.text}', LineKind.warn);
      agent.speechBubble = 'hata!';
    }

    agent.status = AgentStatus.idle;
    persistState();
    notifyListeners();
  }

  // ---- Tasks & Real Multi-Agent Execution ----

  void createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    String? agentId,
    bool autoRun = false,
  }) {
    final code = 'TASK-${100 + _rng.nextInt(899)}';
    final task = TaskItem(
      code: code,
      title: title,
      description: description,
      status: TaskStatus.pending,
      priority: priority,
      assignedAgentId: agentId ?? leaderAgent.id,
      subtaskProgress: '0/1',
      createdAt: DateTime.now(),
    );
    tasks.insert(0, task);
    _log(task.assignedAgentId!, '⚙ yeni görev açıldı -> $code: $title', LineKind.tool);
    persistState();
    notifyListeners();

    if (autoRun && !killSwitchActive) {
      runTaskWithAi(code);
    }
  }

  Future<void> runTaskWithAi(String taskCode) async {
    final task = tasks.where((t) => t.code == taskCode).firstOrNull;
    if (task == null || killSwitchActive) return;

    final agent = getAgent(task.assignedAgentId ?? leaderAgent.id) ?? leaderAgent;
    task.status = TaskStatus.inProgress;
    task.assignedAgentId = agent.id;
    agent.status = AgentStatus.working;
    agent.currentTaskCode = task.code;
    agent.currentTaskTitle = task.title;
    agent.speechBubble = 'görevde...';
    _log(agent.id, '⚙ yürütülüyor -> ${task.code}: ${task.title}', LineKind.tool);
    notifyListeners();

    final cfg = resolveConfigForAgent(agent);

    if (cfg == null) {
      await Future.delayed(const Duration(milliseconds: 1100));
      final demoHtmlPath = 'apps/${task.code.toLowerCase()}.html';
      final demoContent = '''<!DOCTYPE html>
<html lang="tr">
<head><meta charset="utf-8"><title>${task.title}</title></head>
<body style="background:#0a0e17;color:#f1f5f9;font-family:sans-serif;padding:24px;">
  <h1>${task.title}</h1>
  <p>${task.description}</p>
  <small>Oluşturan: ${agent.name} (${agent.role}) · Demo şablon. Gerçek AI çıktısı için Cihaz sekmesinden API anahtarı ekle.</small>
</body>
</html>''';
      final wf = WorkspaceFile(
        id: 'file-${DateTime.now().millisecondsSinceEpoch}-${_rng.nextInt(999)}',
        path: demoHtmlPath,
        content: demoContent,
        language: 'html',
        createdBy: agent.name,
        taskCode: task.code,
        createdAt: DateTime.now(),
      );
      workspaceFiles.insert(0, wf);
      await StorageService.saveWorkspaceFile(demoHtmlPath, demoContent);

      task.status = TaskStatus.done;
      task.subtaskProgress = '1/1';
      task.evidence = 'Demo dosya üretildi: $demoHtmlPath';
      task.generatedFileIds = [wf.id];
      agent.status = AgentStatus.idle;
      agent.currentTaskTitle = 'görev bekliyor';
      agent.speechBubble = 'dosya hazır ✓';

      reports.insert(
        0,
        ReportItem(
          id: 'rep-${DateTime.now().millisecondsSinceEpoch}',
          taskCode: task.code,
          title: task.title,
          agentName: agent.name,
          summary:
              'Demo modunda başlangıç şablonu üretildi. Gerçek uygulama/kod çıktısı için Cihaz sekmesinden herhangi bir AI API anahtarı ekle.',
          checksBadge: 'demo çıktı',
          tokensUsed: 1200,
          costUsd: 0,
          filesChanged: [demoHtmlPath],
          diffPreview: '+ $demoHtmlPath oluşturuldu',
          createdAt: DateTime.now(),
        ),
      );
      _log(agent.id, 'PASS demo dosya kaydedildi -> $demoHtmlPath', LineKind.pass);
      persistState();
      notifyListeners();
      return;
    }

    final result = await AiService.generate(
      config: cfg,
      systemPrompt:
          '${_memoryContext()}\n\nSen ${agent.name}, rolün: ${agent.role}.\n${agent.systemPrompt}\n'
          'Görev için gerçek, çalışan, eksiksiz çıktı üret. Uygulama, kod veya doküman dosyalarını mutlaka '
          '<file path="proje/dosya.uzanti">...dosya içeriği...</file> blokları içinde yaz. '
          'Dosya bloklarının dışında kısa bir Türkçe sonuç özeti ver.',
      userPrompt: 'Görev Kodu: ${task.code}\nBaşlık: ${task.title}\nDetay: ${task.description}',
      maxTokens: 2800,
    );

    if (result.ok) {
      agent.tokensUsed += result.tokensUsed;
      agent.estimatedCost += result.tokensUsed * 0.0000032;

      final extracted = AiService.extractFiles(result.text);
      final fileIds = <String>[];
      final filePaths = <String>[];

      for (final f in extracted) {
        final wf = WorkspaceFile(
          id: 'file-${DateTime.now().millisecondsSinceEpoch}-${_rng.nextInt(999)}',
          path: f.path,
          content: f.content,
          language: f.language,
          createdBy: agent.name,
          taskCode: task.code,
          createdAt: DateTime.now(),
        );
        workspaceFiles.insert(0, wf);
        fileIds.add(wf.id);
        filePaths.add(f.path);
        await StorageService.saveWorkspaceFile(f.path, f.content);
        _log(agent.id, 'PASS dosya oluşturuldu -> ${f.path}', LineKind.pass);
      }

      if (extracted.isEmpty) {
        final mdPath = 'raporlar/${task.code.toLowerCase()}.md';
        final wf = WorkspaceFile(
          id: 'file-${DateTime.now().millisecondsSinceEpoch}-${_rng.nextInt(999)}',
          path: mdPath,
          content: result.text,
          language: 'markdown',
          createdBy: agent.name,
          taskCode: task.code,
          createdAt: DateTime.now(),
        );
        workspaceFiles.insert(0, wf);
        fileIds.add(wf.id);
        filePaths.add(mdPath);
        await StorageService.saveWorkspaceFile(mdPath, result.text);
      }

      final cleanSummary = result.text
          .replaceAll(RegExp(r'<file\s+path="[^"]+"[^>]*>[\s\S]*?<\/file>'), '')
          .trim();
      final summaryText = cleanSummary.isNotEmpty
          ? (cleanSummary.length > 420 ? '${cleanSummary.substring(0, 420)}...' : cleanSummary)
          : '${filePaths.length} dosya başarıyla üretildi ve Proje Dosyalarına kaydedildi.';

      task.status = TaskStatus.done;
      task.subtaskProgress = '1/1';
      task.outputSummary = summaryText;
      task.generatedFileIds = fileIds;
      task.evidence = '${cfg.provider.shortLabel} · ${filePaths.length} dosya · ${result.latencyMs}ms';

      reports.insert(
        0,
        ReportItem(
          id: 'rep-${DateTime.now().millisecondsSinceEpoch}',
          taskCode: task.code,
          title: task.title,
          agentName: agent.name,
          summary: summaryText,
          checksBadge: '${cfg.provider.shortLabel} · ${filePaths.length} dosya',
          tokensUsed: result.tokensUsed,
          costUsd: result.tokensUsed * 0.0000032,
          filesChanged: filePaths,
          diffPreview: result.text.length > 600 ? '${result.text.substring(0, 600)}...' : result.text,
          createdAt: DateTime.now(),
        ),
      );
      _log(agent.id, 'PASS ${task.code} tamamlandı (${result.tokensUsed} jeton)', LineKind.pass);
      agent.speechBubble = 'bitti ✓';
    } else {
      task.status = TaskStatus.review;
      task.evidence = result.text;
      _log(agent.id, 'WARN ${result.text}', LineKind.warn);
      agent.speechBubble = 'hata!';
    }

    agent.status = AgentStatus.idle;
    agent.currentTaskTitle = 'görev bekliyor';
    persistState();
    notifyListeners();
  }

  void advanceTask(String taskCode) {
    final task = tasks.where((t) => t.code == taskCode).firstOrNull;
    if (task == null) return;
    if (task.status == TaskStatus.pending || task.status == TaskStatus.review) {
      runTaskWithAi(taskCode);
      return;
    }
    if (task.status == TaskStatus.inProgress) {
      task.status = TaskStatus.done;
      task.evidence = 'Elle kapatıldı';
      persistState();
      notifyListeners();
    }
  }

  void deleteWorkspaceFile(String fileId) {
    workspaceFiles.removeWhere((f) => f.id == fileId);
    persistState();
    notifyListeners();
  }

  void updateConnectionSettings({
    required ConnectionMode mode,
    required AiProvider provider,
    required String host,
    required String token,
  }) {
    connectionMode = mode;
    activeProvider = provider;
    bridgeHost = host.trim();
    deviceToken = token.trim();
    persistState();
    notifyListeners();
  }

  void toggleBridgeConnected() {
    bridgeConnected = !bridgeConnected;
    notifyListeners();
  }

  // ---- Leader Ada Orchestration Chat ----

  Future<void> sendAssistantPrompt(String rawPrompt) async {
    final prompt = rawPrompt.trim();
    if (prompt.isEmpty || isAssistantBusy) return;

    chatMessages.add(
      ChatMessage(
        id: 'u-${DateTime.now().millisecondsSinceEpoch}',
        sender: 'Sen (Patron)',
        text: prompt,
        isUser: true,
        time: _nowHm(),
      ),
    );
    isAssistantBusy = true;
    notifyListeners();

    final leader = leaderAgent;
    final cfg = resolveConfigForAgent(leader);
    final createdCodes = <String>[];
    String replyText;

    if (cfg != null) {
      leader.status = AgentStatus.working;
      leader.speechBubble = 'planlıyor...';
      notifyListeners();

      final rosterDesc = agents
          .map((a) => '- id="${a.id}", ad="${a.name}", rol="${a.role}"')
          .join('\n');

      final res = await AiService.generate(
        config: cfg,
        systemPrompt: '''${_memoryContext()}

Sen ${leader.name}, şirketin Takım Liderisin.
Ekip:
$rosterDesc

Kullanıcının hedefini 1 ila 3 net göreve böl ve sadece aşağıdaki JSON formatında cevap ver (başka açıklama yazma):
{
  "reply": "Kullanıcıya kısa ve enerjik Türkçe özet",
  "tasks": [
    {"title": "Görev başlığı", "description": "Ne üretileceğinin detaylı tarifi", "agentId": "ekipten_bir_id", "priority": "high"}
  ]
}''',
        userPrompt: prompt,
        maxTokens: 1200,
      );

      leader.status = AgentStatus.idle;
      leader.speechBubble = 'plan hazır';

      if (res.ok) {
        leader.tokensUsed += res.tokensUsed;
        leader.estimatedCost += res.tokensUsed * 0.0000032;

        Map<String, dynamic>? parsed;
        try {
          final start = res.text.indexOf('{');
          final end = res.text.lastIndexOf('}');
          if (start != -1 && end > start) {
            parsed = jsonDecode(res.text.substring(start, end + 1)) as Map<String, dynamic>;
          }
        } catch (_) {}

        if (parsed != null && parsed['tasks'] is List) {
          replyText = (parsed['reply'] as String?) ?? 'Görevleri ekibe dağıttım patron!';
          final tList = parsed['tasks'] as List<dynamic>;
          for (final item in tList) {
            if (item is Map<String, dynamic>) {
              final code = 'TASK-${200 + _rng.nextInt(700)}';
              final assignedId = getAgent(item['agentId'] as String? ?? '')?.id ?? agents.first.id;
              final prioStr = (item['priority'] as String? ?? 'medium').toLowerCase();
              final prio = prioStr == 'high'
                  ? TaskPriority.high
                  : prioStr == 'low'
                      ? TaskPriority.low
                      : TaskPriority.medium;
              tasks.insert(
                0,
                TaskItem(
                  code: code,
                  title: item['title'] as String? ?? prompt,
                  description: item['description'] as String? ?? prompt,
                  status: TaskStatus.pending,
                  priority: prio,
                  assignedAgentId: assignedId,
                  subtaskProgress: '0/1',
                  createdAt: DateTime.now(),
                ),
              );
              createdCodes.add(code);
              _log(leader.id, '⚙ delege edildi -> $code (${getAgent(assignedId)?.name})', LineKind.tool);
            }
          }
        } else {
          replyText = res.text;
        }
      } else {
        replyText = 'AI planlama hatası: ${res.text}';
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 650));
      final code = 'TASK-${200 + _rng.nextInt(700)}';
      final dev = agents.where((a) => !a.isLeader).firstOrNull ?? leader;
      createdCodes.add(code);
      tasks.insert(
        0,
        TaskItem(
          code: code,
          title: prompt.length > 44 ? '${prompt.substring(0, 44)}...' : prompt,
          description: prompt,
          status: TaskStatus.pending,
          priority: TaskPriority.high,
          assignedAgentId: dev.id,
          subtaskProgress: '0/1',
          createdAt: DateTime.now(),
        ),
      );
      replyText =
          'Demo modunda görev açıldı ($code → ${dev.name}). Gerçek uygulama ve çoklu ajan üretimi için **Cihaz** sekmesinden bir API anahtarı (Gemini, Claude, OpenAI, Groq, DeepSeek, OpenRouter, Grok, Mistral veya Ollama) ekle!';
    }

    chatMessages.add(
      ChatMessage(
        id: 'a-${DateTime.now().millisecondsSinceEpoch}',
        sender: '${leader.name} · Takım Lideri',
        text: replyText,
        isUser: false,
        time: _nowHm(),
        createdTasks: createdCodes,
      ),
    );
    isAssistantBusy = false;
    persistState();
    notifyListeners();

    // Auto-run created tasks if Full Access or Autopilot is ON
    if ((fullAccessMode || autopilotEnabled) && createdCodes.isNotEmpty && !killSwitchActive) {
      for (final code in createdCodes) {
        unawaited(runTaskWithAi(code));
      }
    }
  }

  Future<void> resetAllData() async {
    _seedInitialData();
    await persistState();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
