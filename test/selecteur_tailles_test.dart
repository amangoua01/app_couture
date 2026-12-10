import 'package:ateliya/data/models/taille_standard.dart';
import 'package:ateliya/tools/widgets/selecteur_tailles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Hote extends StatefulWidget {
  final TextEditingController texte;
  const _Hote(this.texte);
  @override
  State<_Hote> createState() => _HoteState();
}

class _HoteState extends State<_Hote> {
  List<TailleStandard>? selection;
  @override
  Widget build(BuildContext context) => MaterialApp(
        home: Scaffold(
          body: SelecteurTailles(
            selection: selection,
            texteCtl: widget.texte,
            chargeur: () async => [
              TailleStandard(id: 1, libelle: 'S'),
              TailleStandard(id: 2, libelle: 'M'),
              TailleStandard(id: 3, libelle: 'L'),
            ],
            onChanged: (v) => setState(() => selection = v),
          ),
        ),
      );
}

void main() {
  testWidgets('une taille choisie reste sélectionnée et affichée', (t) async {
    final texte = TextEditingController();
    await t.pumpWidget(_Hote(texte));
    await t.pumpAndSettle();

    await t.tap(find.text('Choisir une ou plusieurs tailles'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilterChip, 'M'));
    await t.tap(find.widgetWithText(FilterChip, 'L'));
    await t.pumpAndSettle();

    final etat = t.state<_HoteState>(find.byType(_Hote));
    expect(etat.selection?.map((e) => e.id), [2, 3]);

    await t.tap(find.widgetWithText(FilterChip, 'M'));
    await t.pumpAndSettle();
    expect(etat.selection?.map((e) => e.id), [3]);

    await t.tap(find.textContaining('Terminé'));
    await t.pumpAndSettle();
    expect(find.text('L'), findsOneWidget); // affichée dans le champ
  });
}
