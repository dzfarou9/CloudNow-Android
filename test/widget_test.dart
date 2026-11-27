import 'package:flutter_test/flutter_test.dart';

import 'package:opennow_android/app.dart';
import 'package:opennow_android/core/opennow_bridge.dart';
import 'package:opennow_android/state/shell_store.dart';
import 'package:opennow_android/theme/opennow_theme.dart';
import 'package:opennow_android/theme/palette.dart';

class _UnavailableBridge implements OpenNowBridge {
  @override
  Future<Map<String, dynamic>> request(
    String method, [
    Map<String, dynamic> params = const {},
  ]) async => throw const CoreRequestException(
    'not_implemented',
    'test core unavailable',
  );

  @override
  Stream<Map<String, dynamic>> get events => const Stream.empty();

  @override
  Future<void> dispose() async {}
}

void main() {
  test('theme packs keep the desktop hex values', () {
    final nocturne = packById('nocturne');
    expect(nocturne.shellFor(false), '#0B0F1A');
    expect(nocturne.shellFor(true), '#EEF3FA');
    expect(nocturne.accentFor(false), '#7FD4FF');
    expect(OpenNowTokens.headingSize, 17);
  });

  testWidgets('shell renders demo data when the core bridge is unavailable', (
    WidgetTester tester,
  ) async {
    final store = ShellStore(
      bridge: _UnavailableBridge(),
      stream: OpenNowStreamBridge(),
    );
    await store.initialize();
    await tester.pumpWidget(OpenNowApp(store: store));
    await tester.pumpAndSettle();

    expect(store.demoMode, isTrue);
    expect(find.text('Cyberpunk 2077'), findsWidgets);
    expect(find.text('JUMP BACK IN'), findsOneWidget);
  });
}
