import 'package:ateliya/api/taille_standard_api.dart';
import 'package:ateliya/data/models/taille_standard.dart';
import 'package:ateliya/services/tailles_selection.dart';
import 'package:ateliya/tools/components/field_border.dart';
import 'package:ateliya/tools/components/field_popup.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/widgets/buttons/c_button.dart';
import 'package:ateliya/tools/widgets/inputs/c_text_form_field.dart';
import 'package:ateliya/tools/widgets/messages/c_snackbar.dart';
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

  /// Lecture de la liste standard (pour les tests) ; `null` renvoyé = liste indisponible.
  final Future<List<TailleStandard>?> Function()? chargeur;

  const SelecteurTailles({
    super.key,
    required this.selection,
    required this.texteCtl,
    required this.onChanged,
    this.enabled = true,
    this.label = 'Tailles (facultatif)',
    this.chargeur,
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
    if (widget.chargeur != null) {
      final liste = await widget.chargeur!();
      if (!mounted) return;
      if (liste == null || liste.isEmpty) {
        setState(() => _charge = true);
        widget.onChanged(null);
      } else {
        _appliquer(liste);
      }
      return;
    }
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
    final orphelines = widget.selection == null || widget.selection!.isEmpty
        ? TaillesSelection.sansEquivalent(liste, widget.texteCtl.text)
        : const <String>[];
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5, bottom: 3),
            child: Text(widget.label, style: FieldBorder.labelStyle),
          ),
          InkWell(
            onTap: widget.enabled ? () => _ouvrir(liste) : null,
            borderRadius: BorderRadius.circular(FieldBorder.radius),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(FieldBorder.radius),
                border: Border.all(
                  color: (choisies.isNotEmpty
                          ? FieldBorder.selected
                          : FieldBorder.enabled)
                      .borderSide
                      .color,
                  width: (choisies.isNotEmpty
                          ? FieldBorder.selected
                          : FieldBorder.enabled)
                      .borderSide
                      .width,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: choisies.isEmpty
                        ? const Text(
                            'Choisir une ou plusieurs tailles',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 15),
                          )
                        : Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final t in choisies)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    t.libelle ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                  const SelectAccent(icon: Icons.keyboard_arrow_down_rounded),
                ],
              ),
            ),
          ),
          if (orphelines.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 5, top: 6),
              child: Text(
                'Ancienne saisie sans équivalent dans la liste : ${orphelines.join(', ')}',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ),
        ],
      ),
    );
  }

  /// Feuille de choix : chaque touche est prise en compte tout de suite, sans bouton à trouver.
  Future<void> _ouvrir(List<TailleStandard> liste) async {
    var courant = List<TailleStandard>.from(widget.selection ?? const []);
    var disponibles = List<TailleStandard>.from(liste);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, maj) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choisissez les tailles',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Touchez une taille pour la choisir, touchez-la encore pour l\'enlever.',
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in disponibles)
                          FilterChip(
                            label: Text(t.libelle ?? ''),
                            selected: courant.any((c) => c.id == t.id),
                            showCheckmark: true,
                            selectedColor: AppColors.secondary.withValues(alpha: 0.25),
                            onSelected: (choisi) {
                              maj(() {
                                courant = choisi
                                    ? [...courant, t]
                                    : courant.where((c) => c.id != t.id).toList();
                              });
                              widget.onChanged(List.of(courant));
                            },
                          ),
                        ActionChip(
                          avatar: const Icon(Icons.add, size: 18, color: AppColors.primary),
                          label: const Text(
                            'Ajouter une taille',
                            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                          backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
                          onPressed: () async {
                            final cree = await _demanderNouvelleTaille(ctx);
                            if (cree == null) return;
                            maj(() {
                              disponibles = [...disponibles, cree];
                              courant = [...courant, cree];
                            });
                            widget.onChanged(List.of(courant));
                            if (mounted) setState(() => _liste = disponibles);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text(
                      courant.isEmpty ? 'Fermer' : 'Terminé (${courant.length})',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Petite saisie pour une taille qui n'existe pas encore (ex : une pointure,
  /// ou un article hors vêtement). Elle n'est visible ensuite que par cette
  /// boutique, jamais par les autres.
  Future<TailleStandard?> _demanderNouvelleTaille(BuildContext ctx) async {
    final ctl = TextEditingController();
    var enCours = false;
    return showDialog<TailleStandard>(
      context: ctx,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, majDialog) => AlertDialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: AppColors.primary, width: 1.6),
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Nouvelle taille',
            style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CTextFormField(
                controller: ctl,
                externalLabel: 'Taille',
                hintText: 'Ex : 46, Taille M longue…',
                autofocus: true,
                enabled: !enCours,
                margin: EdgeInsets.zero,
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            CButton(
              title: 'Ajouter',
              color: AppColors.secondary,
              isLoading: enCours,
              onPressed: () async {
                final libelle = ctl.text.trim();
                if (libelle.isEmpty) return;
                majDialog(() => enCours = true);
                final res = await TailleStandardApi().create(libelle);
                if (!dialogCtx.mounted) return;
                if (res.status && res.data != null) {
                  Navigator.of(dialogCtx).pop(res.data);
                } else {
                  majDialog(() => enCours = false);
                  CSnackbar.show(message: res.message);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
