import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korsan_hazinesi/engine/oyun_kontrolcusu.dart';
import 'package:korsan_hazinesi/models/zorluk_modu.dart';
import 'package:korsan_hazinesi/theme/korsan_temasi.dart';
import 'package:korsan_hazinesi/ui/screens/oyun_ekrani.dart';
import 'package:korsan_hazinesi/ui/widgets/altin_mini_haritasi.dart';

Widget _wrapWithApp(GameController controller, {Size size = const Size(390, 844)}) {
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: MaterialApp(
      theme: PirateTheme.build(),
      home: GameScreen(controller: controller),
    ),
  );
}

void main() {
  testWidgets('Ana ekran yüklenir, oyun tamamlanır ve DP açıklaması açılır', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = GameController(
      computerThinkDelay: Duration.zero,
      initialLevel: 1,
      initialDifficulty: Difficulty.hard,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrapWithApp(controller));
    await tester.pumpAndSettle();

    expect(find.text('Korsan Hazinesi'), findsOneWidget);
    expect(find.text('Bölüm 1'), findsOneWidget);

    // Tüm oyunu sonuna kadar oyna.
    while (!controller.state.isGameOver) {
      await tester.tap(find.textContaining('Solu al'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Tüm sandıklar toplandı!'), findsOneWidget);
    expect(controller.state.canExplainLastMove, isTrue);

    await tester.tap(find.text('Neden bu sandık?'));
    await tester.pumpAndSettle();

    expect(find.text('Karar anındaki dizi'), findsOneWidget);
    expect(find.text('Beklenen puan farkı'), findsOneWidget);
  });

  testWidgets('100 sandıklı bölümde minimap, sabit uç butonları ve DP ekranı sorunsuz çalışır', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = GameController(
      computerThinkDelay: Duration.zero,
      initialLevel: 1,
      initialDifficulty: Difficulty.hard,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrapWithApp(controller, size: const Size(360, 640)));
    await tester.pumpAndSettle();

    // Bölüm seçiciyi açıp 200. bölüme atla.
    await tester.tap(find.text('Bölüm 1'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '200');
    await tester.tap(find.text('Git'));
    await tester.pumpAndSettle();

    expect(find.text('Bölüm 200'), findsOneWidget);
    expect(controller.state.totalChests, 100);
    expect(find.textContaining('Altın Mini-Haritası'), findsOneWidget);

    // Minimap ortasına dokunarak diziyi kaydır; hem iki uç sandık kartı
    // hem de alt butonlar ekranda sabit kalmalıdır.
    await tester.tap(find.byType(GoldMinimap));
    await tester.pumpAndSettle();

    expect(find.text('SOL'), findsOneWidget);
    expect(find.text('SAĞ'), findsOneWidget);
    expect(find.textContaining('Solu al'), findsOneWidget);
    expect(find.textContaining('Sağı al'), findsOneWidget);

    // Birkaç hamle yapıp 100 sandığa yakın bir konumda DP ekranını 360x640'ta aç.
    if (controller.state.canHumanAct) {
      await tester.tap(find.textContaining('Sağı al'));
      await tester.pumpAndSettle();
    }
    if (controller.state.canHumanAct) {
      await tester.tap(find.textContaining('Solu al'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Neden bu sandık?'));
    await tester.pumpAndSettle();
    expect(find.text('Karar anındaki dizi'), findsOneWidget);
    expect(find.text('Beklenen puan farkı'), findsOneWidget);

    // Geri dönüp mod değiştirince aynı dizilim ve ilk hamlenin korunduğunu doğrula.
    await tester.pageBack();
    await tester.pumpAndSettle();

    final chestsBefore = List<int>.from(controller.state.initialChests);
    final firstBefore = controller.state.firstTurn;

    await tester.tap(find.text('Orta'));
    await tester.pumpAndSettle();

    expect(controller.state.difficulty, Difficulty.medium);
    expect(controller.state.initialChests, equals(chestsBefore));
    expect(controller.state.firstTurn, equals(firstBefore));
  });
}
