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
  late ConnectionMode _mode;
  late AiProvider _provider;
  late final TextEditingController _apiKeyCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _hostCtrl;
  late final TextEditingController _tokenCtrl;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _mode = c.connectionMode;
    _provider = c.aiProvider;
    _apiKeyCtrl = TextEditingController(text: c.apiKey);
    _modelCtrl = TextEditingController(text: c.modelName);
    _hostCtrl = TextEditingController(text: c.bridgeHost);
    _tokenCtrl = TextEditingController(text: c.deviceToken);
  }

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    _modelCtrl.dispose();
    _hostCtrl.dispose();
    _tokenCtrl.dispose();
    super.dispose();
  }

  void _save() {
    widget.controller.updateConnectionSettings(
      mode: _mode,
      provider: _provider,
      key: _apiKeyCtrl.text,
      model: _modelCtrl.text,
      host: _hostCtrl.text,
      token: _tokenCtrl.text,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cihaz ve motor ayarları kaydedildi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // Connection Security Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: c.killSwitchActive
                  ? AppColors.red.withValues(alpha: 0.6)
                  : AppColors.emerald.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              Icon(
                c.killSwitchActive ? Icons.gpp_bad_rounded : Icons.vpn_lock_rounded,
                color: c.killSwitchActive ? AppColors.red : AppColors.emerald,
                size: 26,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.killSwitchActive
                          ? 'Kill-Switch Aktif · Tüm rotalar kapalı'
                          : 'Özel Ağ Geçidi Hazır (WireGuard / Tailscale)',
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Host: ${c.bridgeHost} · 0.0.0.0 bind reddedilir',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Kill-switch toggle
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Material(
            color: Colors.transparent,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Acil Kill-Switch',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'Tüm mobil komut ve ajan akışlarını anında durdurur.',
                style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
              value: c.killSwitchActive,
              activeThumbColor: AppColors.red,
              onChanged: c.setKillSwitch,
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Mode selector
        const Text(
          'ÇALIŞMA MODU',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        SegmentedButton<ConnectionMode>(
          segments: const [
            ButtonSegment(value: ConnectionMode.demo, label: Text('Demo')),
            ButtonSegment(value: ConnectionMode.byoKey, label: Text('BYO-Key')),
            ButtonSegment(value: ConnectionMode.tailscaleBridge, label: Text('Köprü')),
          ],
          selected: {_mode},
          onSelectionChanged: (sel) => setState(() => _mode = sel.first),
          style: const ButtonStyle(
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(height: 14),

        if (_mode == ConnectionMode.byoKey) ...[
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
                  'Kendi Motorunu Getir (BYO-Key)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Anahtar sadece cihaz belleğinde tutulur; Asistan sekmesi doğrudan seçtiğin sağlayıcıya bağlanır.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<AiProvider>(
                  initialValue: _provider,
                  decoration: const InputDecoration(
                    labelText: 'Sağlayıcı',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  items: [
                    for (final p in AiProvider.values)
                      DropdownMenuItem(value: p, child: Text(p.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _provider = v;
                        _modelCtrl.text = v.defaultModel;
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _modelCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Model',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _apiKeyCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'API Anahtarı',
                    hintText: 'AIza... / sk-...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: const Color(0xFF052E16),
                    ),
                    child: const Text('Kaydet ve Etkinleştir', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ] else if (_mode == ConnectionMode.tailscaleBridge) ...[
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
                  'Masaüstü Eşlik Bağlantısı (Tailscale)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _hostCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tailscale IP:Port',
                    hintText: '100.x.x.x:8787',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _tokenCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Cihaz Token',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          _save();
                          c.toggleBridgeConnected();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: c.bridgeConnected ? AppColors.red : AppColors.emerald,
                          foregroundColor: c.bridgeConnected ? Colors.white : const Color(0xFF052E16),
                        ),
                        child: Text(
                          c.bridgeConnected ? 'Bağlantıyı Kes' : 'Köprüye Bağlan',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ] else ...[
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
                  'Yerel Simülasyon Ofisi Aktif',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'API anahtarı veya masaüstü sunucusu gerekmeden tüm ofis, görev, terminal ve rapor akışını deneyebilirsin.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                FilledButton.tonal(
                  onPressed: _save,
                  child: const Text('Demo Modunu Koru'),
                ),
              ],
            ),
          ),
        ],

        // Supported engines wall
        const SizedBox(height: 20),
        const Text(
          'DESTEKLENEN MOTORLAR',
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
            for (final eng in [
              'Claude Code',
              'Codex',
              'Antigravity CLI',
              'Copilot CLI',
              'Goose',
              'Qwen Code',
              'OpenCode',
              'Cursor CLI',
              'Groq',
              'DeepSeek',
            ])
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Text(
                  eng,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
          ],
        ),

        // Honest limits card (matching Muratify AgentSpace Mobile page)
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mobilde Olmayanlar',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 6),
              Text(
                '• Uzak fare / klavye kontrolü yok\n'
                '• Masaüstü dosya silme işlemi yok\n'
                '• Motor anahtarları bilgisayardan telefona kopyalanmaz',
                style: TextStyle(fontSize: 12, height: 1.5, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
