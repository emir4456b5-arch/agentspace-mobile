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

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // Top live summary strip
        Row(
          children: [
            _MetricPill(
              icon: Icons.groups_rounded,
              label: '${controller.workingCount}/${controller.agents.length} ÇALIŞIYOR',
              color: AppColors.emerald,
            ),
            const SizedBox(width: 8),
            _MetricPill(
              icon: Icons.bolt_rounded,
              label: '${controller.formattedTotalTokens} jeton',
              color: AppColors.cyan,
            ),
            const Spacer(),
            Text(
              '~\$${controller.totalCost.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Interactive pixel-art office canvas
        PixelOfficeCanvas(
          agents: controller.agents,
          selectedAgentId: controller.selectedAgentId,
          killSwitchActive: controller.killSwitchActive,
          onAgentTap: (agent) {
            controller.selectAgent(agent.id, openWorkTab: true);
          },
        ),
        const SizedBox(height: 6),
        const Text(
          'İpucu: Bir ajana dokunarak canlı terminalini açabilirsin.',
          style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
          textAlign: TextAlign.center,
        ),

        // Pending Approvals section
        if (controller.approvals.isNotEmpty) ...[
          const SizedBox(height: 18),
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
                  Row(
                    children: [
                      const Icon(Icons.shield_outlined, size: 16, color: AppColors.amber),
                      const SizedBox(width: 6),
                      const Text(
                        'ONAY BEKLİYOR',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppColors.amber,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.amber.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          apr.riskLevel,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.amber,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${apr.agentName}: ${apr.actionTitle}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    apr.detail,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            controller.approveRequest(apr.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${apr.agentName} izni onaylandı.')),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.emerald,
                            foregroundColor: const Color(0xFF052E16),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          icon: const Icon(Icons.check_rounded, size: 17),
                          label: const Text('Onayla', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            controller.rejectRequest(apr.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${apr.agentName} izni reddedildi.')),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.red,
                            side: BorderSide(color: AppColors.red.withValues(alpha: 0.55)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          icon: const Icon(Icons.close_rounded, size: 17),
                          label: const Text('Reddet', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],

        // Active Delegation Progress card
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.account_tree_rounded, size: 15, color: AppColors.violet),
                  SizedBox(width: 6),
                  Text(
                    'DELEGASYON · landing yenileme',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: AppColors.violet,
                    ),
                  ),
                  Spacer(),
                  Text(
                    '2/4 alt-görev',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: const LinearProgressIndicator(
                  value: 0.5,
                  minHeight: 7,
                  backgroundColor: AppColors.surfaceElevated,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.violet),
                ),
              ),
            ],
          ),
        ),

        // Roster cards
        const SizedBox(height: 20),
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
              '${controller.agents.length} ajan',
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
          ),
      ],
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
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
  });

  final AgentModel agent;
  final Color statusColor;
  final bool isSelected;
  final VoidCallback onTap;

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
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              // Pixel badge avatar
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
                  agent.name[0],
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
                        Text(
                          agent.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          agent.role,
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                        if (agent.isLeader) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.amber.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'LİDER',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: AppColors.amber,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      agent.currentTaskCode != null
                          ? '${agent.currentTaskCode} · ${agent.currentTaskTitle}'
                          : agent.currentTaskTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
                            agent.engine,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.cyan,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${agent.formattedTokens} jeton',
                          style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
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
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textMuted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
