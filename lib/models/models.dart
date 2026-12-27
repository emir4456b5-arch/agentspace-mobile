import 'package:material_ui/material_ui.dart';

enum AgentStatus { working, idle, waitingApproval, paused }

enum TaskStatus { pending, inProgress, review, done }

enum TaskPriority { high, medium, low }

enum LineKind { command, tool, pass, warn, info, diffAdd, diffDel, agent }

enum ConnectionMode { demo, byoKey, tailscaleBridge }

enum AiProvider { gemini, openai, groq, deepseek, openrouter }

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
      case AiProvider.openai:
        return 'OpenAI';
      case AiProvider.groq:
        return 'Groq';
      case AiProvider.deepseek:
        return 'DeepSeek';
      case AiProvider.openrouter:
        return 'OpenRouter';
    }
  }

  String get defaultModel {
    switch (this) {
      case AiProvider.gemini:
        return 'gemini-2.5-flash';
      case AiProvider.openai:
        return 'gpt-4o-mini';
      case AiProvider.groq:
        return 'llama-3.3-70b-versatile';
      case AiProvider.deepseek:
        return 'deepseek-chat';
      case AiProvider.openrouter:
        return 'anthropic/claude-3.5-sonnet';
    }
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
    this.isLeader = false,
    this.status = AgentStatus.idle,
    this.currentTaskCode,
    this.currentTaskTitle = 'görev bekliyor',
    this.speechBubble,
    this.tokensUsed = 0,
    this.estimatedCost = 0,
    this.activeAccount = 'hesap-a@muratify.local',
  });

  final String id;
  final String name;
  final String role;
  final String engine;
  final Color shirtColor;
  final Color hairColor;
  final int deskIndex;
  final bool isLeader;
  AgentStatus status;
  String? currentTaskCode;
  String currentTaskTitle;
  String? speechBubble;
  int tokensUsed;
  double estimatedCost;
  String activeAccount;

  String get formattedTokens {
    if (tokensUsed >= 1000000) {
      return '${(tokensUsed / 1000000).toStringAsFixed(2)}M';
    }
    if (tokensUsed >= 1000) {
      return '${(tokensUsed / 1000).toStringAsFixed(1)}K';
    }
    return '$tokensUsed';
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
  });

  final String code;
  final String title;
  final String description;
  TaskStatus status;
  TaskPriority priority;
  String? assignedAgentId;
  String? subtaskProgress;
  String? evidence;
  final DateTime createdAt;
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
