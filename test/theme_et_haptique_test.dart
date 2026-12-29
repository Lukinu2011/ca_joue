/// ============================================================================
/// theme_et_haptique_test.dart — Retour haptique, couleurs d'Android, cercles.
///
/// CAPTURES=/dossier dans l'environnement : enregistre l'image des cercles.
/// ============================================================================
library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ca_joue/theme/app_theme.dart';
import 'package:ca_joue/theme/retour_haptique.dart';
import 'package:ca_joue/widgets/jeu_equipes/score.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_color_utilities/material_color_utilities.dart'
    show CorePalette;

void main() {
  setUpAll(() => Hive.openBox('settings_box', bytes: Uint8List(0)));
  tearDownAll(Hive.close);

  testWidgets('Retour haptique : une vibration par appui validé', (
    tester,
  ) async {
    var vibrations = 0;
    final messager = tester.binding.defaultBinaryMessenger;
    messager.setMockMethodCallHandler(SystemChannels.platform, (appel) async {
      if (appel.method == 'HapticFeedback.vibrate') vibrations++;
      return null;
    });
    addTearDown(
      () => messager.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    Future<void> attendre() async {
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: construireTheme(palettesThemes[ThemeApp.clair]!),
        home: Scaffold(
          body: ListView(
            children: [
              ElevatedButton(onPressed: () {}, child: const Text('Actif')),
              const ElevatedButton(onPressed: null, child: Text('Inactif')),
              SwitchListTile(
                title: const Text('Ligne'),
                value: false,
                onChanged: (_) => RetourHaptique.vibrer(),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Actif'));
    await attendre();
    expect(vibrations, 0, reason: 'désactivé par défaut');

    await tester.runAsync(() => RetourHaptique.definirActif(true));
    await tester.tap(find.text('Actif'));
    await attendre();
    expect(vibrations, 1);
    await tester.tap(find.text('Inactif'));
    await attendre();
    expect(vibrations, 1, reason: 'bouton inactif');
    await tester.tap(find.text('Ligne'));
    await attendre();
    expect(vibrations, 2, reason: 'ligne et interrupteur : une seule');
    await tester.tap(find.byType(Switch));
    await attendre();
    expect(vibrations, 3);

    // Appui prolongé : l'encre a disparu avant que le doigt se lève
    final doigt = await tester.startGesture(
      tester.getCenter(find.text('Actif')),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    await doigt.up();
    await attendre();
    expect(vibrations, 4);

    // Défilement commencé sur un bouton : pas de vibration
    await tester.timedDrag(
      find.text('Actif'),
      const Offset(0, -100),
      const Duration(seconds: 1),
    );
    await attendre();
    expect(vibrations, 4);

    // Page fermée pendant l'appui
    final reste = await tester.startGesture(
      tester.getCenter(find.byType(Switch)) - const Offset(300, 0),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(const SizedBox());
    await reste.up();
    expect(tester.takeException(), isNull);
  });

  testWidgets("Couleurs d'Android et cercles", (tester) async {
    final messager = tester.binding.defaultBinaryMessenger;
    // ignore: deprecated_member_use
    final android = CorePalette.of(0xFF6750A4);
    messager.setMockMethodCallHandler(
      DynamicColorPlugin.channel,
      // ignore: deprecated_member_use
      (_) async => Int32List.fromList(android.asList()),
    );
    await chargerCouleursSysteme();
    expect(couleursSysteme, isNotNull);
    expect(
      paletteSysteme(Brightness.light).accent,
      Color(android.primary.get(40)),
    );
    final palettes = [
      ...palettesThemes.values,
      paletteSysteme(Brightness.light),
      paletteSysteme(Brightness.dark),
    ];
    messager.setMockMethodCallHandler(
      DynamicColorPlugin.channel,
      (_) async => null,
    );
    await chargerCouleursSysteme();
    expect(couleursSysteme, isNull, reason: 'Android trop ancien');
    expect(
      paletteSysteme(Brightness.dark),
      palettesThemes[ThemeApp.sombre],
    );
    messager.setMockMethodCallHandler(DynamicColorPlugin.channel, null);

    await tester.pumpWidget(
      RepaintBoundary(
        child: MaterialApp(
          home: Wrap(
            children: [
              for (final p in palettes)
                Theme(
                  data: construireTheme(p),
                  child: Material(
                    color: p.fond,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const CercleEquipe(
                            rayon: 50,
                            part: 0.4,
                            partAdverse: 0.7,
                            total: 400,
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () {},
                            child: const Text('Jass'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final sortie = Platform.environment['CAPTURES'];
    if (sortie != null) {
      final zone = tester.renderObject<RenderRepaintBoundary>(
        find.byType(RepaintBoundary).first,
      );
      await tester.runAsync(() async {
        final image = await zone.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$sortie/cercles.png',
        ).writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
    for (final p in palettes) {
      double contraste(Color a, Color b) {
        final (x, y) = (a.computeLuminance(), b.computeLuminance());
        return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
      }

      expect(
        contraste(p.cerclePropreEffectif, p.cercleAdverseEffectif),
        greaterThan(1.3),
      );
    }
  });
}
