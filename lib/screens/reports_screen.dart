import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/office_controller.dart';
import '../theme/app_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, required this.controller});

  final OfficeController controller;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final Set<String> _expandedIds = {};

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final doneCount = c.tasks.where((t) => t.status == TaskStatus.done).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // Metrics summary grid
        Row(
          children: [
            Expanded(
              child: _SummaryTile(
                label: 'Kapanan İş',
                value: '$doneCount',
                accent: AppColors.emerald,
                icon: Icons.verified_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryTile(
                label: 'Toplam Jeton',
                value: c.formattedTotalTokens,
                accent: AppColors.cyan,
                icon: Icons.bolt_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryTile(
                label: 'API Karşılığı',
                value: '\$${c.totalCost.toStringAsFixed(2)}',
                accent: AppColors.violet,
                icon: Icons.analytics_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'KANIT RAPORLARI',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),

        for (final report in c.reports)
          _ReportCard(
            report: report,
            expanded: _expandedIds.contains(report.id),
            onToggle: () {
              setState(() {
                if (_expandedIds.contains(report.id)) {
                  _expandedIds.remove(report.id);
                } else {
                  _expandedIds.add(report.id);
                }
              });
            },
          ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.accent,
    required this.icon,
  });

  final String label;
  final String value;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: accent),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.report,
    required this.expanded,
    required this.onToggle,
  });

  final ReportItem report;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      'PASS · ${report.checksBadge}',
                      style: const TextStyle(
                        fontSize: 9.8,
                        fontWeight: FontWeight.w800,
                        color: AppColors.emerald,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    report.taskCode,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontFamily: 'monospace',
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                report.title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                report.summary,
                style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    'Ajan: ${report.agentName}',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${(report.tokensUsed / 1000).toStringAsFixed(1)}K jeton · ~\$${report.costUsd.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                  const Spacer(),
                  Icon(
                    expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
              if (expanded) ...[
                const Divider(height: 20),
                const Text(
                  'Değişen dosyalar:',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                for (final f in report.filesChanged)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      '• $f',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontFamily: 'monospace',
                        color: AppColors.cyan,
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF060A12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: Text(
                    report.diffPreview,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      height: 1.45,
                      color: Color(0xFF93C5FD),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
