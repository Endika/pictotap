import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pictotap/widgets/key_tile.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('is announced as a button with its label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpApp(
      KeyTile(label: 'comer', onTap: () {}, child: const SizedBox.square()),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('comer')),
      isSemantics(label: 'comer', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('calls onTap when tapped', (tester) async {
    var taps = 0;
    await tester.pumpApp(
      KeyTile(
        label: 'comer',
        onTap: () => taps++,
        child: const SizedBox.square(dimension: 40),
      ),
    );

    await tester.tap(find.byType(KeyTile));
    expect(taps, 1);
  });
}
