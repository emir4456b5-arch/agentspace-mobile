import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

class OfficeController extends ChangeNotifier {
  OfficeController() {
    _seedInitialData();
    _startTicker();
  }

  final Random _rng = Random();
  Timer? _ticker;
  int _tickCount = 0;

  int currentTab = 0;
  String selectedAgentId = 'nova';
  bool killSwitchActive = false;
  bool autoSwitchAccount = true;
  bool isAssistantBusy = false;

  ConnectionMode connectionMode = ConnectionMode.demo;
  AiProvider aiProvider = AiProvider.gemini;
  String apiKey = '';
  String modelName = AiProvider.gemini.defaultModel;
  String bridgeHost = '100.84.12.9:8787';
  String deviceToken = 'as_mob_7f9a2c41e8b3';
  bool bridgeConnected = false;

  final List<AgentModel> agents = [];
  final List<TaskItem> tasks = [];
  final List<ApprovalRequest> approvals = [];
  final List<TerminalLine> terminalLines = [];
  final List<ReportItem> reports = [];
  final List<ChatMessage> chatMessages = [];

  String _nowHm() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  String _nowHms() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
  }

  void _seedInitialData() {
    agents.addAll([
      AgentModel(
        id: 'ada',
        name: 'Ada',
        role: 'Takım Lideri',
        engine: 'Claude Code',
        shirtColor: const Color(0xFF8B5CF6),
        hairColor: const Color(0xFF1F2937),
        deskIndex: 0,
        isLeader: true,
        status: AgentStatus.working,
        currentTaskCode: 'DELEG-LANDING',
        currentTaskTitle: 'Landing yenileme (2/4 alt-görev)',
        speechBubble: 'Görevleri böldüm',
        tokensUsed: 452100,
        estimatedCost: 2.26,
      ),
      AgentModel(
        id: 'nova',
        name: 'Nova',
        role: 'Backend',
        engine: 'Claude Code',
        shirtColor: const Color(0xFF10B981),
        hairColor: const Color(0xFF451A03),
        deskIndex: 1,
        status: AgentStatus.working,
        currentTaskCode: 'TASK-MS9WEBHOOK',
        currentTaskTitle: 'Webhook retry + idempotency fix',
        speechBubble: 'testler koşuyor...',
        tokensUsed: 318400,
        estimatedCost: 1.59,
      ),
      AgentModel(
        id: 'emre',
        name: 'Emre',
        role: 'Frontend',
        engine: 'Codex',
        shirtColor: const Color(0xFF38BDF8),
        hairColor: const Color(0xFF0F172A),
        deskIndex: 2,
        status: AgentStatus.working,
        currentTaskCode: 'TASK-MS9ONBOARD',
        currentTaskTitle: 'Onboarding akışı yeni UI',
        speechBubble: 'diff hazır!',
        tokensUsed: 204800,
        estimatedCost: 0.72,
      ),
      AgentModel(
        id: 'rio',
        name: 'Rio',
        role: 'Araştırma',
        engine: 'Antigravity CLI',
        shirtColor: const Color(0xFFF59E0B),
        hairColor: const Color(0xFF3B0764),
        deskIndex: 3,
        status: AgentStatus.waitingApproval,
        currentTaskCode: 'TASK-PRICESCAN',
        currentTaskTitle: 'Rakip fiyat taraması',
        speechBubble: 'izin lazım!',
        tokensUsed: 129600,
        estimatedCost: 0.34,
      ),
      AgentModel(
        id: 'sol',
        name: 'Sol',
        role: 'QA & Test',
        engine: 'Groq',
        shirtColor: const Color(0xFFEC4899),
        hairColor: const Color(0xFF27272A),
        deskIndex: 4,
        status: AgentStatus.idle,
        currentTaskTitle: 'görev bekliyor',
        tokensUsed: 86400,
        estimatedCost: 0.08,
      ),
    ]);

    approvals.add(
      ApprovalRequest(
        id: 'apr-1',
        agentId: 'rio',
        agentName: 'Rio',
        actionTitle: 'tarayıcı izni: rakip-marka.com üzerinde click',
        detail: 'Rakip fiyat taraması için fiyatlandırma tablosu sekmesine tıklama izni istiyor.',
        riskLevel: 'DÜŞÜK',
        createdAt: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
    );

    tasks.addAll([
      TaskItem(
        code: 'TASK-MS9WEBHOOK',
        title: 'Webhook retry + idempotency fix',
        description: 'Exponential backoff ve duplicate event engelleme katmanını ekle.',
        status: TaskStatus.inProgress,
        priority: TaskPriority.high,
        assignedAgentId: 'nova',
        subtaskProgress: '3/4',
        createdAt: DateTime.now().subtract(const Duration(minutes: 28)),
      ),
      TaskItem(
        code: 'TASK-MS9ONBOARD',
        title: 'Onboarding akışı yeni UI',
        description: 'Mobil uyumlu 3 adımlı ilk kurulum ve motor seçim ekranını tasarla.',
        status: TaskStatus.inProgress,
        priority: TaskPriority.medium,
        assignedAgentId: 'emre',
        subtaskProgress: '2/3',
        createdAt: DateTime.now().subtract(const Duration(minutes: 19)),
      ),
      TaskItem(
        code: 'TASK-PRICESCAN',
        title: 'Rakip fiyat taraması',
        description: '3 rakip aracın aylık ve ömür boyu planlarını karşılaştırıp raporla.',
        status: TaskStatus.review,
        priority: TaskPriority.medium,
        assignedAgentId: 'rio',
        subtaskProgress: '1/2',
        createdAt: DateTime.now().subtract(const Duration(minutes: 14)),
      ),
      TaskItem(
        code: 'TASK-AUTHGUARD',
        title: 'Mobil ağ geçidi token doğrulama',
        description: 'Tokensız istekleri 401 ile reddet ve cihaz iptalini tek tıkla destekle.',
        status: TaskStatus.done,
        priority: TaskPriority.high,
        assignedAgentId: 'nova',
        evidence: 'typecheck + unit test yeşil (24/24)',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      TaskItem(
        code: 'TASK-LANDINGSEO',
        title: 'Landing meta & OG kart güncellemesi',
        description: 'Yeni mobil eşlik ekran görüntüleri için OpenGraph görsellerini ekle.',
        status: TaskStatus.pending,
        priority: TaskPriority.low,
        createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
      ),
    ]);

    terminalLines.addAll([
      TerminalLine(
        agentId: 'ada',
        text: 'agentspace orchestrator --goal "landing yenileme"',
        kind: LineKind.command,
        time: '09:38:10',
      ),
      TerminalLine(
        agentId: 'ada',
        text: '⚙ delegation · 4 alt-görev oluşturuldu -> Nova, Emre, Rio, Sol',
        kind: LineKind.tool,
        time: '09:38:14',
      ),
      TerminalLine(
        agentId: 'ada',
        text: 'PASS plan onaylandı · paralel oturumlar aktif',
        kind: LineKind.pass,
        time: '09:38:17',
      ),
      TerminalLine(
        agentId: 'nova',
        text: 'git checkout -b fix/webhook-idempotency',
        kind: LineKind.command,
        time: '09:39:02',
      ),
      TerminalLine(
        agentId: 'nova',
        text: '⚙ file_edit · src/webhooks/retry_queue.ts',
        kind: LineKind.tool,
        time: '09:39:11',
      ),
      TerminalLine(
        agentId: 'nova',
        text: '-  if (attempt > 2) return drop(event);',
        kind: LineKind.diffDel,
        time: '09:39:12',
      ),
      TerminalLine(
        agentId: 'nova',
        text: '+  if (seenKeys.has(event.idempotencyKey)) return okCached();',
        kind: LineKind.diffAdd,
        time: '09:39:12',
      ),
      TerminalLine(
        agentId: 'nova',
        text: 'INFO npm test -- webhooks.spec.ts (çalışıyor...)',
        kind: LineKind.info,
        time: '09:39:25',
      ),
      TerminalLine(
        agentId: 'emre',
        text: '⚙ ui_preview · onboarding_step_2.tsx render edildi',
        kind: LineKind.tool,
        time: '09:40:04',
      ),
      TerminalLine(
        agentId: 'emre',
        text: 'PASS responsive kontrol 390x844 yeşil',
        kind: LineKind.pass,
        time: '09:40:18',
      ),
      TerminalLine(
        agentId: 'rio',
        text: 'WARN browser_click izni bekliyor: rakip-marka.com/pricing',
        kind: LineKind.warn,
        time: '09:40:41',
      ),
      TerminalLine(
        agentId: 'sol',
        text: 'INFO bekleme modunda · yeni QA görevi hazır',
        kind: LineKind.info,
        time: '09:40:50',
      ),
    ]);

    reports.addAll([
      ReportItem(
        id: 'rep-1',
        taskCode: 'TASK-AUTHGUARD',
        title: 'Mobil ağ geçidi token doğrulama',
        agentName: 'Nova',
        summary:
            'Tailscale arayüzünde (100.x) cihaz token kontrolü eklendi. Tokensız tüm istekler 401 döner, kill-switch tüm rotaları anında kapatır.',
        checksBadge: 'typecheck + test yeşil',
        tokensUsed: 182400,
        costUsd: 0.91,
        filesChanged: [
          'server/mobile_gateway.ts',
          'server/auth_middleware.ts',
          'tests/gateway.spec.ts',
        ],
        diffPreview: '''@@ -14,6 +14,12 @@ export function guardMobileRequest(req) {
-  if (bindHost === '0.0.0.0') console.warn('public bind');
+  if (bindHost === '0.0.0.0') {
+    throw new Error('PUBLIC_BIND_FORBIDDEN');
+  }
+  if (!deviceTokens.isValid(req.headers['x-as-token'])) {
+    return { status: 401, body: 'Unauthorized device' };
+  }
 }''',
        createdAt: DateTime.now().subtract(const Duration(minutes: 42)),
      ),
      ReportItem(
        id: 'rep-2',
        taskCode: 'TASK-SENTRY01',
        title: 'Ödeme adımındaki TypeError analizi',
        agentName: 'Ada',
        summary:
            'Sentry entegrasyonundan 3 yeni hata incelendi. En sık görülen hata (41 olay, 12 kullanıcı) null coupon objesinden kaynaklanıyordu.',
        checksBadge: 'build + lint yeşil',
        tokensUsed: 94200,
        costUsd: 0.47,
        filesChanged: [
          'src/checkout/pricing.ts',
          'tests/checkout_coupon.spec.ts',
        ],
        diffPreview: '''@@ -41,4 +41,5 @@ export function applyCoupon(cart, coupon) {
-  const discount = coupon.percent / 100;
+  if (!coupon || !coupon.percent) return cart.total;
+  const discount = coupon.percent / 100;
 }''',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    ]);

    chatMessages.addAll([
      ChatMessage(
        id: 'msg-1',
        sender: 'Ada · Takım Lideri',
        text:
            'Selam patron! Ofis canlı, 3 ajan çalışıyor ve 1 izin onayı bekliyor. Bana hedefini yaz, görevlere bölüp ekibe dağıtayım.',
        isUser: false,
        time: _nowHm(),
      ),
    ]);
  }

  void _startTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 4), (_) {
      if (killSwitchActive) return;
      _tickCount++;

      final workingAgents = agents.where((a) => a.status == AgentStatus.working).toList();
      if (workingAgents.isEmpty) return;

      final agent = workingAgents[_tickCount % workingAgents.length];
      final addedTokens = 650 + _rng.nextInt(1400);
      agent.tokensUsed += addedTokens;
      agent.estimatedCost += addedTokens * 0.0000048;

      if (_tickCount % 2 == 0) {
        final sampleLogs = <String, List<String>>{
          'ada': [
            '⚙ delegasyon kontrolü · alt-görev bağımlılıkları güncel',
            'INFO ekip senkronu tamam · blokaj yok',
          ],
          'nova': [
            'PASS retry_backoff_test (12/12) geçti',
            '⚙ db_migration · idempotency index doğrulandı',
          ],
          'emre': [
            'INFO bundle analizi · gzip -4.2 KB',
            '⚙ css_tokens · koyu tema kontrast kontrolü yeşil',
          ],
          'rio': [
            'INFO kaynak tarama kuyruğu güncellendi',
          ],
          'sol': [
            'PASS smoke test senaryosu temiz',
          ],
        };
        final list = sampleLogs[agent.id] ?? ['INFO çalışıyor...'];
        final msg = list[_rng.nextInt(list.length)];
        terminalLines.add(
          TerminalLine(
            agentId: agent.id,
            text: msg,
            kind: msg.startsWith('PASS')
                ? LineKind.pass
                : msg.startsWith('⚙')
                    ? LineKind.tool
                    : LineKind.info,
            time: _nowHms(),
          ),
        );
        if (terminalLines.length > 140) {
          terminalLines.removeAt(0);
        }
      }

      if (_tickCount % 3 == 0) {
        const bubbles = [
          'derleniyor...',
          'diff kontrol',
          'test yeşil ✓',
          'kod yazıyor',
          'analiz ediyor',
        ];
        agent.speechBubble = bubbles[_rng.nextInt(bubbles.length)];
      }

      notifyListeners();
    });
  }

  AgentModel? getAgent(String id) {
    for (final a in agents) {
      if (a.id == id) return a;
    }
    return null;
  }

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

  void setTab(int index) {
    currentTab = index;
    notifyListeners();
  }

  void selectAgent(String id, {bool openWorkTab = false}) {
    selectedAgentId = id;
    if (openWorkTab) {
      currentTab = 1;
    }
    notifyListeners();
  }

  void approveRequest(String approvalId) {
    final idx = approvals.indexWhere((a) => a.id == approvalId);
    if (idx == -1) return;
    final req = approvals.removeAt(idx);
    final agent = getAgent(req.agentId);
    if (agent != null) {
      agent.status = AgentStatus.working;
      agent.speechBubble = 'onay alındı ✓';
      terminalLines.add(
        TerminalLine(
          agentId: agent.id,
          text: 'PASS kullanıcı onayı alındı -> ${req.actionTitle}',
          kind: LineKind.pass,
          time: _nowHms(),
        ),
      );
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
      terminalLines.add(
        TerminalLine(
          agentId: agent.id,
          text: 'WARN izin reddedildi -> ${req.actionTitle}',
          kind: LineKind.warn,
          time: _nowHms(),
        ),
      );
    }
    notifyListeners();
  }

  void toggleAgentPause(String agentId) {
    final agent = getAgent(agentId);
    if (agent == null) return;
    if (agent.status == AgentStatus.paused || agent.status == AgentStatus.idle) {
      agent.status = AgentStatus.working;
      agent.speechBubble = 'devam ediyor';
      terminalLines.add(
        TerminalLine(
          agentId: agent.id,
          text: 'INFO oturum devam ettirildi',
          kind: LineKind.info,
          time: _nowHms(),
        ),
      );
    } else {
      agent.status = AgentStatus.paused;
      agent.speechBubble = 'duraklatıldı';
      terminalLines.add(
        TerminalLine(
          agentId: agent.id,
          text: 'WARN kullanıcı tarafından duraklatıldı',
          kind: LineKind.warn,
          time: _nowHms(),
        ),
      );
    }
    notifyListeners();
  }

  void sendTerminalCommand(String agentId, String command) {
    final cmd = command.trim();
    if (cmd.isEmpty) return;
    final agent = getAgent(agentId);
    terminalLines.add(
      TerminalLine(
        agentId: agentId,
        text: cmd,
        kind: LineKind.command,
        time: _nowHms(),
      ),
    );
    if (agent != null && !killSwitchActive) {
      agent.status = AgentStatus.working;
      agent.speechBubble = 'çalışıyor...';
      agent.tokensUsed += 1200;
      agent.estimatedCost += 0.006;
    }
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 850), () {
      terminalLines.add(
        TerminalLine(
          agentId: agentId,
          text: '⚙ komut yürütüldü · çıktı doğrulandı ($cmd)',
          kind: LineKind.tool,
          time: _nowHms(),
        ),
      );
      terminalLines.add(
        TerminalLine(
          agentId: agentId,
          text: 'PASS exit code 0 · rapor kaydına eklendi',
          kind: LineKind.pass,
          time: _nowHms(),
        ),
      );
      notifyListeners();
    });
  }

  void createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    String? agentId,
  }) {
    final suffix = 100 + _rng.nextInt(899);
    final code = 'TASK-$suffix';
    final assigned = agentId ?? 'sol';
    final task = TaskItem(
      code: code,
      title: title,
      description: description,
      status: agentId == null ? TaskStatus.pending : TaskStatus.inProgress,
      priority: priority,
      assignedAgentId: agentId,
      subtaskProgress: '0/2',
      createdAt: DateTime.now(),
    );
    tasks.insert(0, task);

    final agent = getAgent(assigned);
    if (agent != null && agentId != null && !killSwitchActive) {
      agent.status = AgentStatus.working;
      agent.currentTaskCode = code;
      agent.currentTaskTitle = title;
      agent.speechBubble = 'yeni görev!';
      terminalLines.add(
        TerminalLine(
          agentId: agent.id,
          text: '⚙ atandı -> $code: $title',
          kind: LineKind.tool,
          time: _nowHms(),
        ),
      );
    }
    notifyListeners();
  }

  void advanceTask(String taskCode) {
    final idx = tasks.indexWhere((t) => t.code == taskCode);
    if (idx == -1) return;
    final task = tasks[idx];
    switch (task.status) {
      case TaskStatus.pending:
        task.status = TaskStatus.inProgress;
        task.assignedAgentId ??= 'sol';
        final a = getAgent(task.assignedAgentId!);
        if (a != null) {
          a.status = AgentStatus.working;
          a.currentTaskCode = task.code;
          a.currentTaskTitle = task.title;
          a.speechBubble = 'başladı!';
        }
        break;
      case TaskStatus.inProgress:
        task.status = TaskStatus.review;
        task.subtaskProgress = '2/2';
        break;
      case TaskStatus.review:
        task.status = TaskStatus.done;
        task.evidence = 'typecheck + build yeşil';
        final a = getAgent(task.assignedAgentId ?? 'ada');
        if (a != null) {
          a.status = AgentStatus.idle;
          a.currentTaskTitle = 'görev bekliyor';
          a.speechBubble = 'bitti ✓';
          reports.insert(
            0,
            ReportItem(
              id: 'rep-${DateTime.now().millisecondsSinceEpoch}',
              taskCode: task.code,
              title: task.title,
              agentName: a.name,
              summary:
                  '${task.title} görevi tamamlandı. Tüm otomatik kontroller ve diff incelemesi yeşil geçti.',
              checksBadge: 'typecheck + build yeşil',
              tokensUsed: 42300 + _rng.nextInt(38000),
              costUsd: 0.21 + _rng.nextDouble() * 0.25,
              filesChanged: ['lib/feature_${task.code.toLowerCase()}.dart'],
              diffPreview: '+ // ${task.title} uygulandı ve doğrulandı',
              createdAt: DateTime.now(),
            ),
          );
        }
        break;
      case TaskStatus.done:
        break;
    }
    notifyListeners();
  }

  void setKillSwitch(bool value) {
    killSwitchActive = value;
    for (final a in agents) {
      if (value) {
        if (a.status == AgentStatus.working) {
          a.status = AgentStatus.paused;
          a.speechBubble = 'kill-switch!';
        }
      } else {
        if (a.status == AgentStatus.paused) {
          a.status = AgentStatus.working;
          a.speechBubble = 'tekrar canlı';
        }
      }
    }
    notifyListeners();
  }

  void updateConnectionSettings({
    required ConnectionMode mode,
    required AiProvider provider,
    required String key,
    required String model,
    required String host,
    required String token,
  }) {
    connectionMode = mode;
    aiProvider = provider;
    apiKey = key.trim();
    modelName = model.trim().isEmpty ? provider.defaultModel : model.trim();
    bridgeHost = host.trim();
    deviceToken = token.trim();
    notifyListeners();
  }

  void toggleBridgeConnected() {
    bridgeConnected = !bridgeConnected;
    notifyListeners();
  }

  Future<void> sendAssistantPrompt(String rawPrompt) async {
    final prompt = rawPrompt.trim();
    if (prompt.isEmpty || isAssistantBusy) return;

    chatMessages.add(
      ChatMessage(
        id: 'u-${DateTime.now().millisecondsSinceEpoch}',
        sender: 'Sen',
        text: prompt,
        isUser: true,
        time: _nowHm(),
      ),
    );
    isAssistantBusy = true;
    notifyListeners();

    String replyText;
    final createdCodes = <String>[];

    // If BYO-Key mode with a real key is enabled, attempt a live LLM call.
    if (connectionMode == ConnectionMode.byoKey && apiKey.isNotEmpty) {
      replyText = await _callRealLlm(prompt);
    } else {
      await Future.delayed(const Duration(milliseconds: 900));
      final taskCodeA = 'TASK-${200 + _rng.nextInt(700)}';
      final taskCodeB = 'TASK-${200 + _rng.nextInt(700)}';
      createdCodes.addAll([taskCodeA, taskCodeB]);

      tasks.insert(
        0,
        TaskItem(
          code: taskCodeA,
          title: prompt.length > 42 ? '${prompt.substring(0, 42)}...' : prompt,
          description: 'Lider Ada tarafından oluşturuldu: $prompt',
          status: TaskStatus.inProgress,
          priority: TaskPriority.high,
          assignedAgentId: 'nova',
          subtaskProgress: '1/3',
          createdAt: DateTime.now(),
        ),
      );
      tasks.insert(
        1,
        TaskItem(
          code: taskCodeB,
          title: 'Test & kanıt doğrulama (${prompt.split(' ').first})',
          description: 'İlgili değişiklikler için otomatik kontrol ve rapor hazırla.',
          status: TaskStatus.pending,
          priority: TaskPriority.medium,
          assignedAgentId: 'sol',
          subtaskProgress: '0/2',
          createdAt: DateTime.now(),
        ),
      );

      final nova = getAgent('nova');
      if (nova != null && !killSwitchActive) {
        nova.status = AgentStatus.working;
        nova.currentTaskCode = taskCodeA;
        nova.currentTaskTitle = prompt;
        nova.speechBubble = 'başladım!';
      }

      terminalLines.add(
        TerminalLine(
          agentId: 'ada',
          text: '⚙ prompt alındı -> 2 alt-görev oluşturuldu ($taskCodeA, $taskCodeB)',
          kind: LineKind.tool,
          time: _nowHms(),
        ),
      );

      replyText =
          'Tamamdır patron! "$prompt" hedefini 2 alt-göreve böldüm ve Görev panosuna ekledim:\n'
          '• $taskCodeA → Nova (Backend) üzerinde başlatıldı\n'
          '• $taskCodeB → Sol (QA) kuyruğuna alındı\n\n'
          'Çalışma sekmesinden canlı terminal çıktısını takip edebilirsin.';
    }

    chatMessages.add(
      ChatMessage(
        id: 'a-${DateTime.now().millisecondsSinceEpoch}',
        sender: 'Ada · Takım Lideri',
        text: replyText,
        isUser: false,
        time: _nowHm(),
        createdTasks: createdCodes,
      ),
    );
    isAssistantBusy = false;
    notifyListeners();
  }

  Future<String> _callRealLlm(String prompt) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      const systemPrompt =
          'Sen Muratify AgentSpace içindeki Takım Lideri Ada\'sın. Türkçe, kısa, net ve aksiyon odaklı yanıt ver. Kullanıcının hedefini ekip arkadaşların (Nova Backend, Emre Frontend, Rio Araştırma, Sol QA) arasında nasıl böldüğünü özetle.';

      if (aiProvider == AiProvider.gemini) {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$apiKey',
        );
        final req = await client.postUrl(uri);
        req.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
        req.write(jsonEncode({
          'system_instruction': {
            'parts': [
              {'text': systemPrompt}
            ]
          },
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
        }));
        final res = await req.close();
        final body = await res.transform(utf8.decoder).join();
        if (res.statusCode >= 200 && res.statusCode < 300) {
          final json = jsonDecode(body) as Map<String, dynamic>;
          final candidates = json['candidates'] as List<dynamic>?;
          final text = candidates?.first?['content']?['parts']?.first?['text'];
          if (text is String && text.isNotEmpty) return text;
        }
        return 'Gemini API yanıtı alınamadı (HTTP ${res.statusCode}). Cihaz sekmesindeki anahtarı kontrol et.';
      } else {
        final baseUrl = switch (aiProvider) {
          AiProvider.openai => 'https://api.openai.com/v1/chat/completions',
          AiProvider.groq => 'https://api.groq.com/openai/v1/chat/completions',
          AiProvider.deepseek => 'https://api.deepseek.com/chat/completions',
          AiProvider.openrouter => 'https://openrouter.ai/api/v1/chat/completions',
          AiProvider.gemini => '',
        };
        final uri = Uri.parse(baseUrl);
        final req = await client.postUrl(uri);
        req.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
        req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $apiKey');
        req.write(jsonEncode({
          'model': modelName,
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': prompt},
          ],
          'max_tokens': 350,
        }));
        final res = await req.close();
        final body = await res.transform(utf8.decoder).join();
        if (res.statusCode >= 200 && res.statusCode < 300) {
          final json = jsonDecode(body) as Map<String, dynamic>;
          final choices = json['choices'] as List<dynamic>?;
          final text = choices?.first?['message']?['content'];
          if (text is String && text.isNotEmpty) return text;
        }
        return '${aiProvider.label} API yanıtı alınamadı (HTTP ${res.statusCode}). Anahtarı ve model adını kontrol et.';
      }
    } catch (e) {
      return 'Bağlantı hatası: $e\nDemo moduna dönmek için Cihaz sekmesini kullanabilirsin.';
    } finally {
      client.close(force: true);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
