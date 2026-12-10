import 'package:ateliya/services/voix_guide.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:ateliya/tools/constants/app_icons.dart';
import 'package:flutter/material.dart';

/// Bulle d'aide de Sika : la consigne écrite, et lue à voix haute une seule fois (la première fois que
/// l'écran s'affiche). Le haut-parleur la relit à la demande ; l'autre bouton coupe ou rallume la voix.
class SikaBulle extends StatefulWidget {
  /// Identifie la consigne : elle n'est lue automatiquement qu'une fois par [cle].
  final String cle;
  final String texte;

  /// `false` tant que l'écran n'est pas celui que l'utilisateur regarde (pages d'un assistant en étapes).
  final bool actif;
  const SikaBulle({super.key, required this.cle, required this.texte, this.actif = true});

  @override
  State<SikaBulle> createState() => _SikaBulleState();
}

class _SikaBulleState extends State<SikaBulle> {
  bool _voix = true;

  @override
  void initState() {
    super.initState();
    VoixGuide.active().then((v) {
      if (mounted) setState(() => _voix = v);
    });
    if (widget.actif) _parler();
  }

  @override
  void didUpdateWidget(SikaBulle ancien) {
    super.didUpdateWidget(ancien);
    if (widget.actif && !ancien.actif) _parler();
  }

  @override
  void dispose() {
    VoixGuide.arreter();
    super.dispose();
  }

  void _parler() => VoixGuide.dire(widget.cle, widget.texte);

  Future<void> _basculer() async {
    await VoixGuide.activer(!_voix);
    if (mounted) setState(() => _voix = !_voix);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 10),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(11)),
            child: const Icon(AppIconsBold.sparkle, color: AppColors.secondary, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sika vous guide',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.texte,
                  style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.textDark),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                tooltip: 'Écouter Sika',
                visualDensity: VisualDensity.compact,
                onPressed: () => VoixGuide.lire(widget.texte),
                icon: const Icon(Icons.volume_up_rounded, color: AppColors.secondary),
              ),
              IconButton(
                tooltip: _voix ? 'Couper la voix' : 'Activer la voix',
                visualDensity: VisualDensity.compact,
                onPressed: _basculer,
                icon: Icon(
                  _voix ? Icons.voice_over_off_outlined : Icons.record_voice_over_outlined,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
