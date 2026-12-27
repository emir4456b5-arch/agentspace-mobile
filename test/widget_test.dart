import 'package:flutter_test/flutter_test.dart';

import 'package:agentspace_mobile/main.dart';

void main() {
  testWidgets('AgentSpace Mobile renders Ofis tab and bottom navigation', (tester) async {
    await tester.pumpWidget(const AgentSpaceMobileApp());
    expect(find.text('AgentSpace'), findsOneWidget);
    expect(find.text('Ofis'), findsOneWidget);
    expect(find.text('Çalışma'), findsOneWidget);
    expect(find.text('Görev'), findsOneWidget);
    expect(find.text('Rapor'), findsOneWidget);
    expect(find.text('Asistan'), findsOneWidget);
    expect(find.text('Cihaz'), findsOneWidget);
  });
}
