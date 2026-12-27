import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/office_controller.dart';
import '../theme/app_theme.dart';

class WorkScreen extends StatefulWidget {
  const WorkScreen({super.key, required this.controller});

  final OfficeController controller;

  @override
  State<WorkScreen> createState() => _WorkScreenState();
}

class _WorkScreenState extends State<WorkScreen> {
  final TextEditingController _cmdController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _cmdController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final txt = _cmdController.text.trim();
    if (txt.isEmpty) return;
    widget.controller.sendTerminalCommand(widget.controller.selectedAgentId, txt);
    _cmdController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Color _lineColor(LineKind kind) {
    switch (kind) {
      case LineKind.command:
        return AppColors.cyan;
      case LineKind.tool:
        return AppColors.violet;
      case LineKind.pass:
        return AppColors.emerald;
      case LineKind.warn:
        return AppColors.amber;
      case LineKind.diffAdd:
        return const Color(0xFF4ADE80);
      case LineKind.diffDel:
        return const Color(0xFFF87171);
      case LineKind.agent:
        return AppColors.textPrimary;
      case LineKind.info:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final agent = c.selectedAgent;
    final lines = c.selectedAgentLines;
    final isPausedOrIdle =
        agent.status == AgentStatus.paused || agent.status == AgentStatus.idle;

    return Column(
      children: [
        // Agent selector pills
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: c.agents.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final a = c.agents[idx];
              final selected = a.id == c.selectedAgentId;
              return ChoiceChip(
                selected: selected,
                label: Text(a.name),
                avatar: CircleAvatar(
                  backgroundColor: a.shirtColor,
                  radius: 5,
                ),
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.emerald.withValues(alpha: 0.2),
                side: BorderSide(
                  color: selected ? AppColors.emerald : AppColors.borderSoft,
                ),
                labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.emerald : AppColors.textSecondary,
                ),
                onSelected: (_) => c.selectAgent(a.id),
              );
            },
          ),
        ),
        const SizedBox(height: 10),

        // Pane usage header card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(12),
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
                        '${agent.name} · ${agent.engine}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${agent.formattedTokens} jeton · API\'de ~\$${agent.estimatedCost.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => c.toggleAgentPause(agent.id),
                  style: FilledButton.styleFrom(
                    backgroundColor: isPausedOrIdle
                        ? AppColors.emerald.withValues(alpha: 0.16)
                        : AppColors.amber.withValues(alpha: 0.16),
                    foregroundColor: isPausedOrIdle ? AppColors.emerald : AppColors.amber,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: Icon(
                    isPausedOrIdle ? Icons.play_arrow_rounded : Icons.pause_rounded,
                    size: 16,
                  ),
                  label: Text(
                    isPausedOrIdle ? 'Devam' : 'Durdur',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Terminal output viewport
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF060A12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0D1422),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(13)),
                    border: Border(bottom: BorderSide(color: AppColors.borderSoft)),
                  ),
                  child: Row(
                    children: [
                      const _Dot(color: Color(0xFFEF4444)),
                      const SizedBox(width: 5),
                      const _Dot(color: Color(0xFFF59E0B)),
                      const SizedBox(width: 5),
                      const _Dot(color: Color(0xFF10B981)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'agentspace://${agent.id}-terminal',
                          style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      Text(
                        '${lines.length} satır',
                        style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: lines.isEmpty
                      ? const Center(
                          child: Text(
                            'Bu ajan için henüz terminal çıktısı yok.',
                            style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(12),
                          itemCount: lines.length,
                          itemBuilder: (context, idx) {
                            final line = lines[idx];
                            final prefix = line.kind == LineKind.command ? r'$ ' : '';
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 7),
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11.8,
                                    height: 1.4,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: '[${line.time}] ',
                                      style: const TextStyle(color: Color(0xFF475569)),
                                    ),
                                    TextSpan(
                                      text: '$prefix${line.text}',
                                      style: TextStyle(color: _lineColor(line.kind)),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Quick command chips
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final quick in ['git status', 'npm test', 'diff özeti', 'rapor üret'])
                Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ActionChip(
                    label: Text(quick, style: const TextStyle(fontSize: 11)),
                    backgroundColor: AppColors.surfaceAlt,
                    side: const BorderSide(color: AppColors.borderSoft),
                    onPressed: () {
                      _cmdController.text = quick;
                      _send();
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Input bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cmdController,
                  onSubmitted: (_) => _send(),
                  style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
                  decoration: InputDecoration(
                    hintText: '${agent.name} terminaline komut gönder...',
                    hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.borderSoft),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _send,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: const Color(0xFF052E16),
                  minimumSize: const Size(44, 44),
                ),
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
