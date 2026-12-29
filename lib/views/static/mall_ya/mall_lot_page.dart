import 'package:ateliya/data/models/mall_modele_boutique.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/services/image_picker_service.dart';
import 'package:ateliya/tools/widgets/buttons/c_button.dart';
import 'package:ateliya/views/controllers/mall_ya/mall_lot_vctl.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

/// Écran unique de création d'un lot (nouveautés ou promotions), calqué sur
/// le dialogue web « PromotionBatchDialog » : mêmes champs, même ordre.
class MallLotPage extends StatelessWidget {
  final LotMode mode;
  final List<MallModeleBoutique> modeles;
  const MallLotPage({super.key, required this.mode, required this.modeles});

  @override
  Widget build(BuildContext context) {
    final isPromo = mode == LotMode.promotion;
    return GetBuilder(
      init: MallLotVctl(mode: mode, modeles: modeles),
      builder: (ctl) {
        final n = ctl.lignes.length;
        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          appBar: AppBar(
            title: Text(
              isPromo
                  ? 'Créer des offres promotionnelles'
                  : 'Déclarer des nouveautés',
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const Gap(10),
                    Expanded(
                      child: Text(
                        isPromo
                            ? 'Ajoutez plusieurs offres en une seule fois. Chaque ligne est un lot indépendant.'
                            : 'Déclarez plusieurs nouveautés en une seule fois. Chaque ligne est indépendante.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(16),
              for (var i = 0; i < n; i++)
                _LigneCard(index: i, ligne: ctl.lignes[i], ctl: ctl),
              GestureDetector(
                onTap: ctl.addLigne,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.secondary.withValues(alpha: 0.6),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_circle_outline_rounded,
                        color: AppColors.secondary,
                        size: 18,
                      ),
                      Gap(8),
                      Text(
                        'Ajouter une ligne',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.of(context).padding.bottom + 12,
            ),
            child: CButton(
              title: 'Enregistrer${n > 1 ? ' ($n)' : ''}',
              onPressed: ctl.soumettre,
            ),
          ),
        );
      },
    );
  }
}

class _LigneCard extends StatelessWidget {
  final int index;
  final LigneLot ligne;
  final MallLotVctl ctl;
  const _LigneCard({
    required this.index,
    required this.ligne,
    required this.ctl,
  });

  Future<void> _pickPhoto() async {
    final f = await ImagePickerService.pickImage(from: ImageSource.gallery);
    if (f != null) ctl.setImage(index, f);
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: ligne.dateFin ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('fr'),
    );
    if (picked != null) ctl.setDateFin(index, picked);
  }

  @override
  Widget build(BuildContext context) {
    final isPromo = ctl.isPromo;
    final apercu =
        ligne.image == null ? ligne.modele?.modele?.photo?.fullUrl : null;
    final d = ligne.dateFin;
    final dateTxt =
        d == null
            ? 'jj/mm/aaaa'
            : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const Gap(10),
              Text(
                'Ligne ${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
              ),
              const Spacer(),
              if (ctl.lignes.length > 1)
                InkWell(
                  onTap: () => ctl.removeLigne(index),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.danger.withValues(alpha: 0.9),
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),
          const Gap(14),
          const _Label('Boutique *'),
          const Gap(6),
          _BoutiquePicker(
            boutiques: ctl.boutiques,
            countOf: (id) => ctl.modelesDe(id).length,
            selectedId: ligne.boutiqueId,
            onChanged: (id) => ctl.setBoutique(index, id),
          ),
          const Gap(12),
          const _Label('Modèle boutique *'),
          const Gap(6),
          _ModelePicker(
            modeles: ctl.modelesDe(ligne.boutiqueId),
            enabled: ligne.boutiqueId != null,
            selected: ligne.modele,
            onChanged: (m) => ctl.setModele(index, m),
          ),
          if (ligne.modele != null) ...[
            const Gap(12),
            _Label(
              'Photos supplémentaires (${ligne.images.length}/2)',
            ),
            const Gap(6),
            _PhotosSupplementairesLigne(index: index, ligne: ligne, ctl: ctl),
          ],
          const Gap(14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _pickPhoto,
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.secondary.withValues(alpha: 0.7),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child:
                      ligne.image != null
                          ? Image.file(ligne.image!, fit: BoxFit.cover)
                          : apercu != null
                          ? Image.network(
                            apercu,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const _PhotoHint(),
                          )
                          : const _PhotoHint(),
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Label('Quantité'),
                    const Gap(6),
                    _InputField(controller: ligne.qteCtrl, hint: '1'),
                    const Gap(10),
                    _Label(isPromo ? 'Px lot' : 'Nvx prix'),
                    const Gap(6),
                    _InputField(
                      controller: ligne.prixCtrl,
                      hint: '25000',
                      suffix: 'FCFA',
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isPromo) ...[
            const Gap(12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('Prix unité'),
                      const Gap(6),
                      _InputField(
                        controller: ligne.prixUniteCtrl,
                        hint: '14000',
                        suffix: 'FCFA',
                      ),
                    ],
                  ),
                ),
                const Gap(10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('Date de fin promotion'),
                      const Gap(6),
                      GestureDetector(
                        onTap: () => _pickDate(context),
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: _fieldDecoration(),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color:
                                    d != null
                                        ? AppColors.primary
                                        : AppColors.textMuted,
                              ),
                              const Gap(6),
                              Expanded(
                                child: Text(
                                  dateTxt,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        d == null
                                            ? AppColors.textMuted
                                            : AppColors.textDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          const Gap(12),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Actif',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        'Visible sur le Mall dès l\'enregistrement',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: ligne.actif,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => ctl.toggleActif(index, v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

BoxDecoration _fieldDecoration({bool error = false}) => BoxDecoration(
  color: AppColors.scaffoldBg,
  borderRadius: BorderRadius.circular(10),
  border: Border.all(
    color:
        error ? AppColors.danger.withValues(alpha: 0.5) : AppColors.fieldBorder,
  ),
);

/// Photos déjà rattachées au modèle boutique choisi sur cette ligne (en plus
/// de la photo de base) : visibles et modifiables ici, pour les deux modes
/// (nouveauté comme promotion), sans repasser par la fiche article.
class _PhotosSupplementairesLigne extends StatelessWidget {
  final int index;
  final LigneLot ligne;
  final MallLotVctl ctl;
  const _PhotosSupplementairesLigne({
    required this.index,
    required this.ligne,
    required this.ctl,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ligne.images.length + 1,
        separatorBuilder: (_, __) => const Gap(10),
        itemBuilder: (context, i) {
          if (i == ligne.images.length) return _ajouterTile();
          return _miniPhoto(i);
        },
      ),
    );
  }

  Widget _miniPhoto(int imageIndex) {
    final url = ligne.images[imageIndex].fullUrl;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(14),
            image: url == null
                ? null
                : DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: ligne.isSavingImage
                ? null
                : () => ctl.retirerImageLigne(index, imageIndex),
            child: Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              child: const Icon(Icons.close_rounded, size: 13, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _ajouterTile() {
    final actif = ctl.peutAjouterImage(index) && !ligne.isSavingImage;
    return GestureDetector(
      onTap: actif ? () => ctl.ajouterImageLigne(index) : null,
      child: Container(
        width: 70,
        height: 70,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: actif ? 0.1 : 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: actif ? 0.5 : 0.2),
            width: 1.4,
          ),
        ),
        child: ligne.isSavingImage
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.secondary),
              )
            : Icon(Icons.add_rounded, color: actif ? AppColors.secondary : AppColors.textMuted),
      ),
    );
  }
}

class _PhotoHint extends StatelessWidget {
  const _PhotoHint();
  @override
  Widget build(BuildContext context) => const Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(Icons.image_outlined, color: AppColors.primary, size: 26),
      Gap(2),
      Text('Photo', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
    ],
  );
}

/// Sélecteur de modèle : liste regroupée par boutique (comme le <select> web).
class _ModelePicker extends StatelessWidget {
  final List<MallModeleBoutique> modeles;
  final MallModeleBoutique? selected;
  final bool enabled;
  final void Function(MallModeleBoutique?) onChanged;
  const _ModelePicker({
    required this.modeles,
    required this.enabled,
    required this.selected,
    required this.onChanged,
  });

  Future<void> _open(BuildContext context) async {
    final res = await showModalBottomSheet<MallModeleBoutique>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ModeleSearchSheet(modeles: modeles, selected: selected),
    );
    if (res != null) onChanged(res);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? () => _open(context) : null,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: _fieldDecoration(error: selected == null),
        child: Row(
          children: [
            Expanded(
              child: Text(
                selected == null
                    ? (enabled
                        ? 'Sélectionner un modèle...'
                        : 'Choisissez d\'abord une boutique')
                    : '${selected!.modele?.libelle ?? '—'}${selected!.taille != null ? '  ·  Taille ${selected!.taille}' : ''}${selected!.quantite != null ? '  ·  Stock ${selected!.quantite}' : ''}',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color:
                      selected == null
                          ? AppColors.textMuted
                          : AppColors.textDark,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Feuille de sélection avec recherche (type select2) : filtre par nom de
/// modèle ou de boutique, affiche la boutique et la quantité en stock.
class _ModeleSearchSheet extends StatefulWidget {
  final List<MallModeleBoutique> modeles;
  final MallModeleBoutique? selected;
  const _ModeleSearchSheet({required this.modeles, required this.selected});

  @override
  State<_ModeleSearchSheet> createState() => _ModeleSearchSheetState();
}

class _ModeleSearchSheetState extends State<_ModeleSearchSheet> {
  String _q = '';

  String _boutique(MallModeleBoutique m) =>
      m.boutique?.libelle.trim().isNotEmpty == true
          ? m.boutique!.libelle.trim()
          : 'Autres boutiques';

  @override
  Widget build(BuildContext context) {
    final q = _q.trim().toLowerCase();
    final groups = <String, List<MallModeleBoutique>>{};
    for (final m in widget.modeles) {
      final nom = (m.modele?.libelle ?? '').toLowerCase();
      final b = _boutique(m);
      if (q.isNotEmpty && !nom.contains(q) && !b.toLowerCase().contains(q)) {
        continue;
      }
      groups.putIfAbsent(b, () => []).add(m);
    }
    final keys = groups.keys.toList()..sort();
    final fmt = NumberFormat('#,###', 'fr_FR');

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder:
            (_, sc) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Choisir un modèle',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const Gap(10),
                      Container(
                        decoration: _fieldDecoration(),
                        child: TextField(
                          autofocus: false,
                          onChanged: (v) => setState(() => _q = v),
                          decoration: const InputDecoration(
                            hintText: 'Rechercher un modèle ou une boutique...',
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child:
                      keys.isEmpty
                          ? const Center(
                            child: Text(
                              'Aucun résultat',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          )
                          : ListView(
                            controller: sc,
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            children: [
                              for (final k in keys) ...[
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 14,
                                    bottom: 6,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.storefront_rounded,
                                        size: 14,
                                        color: AppColors.secondary,
                                      ),
                                      const Gap(6),
                                      Expanded(
                                        child: Text(
                                          '${k.toUpperCase()} (${groups[k]!.length})',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.secondary,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                for (final m in groups[k]!)
                                  _row(context, m, fmt),
                              ],
                            ],
                          ),
                ),
              ],
            ),
      ),
    );
  }

  Widget _row(BuildContext context, MallModeleBoutique m, NumberFormat fmt) {
    final prix = double.tryParse(m.prix) ?? 0;
    final stock = m.quantite;
    final sel = widget.selected?.id == m.id;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 46,
          height: 46,
          child:
              m.modele?.photo?.fullUrl != null
                  ? Image.network(
                    m.modele!.photo!.fullUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _Thumb(),
                  )
                  : const _Thumb(),
        ),
      ),
      title: Text(
        m.modele?.libelle ?? 'Modèle #${m.id}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Wrap(
          spacing: 8,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${fmt.format(prix)} FCFA',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            if (m.taille != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Taille ${m.taille}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            if (stock != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: (stock > 0 ? AppColors.primary : AppColors.danger)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  stock > 0 ? 'Stock : $stock' : 'Rupture',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: stock > 0 ? AppColors.primary : AppColors.danger,
                  ),
                ),
              ),
          ],
        ),
      ),
      trailing:
          sel
              ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
              : null,
      onTap: () => Navigator.pop(context, m),
    );
  }
}

/// Choix de la boutique : les modèles de la ligne sont ensuite limités à celle-ci.
class _BoutiquePicker extends StatelessWidget {
  final List<MallBoutiqueInfo> boutiques;
  final int Function(int id) countOf;
  final int? selectedId;
  final void Function(int?) onChanged;
  const _BoutiquePicker({
    required this.boutiques,
    required this.countOf,
    required this.selectedId,
    required this.onChanged,
  });

  Future<void> _open(BuildContext context) async {
    final res = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (_) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              children: [
                const Text(
                  'Choisir une boutique',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const Gap(8),
                for (final b in boutiques)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.scaffoldBg,
                      child: Icon(
                        Icons.storefront_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      b.libelle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${countOf(b.id)} modèle${countOf(b.id) > 1 ? 's' : ''}'
                      '${b.situation.isNotEmpty ? ' · ${b.situation}' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    trailing:
                        selectedId == b.id
                            ? const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                            )
                            : null,
                    onTap: () => Navigator.pop(context, b.id),
                  ),
              ],
            ),
          ),
    );
    if (res != null) onChanged(res);
  }

  @override
  Widget build(BuildContext context) {
    final b = boutiques.where((e) => e.id == selectedId).firstOrNull;
    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: _fieldDecoration(error: b == null),
        child: Row(
          children: [
            Icon(
              Icons.storefront_rounded,
              size: 18,
              color: b == null ? AppColors.textMuted : AppColors.primary,
            ),
            const Gap(8),
            Expanded(
              child: Text(
                b == null ? 'Sélectionner une boutique...' : b.libelle,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: b == null ? AppColors.textMuted : AppColors.textDark,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb();
  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.scaffoldBg,
    child: const Icon(Icons.checkroom_rounded, color: AppColors.primary),
  );
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: AppColors.textMuted,
    ),
  );
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? suffix;
  const _InputField({
    required this.controller,
    required this.hint,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: _fieldDecoration(),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(fontSize: 13, color: AppColors.textDark),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          suffixText: suffix,
          suffixStyle: const TextStyle(
            fontSize: 11,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}
