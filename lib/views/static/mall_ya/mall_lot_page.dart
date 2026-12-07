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
          const _Label('Modèle boutique *'),
          const Gap(6),
          _ModelePicker(
            modeles: ctl.modeles,
            selected: ligne.modele,
            onChanged: (m) => ctl.setModele(index, m),
          ),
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
  final void Function(MallModeleBoutique?) onChanged;
  const _ModelePicker({
    required this.modeles,
    required this.selected,
    required this.onChanged,
  });

  Future<void> _open(BuildContext context) async {
    final groups = <String, List<MallModeleBoutique>>{};
    for (final m in modeles) {
      final k =
          m.boutique?.libelle.trim().isNotEmpty == true
              ? m.boutique!.libelle.trim()
              : 'Autres boutiques';
      groups.putIfAbsent(k, () => []).add(m);
    }
    final keys = groups.keys.toList()..sort();
    final res = await showModalBottomSheet<MallModeleBoutique>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (_) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.7,
            maxChildSize: 0.92,
            builder:
                (_, sc) => ListView(
                  controller: sc,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    const Text(
                      'Choisir un modèle',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    for (final k in keys) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 16, bottom: 6),
                        child: Text(
                          k.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.secondary,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      for (final m in groups[k]!)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child:
                                  m.modele?.photo?.fullUrl != null
                                      ? Image.network(
                                        m.modele!.photo!.fullUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (_, __, ___) => const _Thumb(),
                                      )
                                      : const _Thumb(),
                            ),
                          ),
                          title: Text(
                            m.modele?.libelle ?? 'Modèle #${m.id}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing:
                              selected?.id == m.id
                                  ? const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.primary,
                                  )
                                  : null,
                          onTap: () => Navigator.pop(context, m),
                        ),
                    ],
                  ],
                ),
          ),
    );
    if (res != null) onChanged(res);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: _fieldDecoration(error: selected == null),
        child: Row(
          children: [
            Expanded(
              child: Text(
                selected == null
                    ? 'Sélectionner un modèle...'
                    : (selected!.modele?.libelle ?? '—'),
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
