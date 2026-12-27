import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/office_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/pixel_office_canvas.dart';

class OfficeScreen extends StatelessWidget {
  const OfficeScreen({super.key, required this.controller});

  final OfficeController controller;

  Color _statusColor(AgentStatus status) {
    switch (status) {
      case AgentStatus.working:
        return AppColors.emerald;
      case AgentStatus.waitingApproval:
        return AppColors.amber;
      case AgentStatus.paused:
        return AppColors.red;
      case AgentStatus.idle:
        return AppColors.textMuted;
    }
  }

  void _showHireDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final deptCtrl = TextEditingController(text: 'Ürün');
    final modelCtrl = TextEditingController();
    final promptCtrl = TextEditingController();
    AiProvider provider = controller.activeProvider;
    bool autoApprove = controller.fullAccessMode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Yeni AI Çalışan İşe Al',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Adı',
                          hintText: 'Örn: Deniz',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: deptCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Departman',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: roleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Rolü / Uzmanlığı',
                    hintText: 'Örn: Flutter & Android Geliştirici',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<AiProvider>(
                  initialValue: provider,
                  decoration: const InputDecoration(
                    labelText: 'AI Motoru (Sağlayıcı)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final p in AiProvider.values)
                      DropdownMenuItem(value: p, child: Text(p.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setModalState(() {
                        provider = v;
                        modelCtrl.text = v.defaultModel;
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: modelCtrl,
                  decoration: InputDecoration(
                    labelText: 'Model (opsiyonel)',
                    hintText: provider.defaultModel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: promptCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Sistem Talimatı / Kişilik',
                    hintText: 'Örn: Üretime hazır Dart/Flutter kodu yaz ve test ekle.',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Material(
                  color: Colors.transparent,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tam Erişim (Otomatik Onay)', style: TextStyle(fontSize: 13)),
                    value: autoApprove,
                    onChanged: (v) => setModalState(() => autoApprove = v),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty || roleCtrl.text.trim().isEmpty) return;
                      controller.hireAgent(
                        name: nameCtrl.text,
                        role: roleCtrl.text,
                        department: deptCtrl.text,
                        provider: provider,
                        model: modelCtrl.text,
                        systemPrompt: promptCtrl.text,
                        permissions: AgentPermissions(autoApprove: autoApprove),
                      );
                      Navigator.pop(ctx);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: const Color(0xFF052E16),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('İşe Al', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAgentSettings(BuildContext context, AgentModel agent) {
    AiProvider provider = agent.provider;
    final modelCtrl = TextEditingController(text: agent.customModel ?? '');

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${agent.name} · ${agent.role}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<AiProvider>(
                initialValue: provider,
                decoration: const InputDecoration(
                  labelText: 'Atanmış AI Motoru',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final p in AiProvider.values)
                    DropdownMenuItem(value: p, child: Text(p.label)),
                ],
                onChanged: (v) {
                  if (v != null) setModalState(() => provider = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: modelCtrl,
                decoration: InputDecoration(
                  labelText: 'Özel Model (opsiyonel)',
                  hintText: provider.defaultModel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        controller.updateAgentProvider(agent.id, provider, customModel: modelCtrl.text);
                        Navigator.pop(ctx);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        foregroundColor: const Color(0xFF052E16),
                      ),
                      child: const Text('Kaydet'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      controller.selectAgent(agent.id, openWorkTab: true);
                    },
                    child: const Text('Terminal'),
                  ),
                  if (!agent.isLeader && controller.agents.length > 1) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () {
                        controller.removeAgent(agent.id);
                        Navigator.pop(ctx);
                      },
                      color: AppColors.red,
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // Company header card
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.companyName,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      controller.hasAnyRealApiKey
                          ? '${controller.configuredProviderCount} AI anahtarı bağlı · Gerçek mod'
                          : 'API anahtarı eklenmedi · Demo mod (Cihaz\'dan ekle)',
                      style: TextStyle(
                        fontSize: 11.2,
                        color: controller.hasAnyRealApiKey ? AppColors.emerald : AppColors.amber,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _showHireDialog(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.emerald.withValues(alpha: 0.16),
                  foregroundColor: AppColors.emerald,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                label: const Text('İşe Al', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Quick mode pills: Autopilot + Full Access + Tokens
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                selected: controller.autopilotEnabled,
                label: const Text('Otopilot'),
                avatar: const Icon(Icons.bolt_rounded, size: 15),
                selectedColor: AppColors.violet.withValues(alpha: 0.25),
                onSelected: controller.setAutopilot,
              ),
              const SizedBox(width: 8),
              FilterChip(
                selected: controller.fullAccessMode,
                label: const Text('Tam Erişim'),
                avatar: const Icon(Icons.lock_open_rounded, size: 15),
                selectedColor: AppColors.emerald.withValues(alpha: 0.22),
                onSelected: controller.setFullAccessMode,
              ),
              const SizedBox(width: 8),
              _MetricPill(
                icon: Icons.folder_copy_outlined,
                label: '${controller.workspaceFiles.length} dosya',
                color: AppColors.cyan,
              ),
              const SizedBox(width: 8),
              _MetricPill(
                icon: Icons.groups_rounded,
                label: '${controller.workingCount}/${controller.agents.length} aktif',
                color: AppColors.emerald,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Interactive pixel-art office canvas
        PixelOfficeCanvas(
          agents: controller.agents,
          selectedAgentId: controller.selectedAgentId,
          killSwitchActive: controller.killSwitchActive,
          onAgentTap: (agent) => controller.selectAgent(agent.id, openWorkTab: true),
        ),
        const SizedBox(height: 6),
        const Text(
          'Ajana dokun: canlı terminalini aç · Ayar ikonuna dokun: AI motorunu değiştir.',
          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          textAlign: TextAlign.center,
        ),

        // Pending Approvals section
        if (controller.approvals.isNotEmpty) ...[
          const SizedBox(height: 16),
          for (final apr in controller.approvals)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.amberSoft.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.amber.withValues(alpha: 0.55)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ONAY BEKLİYOR · ${apr.agentName}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.amber,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(apr.actionTitle, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => controller.approveRequest(apr.id),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.emerald,
                            foregroundColor: const Color(0xFF052E16),
                          ),
                          child: const Text('Onayla'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => controller.rejectRequest(apr.id),
                          style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
                          child: const Text('Reddet'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],

        // Roster cards
        const SizedBox(height: 18),
        Row(
          children: [
            const Text(
              'KADRO',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              '${controller.agents.length} çalışan · ${controller.formattedTotalTokens} jeton',
              style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final agent in controller.agents)
          _AgentRosterCard(
            agent: agent,
            statusColor: _statusColor(agent.status),
            isSelected: agent.id == controller.selectedAgentId,
            onTap: () => controller.selectAgent(agent.id, openWorkTab: true),
            onEdit: () => _showAgentSettings(context, agent),
          ),
      ],
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}

class _AgentRosterCard extends StatelessWidget {
  const _AgentRosterCard({
    required this.agent,
    required this.statusColor,
    required this.isSelected,
    required this.onTap,
    required this.onEdit,
  });

  final AgentModel agent;
  final Color statusColor;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.surfaceAlt : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? AppColors.emerald.withValues(alpha: 0.55) : AppColors.borderSoft,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: agent.shirtColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: agent.shirtColor.withValues(alpha: 0.5)),
                ),
                alignment: Alignment.center,
                child: Text(
                  agent.name.isNotEmpty ? agent.name[0] : '?',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: agent.shirtColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(agent.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            agent.role,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      agent.currentTaskCode != null
                          ? '${agent.currentTaskCode} · ${agent.currentTaskTitle}'
                          : agent.currentTaskTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.8, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            agent.provider.shortLabel,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cyan,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${agent.formattedTokens} jeton',
                          style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      agent.status.label,
                      style: TextStyle(fontSize: 9.2, fontWeight: FontWeight.w800, color: statusColor),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.tune_rounded, size: 17, color: AppColors.textMuted),
                    visualDensity: VisualDensity.compact,
                    onPressed: onEdit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
