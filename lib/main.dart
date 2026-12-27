import 'package:material_ui/material_ui.dart';

import 'screens/assistant_screen.dart';
import 'screens/device_screen.dart';
import 'screens/office_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/work_screen.dart';
import 'state/office_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AgentSpaceMobileApp());
}

class AgentSpaceMobileApp extends StatefulWidget {
  const AgentSpaceMobileApp({super.key});

  @override
  State<AgentSpaceMobileApp> createState() => _AgentSpaceMobileAppState();
}

class _AgentSpaceMobileAppState extends State<AgentSpaceMobileApp> {
  late final OfficeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = OfficeController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgentSpace Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return _HomeShell(controller: _controller);
        },
      ),
    );
  }
}

class _HomeShell extends StatelessWidget {
  const _HomeShell({required this.controller});

  final OfficeController controller;

  String _subtitleForTab(int index) {
    switch (index) {
      case 0:
        return 'Sanal AI Ofisi';
      case 1:
        return 'Canlı Terminal Akışı';
      case 2:
        return 'Görev Panosu';
      case 3:
        return 'Kanıt & Raporlar';
      case 4:
        return 'Lider Ada Asistan';
      case 5:
        return 'Cihaz & Özel Ağ';
      default:
        return 'AgentSpace';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      OfficeScreen(controller: controller),
      WorkScreen(controller: controller),
      TasksScreen(controller: controller),
      ReportsScreen(controller: controller),
      AssistantScreen(controller: controller),
      DeviceScreen(controller: controller),
    ];

    final approvalCount = controller.approvals.length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.emerald.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.emerald.withValues(alpha: 0.55)),
              ),
              child: const Icon(Icons.auto_awesome_rounded, size: 17, color: AppColors.emerald),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.companyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                ),
                Text(
                  _subtitleForTab(controller.currentTab),
                  style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: controller.killSwitchActive
                  ? AppColors.red.withValues(alpha: 0.16)
                  : AppColors.emerald.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: controller.killSwitchActive
                    ? AppColors.red.withValues(alpha: 0.5)
                    : AppColors.emerald.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: controller.killSwitchActive ? AppColors.red : AppColors.emerald,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  controller.killSwitchActive ? 'DURDU' : 'canlı',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: controller.killSwitchActive ? AppColors.red : AppColors.emerald,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: controller.currentTab,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: controller.currentTab,
        onDestinationSelected: controller.setTab,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: approvalCount > 0,
              backgroundColor: AppColors.amber,
              textColor: const Color(0xFF451A03),
              label: Text('$approvalCount'),
              child: const Icon(Icons.apartment_rounded),
            ),
            label: 'Ofis',
          ),
          const NavigationDestination(
            icon: Icon(Icons.terminal_rounded),
            label: 'Çalışma',
          ),
          const NavigationDestination(
            icon: Icon(Icons.view_kanban_outlined),
            label: 'Görev',
          ),
          const NavigationDestination(
            icon: Icon(Icons.description_outlined),
            label: 'Rapor',
          ),
          const NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            label: 'Asistan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.devices_rounded),
            label: 'Cihaz',
          ),
        ],
      ),
    );
  }
}
