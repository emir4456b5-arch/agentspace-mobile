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
  final TextEditingController _memCtrl = TextEditingController();

  @override
  void dispose() {
    _memCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final doneCount = c.tasks.where((t) => t.status == TaskStatus.done).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // Summary tiles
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
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryTile(
                label: 'Üretilen Dosya',
                value: '${c.workspaceFiles.length}',
                accent: AppColors.cyan,
                icon: Icons.folder_copy_outlined,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryTile(
                label: 'Toplam Jeton',
                value: c.formattedTotalTokens,
                accent: AppColors.violet,
                icon: Icons.bolt_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Persistent Company Memory Rules
        const Text(
          'ŞİRKET HAFIZASI (KALICI KURALLAR)',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Aktif kurallar her gerçek AI görevine ve Asistan isteğine otomatik eklenir.',
          style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _memCtrl,
                decoration: InputDecoration(
                  hintText: 'Örn: Tüm uygulamalarda koyu tema kullan',
                  hintStyle: const TextStyle(fontSize: 12.2, color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.borderSoft),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: () {
                if (_memCtrl.text.trim().isEmpty) return;
                c.addMemoryRule(_memCtrl.text);
                _memCtrl.clear();
              },
              style: IconButton.styleFrom(
                backgroundColor: AppColors.violet,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final rule in c.memoryRules)
          Container(
            margin: const EdgeInsets.only(bottom: 7),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Row(
              children: [
                Checkbox(
                  value: rule.enabled,
                  onChanged: (_) => c.toggleMemoryRule(rule.id),
                ),
                Expanded(
                  child: Text(
                    rule.text,
                    style: TextStyle(
                      fontSize: 12.2,
                      color: rule.enabled ? AppColors.textPrimary : AppColors.textMuted,
                      decoration: rule.enabled ? null : TextDecoration.lineThrough,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 17, color: AppColors.textMuted),
                  onPressed: () => c.removeMemoryRule(rule.id),
                ),
              ],
            ),
          ),

        // Evidence Reports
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
        if (c.reports.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: const Text(
              'Henüz rapor yok. Görev sekmesinden bir görevi çalıştırdığında kanıtlı rapor burada oluşur.',
              style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
            ),
          )
        else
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
          Text(value, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report, required this.expanded, required this.onToggle});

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
                      style: const TextStyle(fontSize: 9.8, fontWeight: FontWeight.w800, color: AppColors.emerald),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    report.taskCode,
                    style: const TextStyle(fontSize: 10.5, fontFamily: 'monospace', color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(report.title, style: const TextStyle(fontSize: 14.2, fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text(
                report.summary,
                style: const TextStyle(fontSize: 12.2, height: 1.4, color: AppColors.textSecondary),
              ),
              if (expanded && report.filesChanged.isNotEmpty) ...[
                const Divider(height: 18),
                for (final f in report.filesChanged)
                  Text(
                    '• $f',
                    style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace', color: AppColors.cyan),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
