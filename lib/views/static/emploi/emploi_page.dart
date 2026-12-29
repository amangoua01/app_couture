import 'package:ateliya/api/emploi_api.dart';
import 'package:ateliya/data/models/annonce_emploi.dart';
import 'package:ateliya/tools/components/card_style.dart';
import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Les annonces d'emploi de la couture et de la mode : qui cherche du travail, qui recrute.
class EmploiPage extends StatefulWidget {
  const EmploiPage({super.key});

  @override
  State<EmploiPage> createState() => _EmploiPageState();
}

class _EmploiPageState extends State<EmploiPage> {
  final _api = EmploiApi();
  String? _type; // null = toutes
  List<AnnonceEmploi>? _annonces;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() => _erreur = null);
    final res = await _api.annonces(type: _type);
    if (!mounted) return;
    setState(() {
      if (res.status) {
        _annonces = res.data;
      } else {
        _erreur = res.message;
      }
    });
  }

  void _filtrer(String? type) {
    if (type == _type) return;
    setState(() {
      _type = type;
      _annonces = null;
    });
    _charger();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Emploi couture & mode")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _puce("Toutes", null),
                _puce("Cherchent du travail", 'demande'),
                _puce("Recrutent", 'offre'),
              ],
            ),
          ),
          Expanded(child: _contenu()),
        ],
      ),
    );
  }

  Widget _puce(String libelle, String? type) => ChoiceChip(
        label: Text(libelle),
        selected: _type == type,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: _type == type ? Colors.white : AppColors.textDark,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => _filtrer(type),
      );

  Widget _contenu() {
    if (_erreur != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_erreur!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _charger, child: const Text("Réessayer")),
            ],
          ),
        ),
      );
    }
    final annonces = _annonces;
    if (annonces == null) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: _charger,
      child: annonces.isEmpty
          ? ListView(
              children: const [
                SizedBox(height: 120),
                Icon(Icons.work_outline_rounded, size: 48, color: AppColors.textMuted),
                SizedBox(height: 12),
                Center(child: Text("Aucune annonce pour le moment", style: TextStyle(color: AppColors.textMuted))),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: annonces.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _CarteAnnonce(annonces[i]),
            ),
    );
  }
}

class _CarteAnnonce extends StatelessWidget {
  final AnnonceEmploi a;
  const _CarteAnnonce(this.a);

  Future<void> _ouvrir(BuildContext context, Uri uri, String echec) async {
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(echec)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final couleur = a.estOffre ? AppColors.green : AppColors.secondary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration:
          a.epingle
              ? BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.secondary, width: 1.5),
              )
              : CardStyle.bordered(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: couleur.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
                child: Text(
                  a.estOffre ? "Un atelier recrute" : "Cherche du travail",
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ),
              if (a.epingle) const Icon(Icons.push_pin_rounded, size: 15, color: AppColors.secondary),
            ],
          ),
          const SizedBox(height: 8),
          Text(a.titre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 2),
          Text(
            [a.metier, a.experience, a.lieu].where((e) => e != null && e.trim().isNotEmpty).join(' · '),
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          if ((a.description ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(a.description!, style: const TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.textDark)),
          ],
          if (a.contactChiffres.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 44),
                    ),
                    icon: const Icon(Icons.chat_rounded, size: 18),
                    label: const Text("WhatsApp", maxLines: 1, overflow: TextOverflow.ellipsis),
                    onPressed: () => _ouvrir(
                      context,
                      Uri.parse(
                        'https://wa.me/${a.contactChiffres}?text=${Uri.encodeComponent("Bonjour, je vous contacte au sujet de votre annonce « ${a.titre} » sur Ateliya.")}',
                      ),
                      "Impossible d'ouvrir WhatsApp.",
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                    icon: const Icon(Icons.call_rounded, size: 18),
                    label: const Text("Appeler", maxLines: 1, overflow: TextOverflow.ellipsis),
                    onPressed: () => _ouvrir(context, Uri.parse('tel:${a.contactChiffres}'), "Impossible de lancer l'appel."),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
