import 'package:material_ui/material_ui.dart';

enum AgentStatus { working, idle, waitingApproval, paused }

enum TaskStatus { pending, inProgress, review, done }

enum TaskPriority { high, medium, low }

enum LineKind { command, tool, pass, warn, info, diffAdd, diffDel, agent }

enum ConnectionMode { demo, byoKey, tailscaleBridge }

enum AiProvider {
  gemini,
  claude,
  openai,
  groq,
  deepseek,
  openrouter,
  grok,
  mistral,
  custom,
}

extension AgentStatusX on AgentStatus {
  String get label {
    switch (this) {
      case AgentStatus.working:
        return 'ÇALIŞIYOR';
      case AgentStatus.idle:
        return 'BEKLİYOR';
      case AgentStatus.waitingApproval:
        return 'ONAY BEKLİYOR';
      case AgentStatus.paused:
        return 'DURDU';
    }
  }
}

extension TaskStatusX on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Bekliyor';
      case TaskStatus.inProgress:
        return 'Çalışıyor';
      case TaskStatus.review:
        return 'İnceleme';
      case TaskStatus.done:
        return 'Bitti';
    }
  }
}

extension AiProviderX on AiProvider {
  String get label {
    switch (this) {
      case AiProvider.gemini:
        return 'Google Gemini';
      case AiProvider.claude:
        return 'Anthropic Claude';
      case AiProvider.openai:
        return 'OpenAI';
      case AiProvider.groq:
        return 'Groq';
      case AiProvider.deepseek:
        return 'DeepSeek';
      case AiProvider.openrouter:
        return 'OpenRouter';
      case AiProvider.grok:
        return 'xAI Grok';
      case AiProvider.mistral:
        return 'Mistral AI';
      case AiProvider.custom:
        return 'Özel / Yerel (Ollama)';
    }
  }

  String get shortLabel {
    switch (this) {
      case AiProvider.gemini:
        return 'Gemini';
      case AiProvider.claude:
        return 'Claude';
      case AiProvider.openai:
        return 'OpenAI';
      case AiProvider.groq:
        return 'Groq';
      case AiProvider.deepseek:
        return 'DeepSeek';
      case AiProvider.openrouter:
        return 'OpenRouter';
      case AiProvider.grok:
        return 'Grok';
      case AiProvider.mistral:
        return 'Mistral';
      case AiProvider.custom:
        return 'Özel AI';
    }
  }

  String get defaultModel {
    switch (this) {
      case AiProvider.gemini:
        return 'gemini-2.5-flash';
      case AiProvider.claude:
        return 'claude-sonnet-4-20250514';
      case AiProvider.openai:
        return 'gpt-4o-mini';
      case AiProvider.groq:
        return 'llama-3.3-70b-versatile';
      case AiProvider.deepseek:
        return 'deepseek-chat';
      case AiProvider.openrouter:
        return 'anthropic/claude-3.5-sonnet';
      case AiProvider.grok:
        return 'grok-2-latest';
      case AiProvider.mistral:
        return 'mistral-large-latest';
      case AiProvider.custom:
        return 'llama3.2';
    }
  }

  String get defaultBaseUrl {
    switch (this) {
      case AiProvider.gemini:
        return 'https://generativelanguage.googleapis.com';
      case AiProvider.claude:
        return 'https://api.anthropic.com/v1/messages';
      case AiProvider.openai:
        return 'https://api.openai.com/v1/chat/completions';
      case AiProvider.groq:
        return 'https://api.groq.com/openai/v1/chat/completions';
      case AiProvider.deepseek:
        return 'https://api.deepseek.com/chat/completions';
      case AiProvider.openrouter:
        return 'https://openrouter.ai/api/v1/chat/completions';
      case AiProvider.grok:
        return 'https://api.x.ai/v1/chat/completions';
      case AiProvider.mistral:
        return 'https://api.mistral.ai/v1/chat/completions';
      case AiProvider.custom:
        return 'http://100.x.x.x:11434/v1/chat/completions';
    }
  }

  String get keyHint {
    switch (this) {
      case AiProvider.gemini:
        return 'AIza...';
      case AiProvider.claude:
        return 'sk-ant-...';
      case AiProvider.openai:
        return 'sk-...';
      case AiProvider.groq:
        return 'gsk_...';
      case AiProvider.deepseek:
        return 'sk-...';
      case AiProvider.openrouter:
        return 'sk-or-...';
      case AiProvider.grok:
        return 'xai-...';
      case AiProvider.mistral:
        return '...';
      case AiProvider.custom:
        return 'İsteğe bağlı';
    }
  }
}

class ProviderConfig {
  ProviderConfig({
    required this.provider,
    this.apiKey = '',
    String? model,
    String? baseUrl,
    this.enabled = true,
    this.lastTestStatus,
    this.lastLatencyMs,
  })  : model = model ?? provider.defaultModel,
        baseUrl = baseUrl ?? provider.defaultBaseUrl;

  final AiProvider provider;
  String apiKey;
  String model;
  String baseUrl;
  bool enabled;
  String? lastTestStatus;
  int? lastLatencyMs;

  bool get isConfigured =>
      provider == AiProvider.custom
          ? baseUrl.trim().isNotEmpty && !baseUrl.contains('100.x.x.x')
          : apiKey.trim().isNotEmpty;

  Map<String, dynamic> toJson() => {
        'provider': provider.name,
        'apiKey': apiKey,
        'model': model,
        'baseUrl': baseUrl,
        'enabled': enabled,
        'lastTestStatus': lastTestStatus,
        'lastLatencyMs': lastLatencyMs,
      };

  static ProviderConfig fromJson(Map<String, dynamic> json) {
    final pName = json['provider'] as String? ?? AiProvider.gemini.name;
    final provider = AiProvider.values.firstWhere(
      (e) => e.name == pName,
      orElse: () => AiProvider.gemini,
    );
    return ProviderConfig(
      provider: provider,
      apiKey: json['apiKey'] as String? ?? '',
      model: json['model'] as String? ?? provider.defaultModel,
      baseUrl: json['baseUrl'] as String? ?? provider.defaultBaseUrl,
      enabled: json['enabled'] as bool? ?? true,
      lastTestStatus: json['lastTestStatus'] as String?,
      lastLatencyMs: json['lastLatencyMs'] as int?,
    );
  }
}

class AgentPermissions {
  AgentPermissions({
    this.fileWrite = true,
    this.codeGeneration = true,
    this.webResearch = true,
    this.autoApprove = false,
  });

  bool fileWrite;
  bool codeGeneration;
  bool webResearch;
  bool autoApprove;

  Map<String, dynamic> toJson() => {
        'fileWrite': fileWrite,
        'codeGeneration': codeGeneration,
        'webResearch': webResearch,
        'autoApprove': autoApprove,
      };

  static AgentPermissions fromJson(Map<String, dynamic>? json) {
    if (json == null) return AgentPermissions();
    return AgentPermissions(
      fileWrite: json['fileWrite'] as bool? ?? true,
      codeGeneration: json['codeGeneration'] as bool? ?? true,
      webResearch: json['webResearch'] as bool? ?? true,
      autoApprove: json['autoApprove'] as bool? ?? false,
    );
  }
}

class AgentModel {
  AgentModel({
    required this.id,
    required this.name,
    required this.role,
    required this.engine,
    required this.shirtColor,
    required this.hairColor,
    required this.deskIndex,
    this.department = 'Ürün',
    this.provider = AiProvider.gemini,
    this.customModel,
    this.systemPrompt = '',
    this.isLeader = false,
    this.status = AgentStatus.idle,
    this.currentTaskCode,
    this.currentTaskTitle = 'görev bekliyor',
    this.speechBubble,
    this.tokensUsed = 0,
    this.estimatedCost = 0,
    this.activeAccount = 'hesap-a@sirketim.local',
    AgentPermissions? permissions,
  }) : permissions = permissions ?? AgentPermissions();

  final String id;
  String name;
  String role;
  String department;
  String engine;
  AiProvider provider;
  String? customModel;
  String systemPrompt;
  Color shirtColor;
  Color hairColor;
  int deskIndex;
  bool isLeader;
  AgentStatus status;
  String? currentTaskCode;
  String currentTaskTitle;
  String? speechBubble;
  int tokensUsed;
  double estimatedCost;
  String activeAccount;
  AgentPermissions permissions;

  String get formattedTokens {
    if (tokensUsed >= 1000000) {
      return '${(tokensUsed / 1000000).toStringAsFixed(2)}M';
    }
    if (tokensUsed >= 1000) {
      return '${(tokensUsed / 1000).toStringAsFixed(1)}K';
    }
    return '$tokensUsed';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'department': department,
        'engine': engine,
        'provider': provider.name,
        'customModel': customModel,
        'systemPrompt': systemPrompt,
        'shirtColor': shirtColor.toARGB32(),
        'hairColor': hairColor.toARGB32(),
        'deskIndex': deskIndex,
        'isLeader': isLeader,
        'tokensUsed': tokensUsed,
        'estimatedCost': estimatedCost,
        'permissions': permissions.toJson(),
      };

  static AgentModel fromJson(Map<String, dynamic> json) {
    final pName = json['provider'] as String? ?? AiProvider.gemini.name;
    final provider = AiProvider.values.firstWhere(
      (e) => e.name == pName,
      orElse: () => AiProvider.gemini,
    );
    return AgentModel(
      id: json['id'] as String,
      name: json['name'] as String,
      role: json['role'] as String? ?? 'Uzman',
      department: json['department'] as String? ?? 'Ürün',
      engine: json['engine'] as String? ?? provider.shortLabel,
      provider: provider,
      customModel: json['customModel'] as String?,
      systemPrompt: json['systemPrompt'] as String? ?? '',
      shirtColor: Color(json['shirtColor'] as int? ?? 0xFF10B981),
      hairColor: Color(json['hairColor'] as int? ?? 0xFF1F2937),
      deskIndex: json['deskIndex'] as int? ?? 0,
      isLeader: json['isLeader'] as bool? ?? false,
      tokensUsed: json['tokensUsed'] as int? ?? 0,
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble() ?? 0,
      permissions: AgentPermissions.fromJson(json['permissions'] as Map<String, dynamic>?),
    );
  }
}

class TaskItem {
  TaskItem({
    required this.code,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.createdAt,
    this.assignedAgentId,
    this.subtaskProgress,
    this.evidence,
    this.outputSummary,
    this.generatedFileIds = const [],
  });

  final String code;
  final String title;
  final String description;
  TaskStatus status;
  TaskPriority priority;
  String? assignedAgentId;
  String? subtaskProgress;
  String? evidence;
  String? outputSummary;
  List<String> generatedFileIds;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'code': code,
        'title': title,
        'description': description,
        'status': status.name,
        'priority': priority.name,
        'assignedAgentId': assignedAgentId,
        'subtaskProgress': subtaskProgress,
        'evidence': evidence,
        'outputSummary': outputSummary,
        'generatedFileIds': generatedFileIds,
        'createdAt': createdAt.toIso8601String(),
      };

  static TaskItem fromJson(Map<String, dynamic> json) {
    return TaskItem(
      code: json['code'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      status: TaskStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => TaskPriority.medium,
      ),
      assignedAgentId: json['assignedAgentId'] as String?,
      subtaskProgress: json['subtaskProgress'] as String?,
      evidence: json['evidence'] as String?,
      outputSummary: json['outputSummary'] as String?,
      generatedFileIds: (json['generatedFileIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class WorkspaceFile {
  WorkspaceFile({
    required this.id,
    required this.path,
    required this.content,
    required this.language,
    required this.createdBy,
    required this.taskCode,
    required this.createdAt,
  });

  final String id;
  final String path;
  String content;
  final String language;
  final String createdBy;
  final String taskCode;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'path': path,
        'content': content,
        'language': language,
        'createdBy': createdBy,
        'taskCode': taskCode,
        'createdAt': createdAt.toIso8601String(),
      };

  static WorkspaceFile fromJson(Map<String, dynamic> json) {
    return WorkspaceFile(
      id: json['id'] as String,
      path: json['path'] as String,
      content: json['content'] as String? ?? '',
      language: json['language'] as String? ?? 'text',
      createdBy: json['createdBy'] as String? ?? 'Ada',
      taskCode: json['taskCode'] as String? ?? 'WORKSPACE',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class MemoryRule {
  MemoryRule({
    required this.id,
    required this.text,
    this.scope = 'Şirket Geneli',
    this.enabled = true,
  });

  final String id;
  String text;
  String scope;
  bool enabled;

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'scope': scope,
        'enabled': enabled,
      };

  static MemoryRule fromJson(Map<String, dynamic> json) {
    return MemoryRule(
      id: json['id'] as String,
      text: json['text'] as String,
      scope: json['scope'] as String? ?? 'Şirket Geneli',
      enabled: json['enabled'] as bool? ?? true,
    );
  }
}

class ApprovalRequest {
  ApprovalRequest({
    required this.id,
    required this.agentId,
    required this.agentName,
    required this.actionTitle,
    required this.detail,
    required this.riskLevel,
    required this.createdAt,
  });

  final String id;
  final String agentId;
  final String agentName;
  final String actionTitle;
  final String detail;
  final String riskLevel;
  final DateTime createdAt;
}

class TerminalLine {
  TerminalLine({
    required this.agentId,
    required this.text,
    required this.kind,
    required this.time,
  });

  final String agentId;
  final String text;
  final LineKind kind;
  final String time;
}

class ReportItem {
  ReportItem({
    required this.id,
    required this.taskCode,
    required this.title,
    required this.agentName,
    required this.summary,
    required this.checksBadge,
    required this.tokensUsed,
    required this.costUsd,
    required this.filesChanged,
    required this.diffPreview,
    required this.createdAt,
  });

  final String id;
  final String taskCode;
  final String title;
  final String agentName;
  final String summary;
  final String checksBadge;
  final int tokensUsed;
  final double costUsd;
  final List<String> filesChanged;
  final String diffPreview;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'taskCode': taskCode,
        'title': title,
        'agentName': agentName,
        'summary': summary,
        'checksBadge': checksBadge,
        'tokensUsed': tokensUsed,
        'costUsd': costUsd,
        'filesChanged': filesChanged,
        'diffPreview': diffPreview,
        'createdAt': createdAt.toIso8601String(),
      };

  static ReportItem fromJson(Map<String, dynamic> json) {
    return ReportItem(
      id: json['id'] as String,
      taskCode: json['taskCode'] as String,
      title: json['title'] as String,
      agentName: json['agentName'] as String,
      summary: json['summary'] as String,
      checksBadge: json['checksBadge'] as String? ?? 'AI doğrulandı',
      tokensUsed: json['tokensUsed'] as int? ?? 0,
      costUsd: (json['costUsd'] as num?)?.toDouble() ?? 0,
      filesChanged: (json['filesChanged'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      diffPreview: json['diffPreview'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.isUser,
    required this.time,
    this.createdTasks = const [],
  });

  final String id;
  final String sender;
  final String text;
  final bool isUser;
  final String time;
  final List<String> createdTasks;
}
