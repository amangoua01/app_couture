import 'package:ateliya/data/models/annonce_emploi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final json = {
    'id': 7,
    'type': 'demande',
    'titre': 'Couturière expérimentée',
    'metier': 'Couturière',
    'ville': 'Abidjan',
    'pays': "Côte d'Ivoire",
    'contact': '+225 07 00 11 22 33',
    'epingle': true,
    'expireAt': '2026-12-31T23:59:59+00:00',
  };

  test('lit une annonce du serveur', () {
    final a = AnnonceEmploi.fromJson(json);
    expect(a.id, 7);
    expect(a.estOffre, isFalse);
    expect(a.epingle, isTrue);
    expect(a.lieu, "Abidjan, Côte d'Ivoire");
    expect(a.contactChiffres, '2250700112233');
    expect(a.expireAt, isNotNull);
  });

  test('la phrase de Sika dépend du type et cite la ville', () {
    expect(AnnonceEmploi.fromJson(json).annonceVocale,
        contains('Un couturier cherche du travail : Couturière, à Abidjan'));
    final offre = AnnonceEmploi.fromJson({...json, 'type': 'offre', 'ville': null});
    expect(offre.annonceVocale, contains('Un atelier recrute : Couturière.'));
  });

  test('tolère les champs absents', () {
    final a = AnnonceEmploi.fromJson({'id': 1, 'titre': 'x', 'metier': 'y'});
    expect(a.lieu, '');
    expect(a.contactChiffres, '');
    expect(a.type, 'demande');
  });
}
