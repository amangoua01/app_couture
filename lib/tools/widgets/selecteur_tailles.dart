import 'package:ateliya/api/taille_standard_api.dart';
import 'package:ateliya/data/models/taille_standard.dart';
import 'package:ateliya/services/tailles_selection.dart';
import 'package:ateliya/tools/components/field_popup.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/widgets/inputs/c_drop_down_multiple_form_field.dart';
import 'package:ateliya/tools/widgets/inputs/c_text_form_field.dart';
import 'package:flutter/material.dart';

/// Choix des tailles d'un article : plusieurs possibles, aucune possible.
///
/// Les valeurs viennent de la liste standard du serveur. Si cette liste est
/// indisponible (serveur pas encore à jour, ou liste vide), le champ redevient
/// un texte libre : on ne bloque jamais la saisie d'un article.
class SelecteurTailles extends StatefulWidget {
  /// Tailles choisies. `null` tant que la liste n'a pas été lue ou si elle est indisponible.
  final List<TailleStandard>? selection;

  /// Ancien texte de taille : sert de repli, et de point de départ quand l'article
  /// n'est pas encore relié à la liste.
  final TextEditingController texteCtl;
  final ValueChanged<List<TailleStandard>?> onChanged;
  final bool enabled;
  final String label;

  const SelecteurTailles({
    super.key,
    required this.selection,
    required this.texteCtl,
    required this.onChanged,
    this.enabled = true,
    this.label = 'Tailles (facultatif)',
  });

  @override
  State<SelecteurTailles> createState() => _SelecteurTaillesState();
}

class _SelecteurTaillesState extends State<SelecteurTailles> {
  List<TailleStandard>? _liste;
  bool _charge = false;

  @override
  void initState() {
    super.initState();
    _lire();
  }

  Future<void> _lire() async {
    final api = TailleStandardApi();
    final cache = await api.readCachedList();
    if (cache != null && cache.isNotEmpty && mounted) _appliquer(cache);
    final res = await api.list();
    if (!mounted) return;
    if (res.status && res.data!.isNotEmpty) {
      _appliquer(res.data!);
    } else if (cache == null || cache.isEmpty) {
      setState(() => _charge = true);
      widget.onChanged(null); // liste indisponible : texte libre
    }
  }

  void _appliquer(List<TailleStandard> liste) {
    final premiere = _liste == null;
    setState(() {
      _liste = liste;
      _charge = true;
    });
    if (premiere && widget.selection == null) {
      // Article pas encore relié : on propose ce que son ancien texte désigne.
      widget.onChanged(
        TaillesSelection.depuisTexte(liste, widget.texteCtl.text),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final liste = _liste;
    if (!_charge) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 20),
        child: LinearProgressIndicator(
          minHeight: 2,
          color: AppColors.secondary,
        ),
      );
    }
    if (liste == null) {
      return CTextFormField(
        externalLabel: widget.label,
        hintText: 'Ex : M, 42',
        controller: widget.texteCtl,
        enabled: widget.enabled,
      );
    }

    final choisies = widget.selection ?? const <TailleStandard>[];
    final orphelines =
        widget.selection == null || widget.selection!.isEmpty
            ? TaillesSelection.sansEquivalent(liste, widget.texteCtl.text)
            : const <String>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CDropDownMultipleFormField<TailleStandard>(
          externalLabel: widget.label,
          hintText: 'Choisir une ou plusieurs tailles',
          enabled: widget.enabled,
          margin: EdgeInsets.only(bottom: orphelines.isEmpty ? 20 : 6),
          selectedItems: choisies,
          items: (filtre, _) => liste,
          itemAsString: (t) => t.libelle ?? '',
          compareFn: (a, b) => a.id == b.id,
          filterFn:
              (t, f) =>
                  (t.libelle ?? '').toLowerCase().contains(f.toLowerCase()),
          popupProps: FieldPopup.multiMenu<TailleStandard>(),
          onChanged: widget.onChanged,
        ),
        if (orphelines.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 5, bottom: 20),
            child: Text(
              'Ancienne saisie sans équivalent dans la liste : ${orphelines.join(', ')}',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
      ],
    );
  }
}
