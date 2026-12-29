import 'package:ateliya/services/voix_guide.dart';
import 'package:ateliya/tools/widgets/sika_bulle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('la bulle affiche la consigne et se lit une seule fois', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(body: SikaBulle(cle: 'test_bulle', texte: 'Écrivez votre e-mail.')),
    ));
    await t.pump(const Duration(milliseconds: 50));
    expect(find.text('Écrivez votre e-mail.'), findsOneWidget);
    expect(find.text('Sika vous guide'), findsOneWidget);
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    expect(await VoixGuide.dejaDit('test_bulle'), isTrue);
  });

  testWidgets("une page d'étapes ne parle que lorsqu'elle devient active", (t) async {
    SharedPreferences.setMockInitialValues({});
    Widget page(bool actif) => MaterialApp(
          home: Scaffold(body: SikaBulle(cle: 'test_etape', texte: 'Étape deux.', actif: actif)),
        );
    await t.pumpWidget(page(false));
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    expect(await VoixGuide.dejaDit('test_etape'), isFalse);
    await t.pumpWidget(page(true));
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    expect(await VoixGuide.dejaDit('test_etape'), isTrue);
  });

  testWidgets('se replie une fois la consigne déjà vue plusieurs fois, et se rouvre au tap', (t) async {
    SharedPreferences.setMockInitialValues({});
    await VoixGuide.enregistrerVue('test_maitrise');
    await VoixGuide.enregistrerVue('test_maitrise');
    await VoixGuide.enregistrerVue('test_maitrise');

    await t.pumpWidget(const MaterialApp(
      home: Scaffold(body: SikaBulle(cle: 'test_maitrise', texte: 'Déjà vu trois fois.')),
    ));
    await t.pump(const Duration(milliseconds: 50));

    expect(find.text('Déjà vu trois fois.'), findsNothing);
    expect(find.text("Revoir l'aide de Sika"), findsOneWidget);

    await t.tap(find.text("Revoir l'aide de Sika"));
    await t.pump();

    expect(find.text('Déjà vu trois fois.'), findsOneWidget);
  });
}
