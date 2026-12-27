import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/office_controller.dart';
import '../theme/app_theme.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key, required this.controller});

  final OfficeController controller;

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  late final TextEditingController _companyNameCtrl;
  late final TextEditingController _companyMissionCtrl;
  late final TextEditingController _hostCtrl;
  late final TextEditingController _tokenCtrl;

  AiProvider? _testingProvider;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _companyNameCtrl = TextEditingController(text: c.companyName);
    _companyMissionCtrl = TextEditingController(text: c.companyMission);
    _hostCtrl = TextEditingController(text: c.bridgeHost);
    _tokenCtrl = TextEditingController(text: c.deviceToken);
  }

  @override
  void dispose() {
    _companyNameCtrl.dispose();
    _companyMissionCtrl.dispose();
    _hostCtrl.dispose();
    _tokenCtrl.dispose();
    super.dispose();
  }

  void _editProviderSheet(AiProvider provider) {
    final existing = widget.controller.providerConfigs[provider]!;
    final keyCtrl = TextEditingController(text: existing.apiKey);
    final modelCtrl = TextEditingController(text: existing.model);
    final urlCtrl = TextEditingController(text: existing.baseUrl);
    bool enabled = existing.enabled;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 18, MediaQuery.of(ctx).viewInsets.bottom + 22),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${provider.label} Ayarları',
                  style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: keyCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'API Anahtarı',
                    hintText: provider.keyHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: modelCtrl,
                  decoration: InputDecoration(
                    labelText: 'Model',
                    hintText: provider.defaultModel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (provider == AiProvider.custom || provider == AiProvider.openrouter) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: urlCtrl,
                    decoration: InputDecoration(
                      labelText: 'Endpoint URL',
                      hintText: provider.defaultBaseUrl,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Material(
                  color: Colors.transparent,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Aktif Kullanılsın', style: TextStyle(fontSize: 13.5)),
                    value: enabled,
                    onChanged: (v) => setModalState(() => enabled = v),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          widget.controller.saveProviderConfig(
                            ProviderConfig(
                              provider: provider,
                              apiKey: keyCtrl.text.trim(),
                              model: modelCtrl.text.trim().isEmpty
                                  ? provider.defaultModel
                                  : modelCtrl.text.trim(),
                              baseUrl: urlCtrl.text.trim().isEmpty
                                  ? provider.defaultBaseUrl
                                  : urlCtrl.text.trim(),
                              enabled: enabled,
                            ),
                          );
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${provider.label} cihazda kaydedildi.')),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.emerald,
                          foregroundColor: const Color(0xFF052E16),
                        ),
                        child: const Text('Kaydet', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () async {
                        widget.controller.saveProviderConfig(
                          ProviderConfig(
                            provider: provider,
                            apiKey: keyCtrl.text.trim(),
                            model: modelCtrl.text.trim().isEmpty
                                ? provider.defaultModel
                                : modelCtrl.text.trim(),
                            baseUrl: urlCtrl.text.trim().isEmpty
                                ? provider.defaultBaseUrl
                                : urlCtrl.text.trim(),
                            enabled: enabled,
                          ),
                        );
                        Navigator.pop(ctx);
                        setState(() => _testingProvider = provider);
                        final res = await widget.controller.testProvider(provider);
                        if (!mounted) return;
                        setState(() => _testingProvider = null);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              res.ok
                                  ? '${provider.shortLabel} BAĞLANDI (${res.latencyMs}ms)'
                                  : res.text,
                            ),
                          ),
                        );
                      },
                      child: const Text('Test Et'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // Company Identity card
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
              const Text(
                'ŞİRKET KİMLİĞİ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: AppColors.violet,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _companyNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Şirket Adı',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _companyMissionCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Misyon / Ne Üretiyoruz?',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: () {
                    c.updateCompanyInfo(
                      name: _companyNameCtrl.text,
                      mission: _companyMissionCtrl.text,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Şirket bilgileri kaydedildi.')),
                    );
                  },
                  child: const Text('Şirket Bilgisini Kaydet'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Full Access, Autopilot & Kill-Switch
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tam Erişim (Otomatik Görev Yürütme)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                  subtitle: const Text('Asistan görev böldüğünde ekip hemen çalıştırır.', style: TextStyle(fontSize: 11.2, color: AppColors.textSecondary)),
                  value: c.fullAccessMode,
                  activeThumbColor: AppColors.emerald,
                  onChanged: c.setFullAccessMode,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Otopilot Modu', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                  subtitle: const Text('Bekleyen görevleri arka planda sırayla tamamlar.', style: TextStyle(fontSize: 11.2, color: AppColors.textSecondary)),
                  value: c.autopilotEnabled,
                  activeThumbColor: AppColors.violet,
                  onChanged: c.setAutopilot,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Acil Kill-Switch', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                  subtitle: const Text('Tüm otonom akışları anında durdurur.', style: TextStyle(fontSize: 11.2, color: AppColors.textSecondary)),
                  value: c.killSwitchActive,
                  activeThumbColor: AppColors.red,
                  onChanged: c.setKillSwitch,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Universal Multi-AI API Vault
        Row(
          children: [
            const Text(
              'API ANAHTAR KASASI (HER AI UYUMLU)',
              style: TextStyle(
                fontSize: 11.2,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              '${c.configuredProviderCount}/${AiProvider.values.length} bağlı',
              style: const TextStyle(fontSize: 11, color: AppColors.emerald, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Anahtarlar yalnızca telefonun yerel hafızasında saklanır.',
          style: TextStyle(fontSize: 11.2, color: AppColors.textMuted),
        ),
        const SizedBox(height: 10),
        for (final provider in AiProvider.values)
          Builder(
            builder: (context) {
              final cfg = c.providerConfigs[provider]!;
              final isTesting = _testingProvider == provider;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: cfg.isConfigured
                        ? AppColors.emerald.withValues(alpha: 0.45)
                        : AppColors.borderSoft,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: ListTile(
                    onTap: () => _editProviderSheet(provider),
                    dense: true,
                    leading: Icon(
                      cfg.isConfigured ? Icons.check_circle_rounded : Icons.key_rounded,
                      color: cfg.isConfigured ? AppColors.emerald : AppColors.textMuted,
                    ),
                    title: Text(
                      provider.label,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      cfg.isConfigured
                          ? '${cfg.model}${cfg.lastTestStatus == "OK" ? " · OK (${cfg.lastLatencyMs}ms)" : ""}'
                          : 'Anahtar eklemek için dokun',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.2,
                        color: cfg.isConfigured ? AppColors.textSecondary : AppColors.textMuted,
                      ),
                    ),
                    trailing: isTesting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                  ),
                ),
              );
            },
          ),

        // 1-Tap Team Templates
        const SizedBox(height: 18),
        const Text(
          'HAZIR ŞİRKET ŞABLONLARI',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.code_rounded, size: 16),
              label: const Text('Yazılım & SaaS'),
              onPressed: () {
                c.applyTeamTemplate('saas');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Yazılım & SaaS şablonu uygulandı.')),
                );
              },
            ),
            ActionChip(
              avatar: const Icon(Icons.phone_android_rounded, size: 16),
              label: const Text('Mobil Uygulama Ekibi'),
              onPressed: () {
                c.applyTeamTemplate('mobile');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mobil Uygulama Ekibi şablonu uygulandı.')),
                );
              },
            ),
            ActionChip(
              avatar: const Icon(Icons.campaign_rounded, size: 16),
              label: const Text('İçerik & Ajans'),
              onPressed: () {
                c.applyTeamTemplate('agency');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('İçerik & Ajans şablonu uygulandı.')),
                );
              },
            ),
          ],
        ),

        // Tailscale Remote Bridge
        const SizedBox(height: 18),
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
              const Text(
                'Uzak Bilgisayar Köprüsü (Tailscale)',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(
                'Telefon kendi başına tüm API anahtarlarınla ve dosya alanıyla çalışır. Bilgisayar terminaline uzaktan erişmek istersen Tailscale adresini gir.',
                style: TextStyle(fontSize: 11.3, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _hostCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tailscale IP:Port',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _tokenCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Cihaz Token',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        c.updateConnectionSettings(
                          mode: ConnectionMode.tailscaleBridge,
                          provider: c.activeProvider,
                          host: _hostCtrl.text,
                          token: _tokenCtrl.text,
                        );
                        c.toggleBridgeConnected();
                      },
                      child: Text(c.bridgeConnected ? 'Köprüyü Kes' : 'Köprüyü Kaydet'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await c.resetAllData();
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Şirket verileri sıfırlandı.')),
                      );
                    },
                    style: TextButton.styleFrom(foregroundColor: AppColors.red),
                    child: const Text('Sıfırla'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
