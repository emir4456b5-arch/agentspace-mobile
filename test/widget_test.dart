import 'package:flutter_test/flutter_test.dart';

import 'package:agentspace_mobile/main.dart';

void main() {
  testWidgets('AgentSpace Mobile v2 renders company shell and 6 tabs', (tester) async {
    await tester.pumpWidget(const AgentSpaceMobileApp());
    expect(find.text('Benim AI Şirketim'), findsWidgets);
    expect(find.text('Ofis'), findsOneWidget);
    expect(find.text('Çalışma'), findsOneWidget);
    expect(find.text('Görev'), findsOneWidget);
    expect(find.text('Rapor'), findsOneWidget);
    expect(find.text('Asistan'), findsOneWidget);
    expect(find.text('Cihaz'), findsOneWidget);
  });
}
