import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/office_controller.dart';
import '../theme/app_theme.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key, required this.controller});

  final OfficeController controller;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty) return;
    _input.clear();
    await widget.controller.sendAssistantPrompt(text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final usingLiveApi = c.connectionMode == ConnectionMode.byoKey && c.apiKey.isNotEmpty;

    return Column(
      children: [
        // Leader info header banner
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.violet.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.violet.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'A',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.violet,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ada · Takım Lideri',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        usingLiveApi
                            ? 'Canlı API: ${c.aiProvider.label} (${c.modelName})'
                            : 'Yerel orkestrasyon modu (Cihaz\'dan API anahtarı ekleyebilirsin)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Messages
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            itemCount: c.chatMessages.length,
            itemBuilder: (context, idx) {
              final msg = c.chatMessages[idx];
              return Align(
                alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.82,
                  ),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: msg.isUser
                        ? AppColors.emerald.withValues(alpha: 0.16)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: msg.isUser
                          ? AppColors.emerald.withValues(alpha: 0.45)
                          : AppColors.borderSoft,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            msg.sender,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: msg.isUser ? AppColors.emerald : AppColors.violet,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            msg.time,
                            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        msg.text,
                        style: const TextStyle(
                          fontSize: 13.2,
                          height: 1.42,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (msg.createdTasks.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final code in msg.createdTasks)
                              ActionChip(
                                label: Text(
                                  code,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontFamily: 'monospace',
                                    color: AppColors.cyan,
                                  ),
                                ),
                                backgroundColor: AppColors.cyan.withValues(alpha: 0.1),
                                side: BorderSide(color: AppColors.cyan.withValues(alpha: 0.4)),
                                onPressed: () => c.setTab(2),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        if (c.isAssistantBusy)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.violet),
                ),
                SizedBox(width: 8),
                Text(
                  'Ada görevi analiz edip bölüyor...',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),

        // Preset prompt chips
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final preset in [
                'Landing sayfasını yenile',
                'Webhook hatasını düzelt',
                'Mobil ödeme testlerini koş',
                'Rakip fiyatlarını tara',
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ActionChip(
                    label: Text(preset, style: const TextStyle(fontSize: 11.2)),
                    backgroundColor: AppColors.surfaceAlt,
                    side: const BorderSide(color: AppColors.borderSoft),
                    onPressed: () => _send(preset),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Boss prompt input bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Hedefini yaz, ekip çalışsın...',
                    hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    prefixIcon: const Icon(Icons.mic_none_rounded, size: 20, color: AppColors.textMuted),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.borderSoft),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: c.isAssistantBusy ? null : () => _send(),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.violet,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(46, 46),
                ),
                icon: const Icon(Icons.send_rounded, size: 20),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
