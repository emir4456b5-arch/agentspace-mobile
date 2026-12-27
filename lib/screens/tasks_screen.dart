import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/office_controller.dart';
import '../theme/app_theme.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.controller});

  final OfficeController controller;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  TaskStatus? _filter;

  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return AppColors.red;
      case TaskPriority.medium:
        return AppColors.amber;
      case TaskPriority.low:
        return AppColors.cyan;
    }
  }

  String _priorityLabel(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return 'YÜKSEK';
      case TaskPriority.medium:
        return 'ORTA';
      case TaskPriority.low:
        return 'DÜŞÜK';
    }
  }

  Color _statusColor(TaskStatus s) {
    switch (s) {
      case TaskStatus.pending:
        return AppColors.textMuted;
      case TaskStatus.inProgress:
        return AppColors.emerald;
      case TaskStatus.review:
        return AppColors.amber;
      case TaskStatus.done:
        return AppColors.cyan;
    }
  }

  void _showNewTaskSheet() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    TaskPriority priority = TaskPriority.medium;
    String? assignedId = 'nova';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                16,
                18,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Yeni Görev Aç',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Görev başlığı',
                      hintText: 'Örn: Ödeme sayfası mobil düzeltme',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Açıklama',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<TaskPriority>(
                          initialValue: priority,
                          decoration: const InputDecoration(
                            labelText: 'Öncelik',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          ),
                          items: const [
                            DropdownMenuItem(value: TaskPriority.high, child: Text('Yüksek')),
                            DropdownMenuItem(value: TaskPriority.medium, child: Text('Orta')),
                            DropdownMenuItem(value: TaskPriority.low, child: Text('Düşük')),
                          ],
                          onChanged: (v) {
                            if (v != null) setModalState(() => priority = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          initialValue: assignedId,
                          decoration: const InputDecoration(
                            labelText: 'Ajan Ata',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          ),
                          items: [
                            const DropdownMenuItem(value: null, child: Text('Sonra ata')),
                            for (final a in widget.controller.agents)
                              DropdownMenuItem(value: a.id, child: Text(a.name)),
                          ],
                          onChanged: (v) => setModalState(() => assignedId = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        final t = titleCtrl.text.trim();
                        if (t.isEmpty) return;
                        widget.controller.createTask(
                          title: t,
                          description: descCtrl.text.trim().isEmpty
                              ? 'Telefondan oluşturuldu.'
                              : descCtrl.text.trim(),
                          priority: priority,
                          agentId: assignedId,
                        );
                        Navigator.pop(ctx);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        foregroundColor: const Color(0xFF052E16),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      icon: const Icon(Icons.add_task_rounded),
                      label: const Text('Görevi Oluştur', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final filtered = _filter == null
        ? c.tasks
        : c.tasks.where((t) => t.status == _filter).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showNewTaskSheet,
        backgroundColor: AppColors.emerald,
        foregroundColor: const Color(0xFF052E16),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Görev Aç', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterPill(
                  label: 'Tümü (${c.tasks.length})',
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                for (final s in TaskStatus.values)
                  _FilterPill(
                    label: '${s.label} (${c.tasks.where((t) => t.status == s).length})',
                    selected: _filter == s,
                    onTap: () => setState(() => _filter = s),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 84),
              itemCount: filtered.length,
              itemBuilder: (context, idx) {
                final task = filtered[idx];
                final agent = task.assignedAgentId != null
                    ? c.getAgent(task.assignedAgentId!)
                    : null;
                final sColor = _statusColor(task.status);
                final pColor = _priorityColor(task.priority);

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            task.code,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: pColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _priorityLabel(task.priority),
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: pColor,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: sColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              task.status.label,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: sColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        style: const TextStyle(fontSize: 12.2, color: AppColors.textSecondary),
                      ),
                      if (task.evidence != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.verified_rounded, size: 14, color: AppColors.emerald),
                            const SizedBox(width: 5),
                            Text(
                              task.evidence!,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.emerald,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (agent != null) ...[
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: agent.shirtColor.withValues(alpha: 0.25),
                              child: Text(
                                agent.name[0],
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: agent.shirtColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              agent.name,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ] else
                            const Text(
                              'Atanmamış',
                              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                          const Spacer(),
                          if (task.status != TaskStatus.done)
                            TextButton.icon(
                              onPressed: () => c.advanceTask(task.code),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.emerald,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              ),
                              icon: const Icon(Icons.fast_forward_rounded, size: 15),
                              label: Text(
                                task.status == TaskStatus.pending
                                    ? 'Başlat'
                                    : task.status == TaskStatus.inProgress
                                        ? 'İncelemeye Al'
                                        : 'Kanıtla Kapat',
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: ChoiceChip(
        selected: selected,
        label: Text(label),
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.emerald.withValues(alpha: 0.18),
        side: BorderSide(color: selected ? AppColors.emerald : AppColors.borderSoft),
        labelStyle: TextStyle(
          fontSize: 11.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.emerald : AppColors.textSecondary,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}
