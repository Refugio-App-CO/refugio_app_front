// Smoke test: la app arranca y muestra la pantalla de splash.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:refugio_app/main.dart';

void main() {
  testWidgets('Refugio arranca en splash', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: RefugioApp()));
    await tester.pump();

    expect(find.text('Refugio'), findsOneWidget);
    expect(find.text('Tu lugar seguro, antes del sismo'), findsOneWidget);
  });
}
