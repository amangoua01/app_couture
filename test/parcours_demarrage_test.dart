import 'package:ateliya/services/parcours_demarrage.dart';
import 'package:ateliya/services/setup_guide.dart';
import 'package:ateliya/services/voix_guide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('chaque étape du guide a une consigne parlée', () {
    for (final a in SetupAction.values) {
      expect(Narration.etape(a), isNotEmpty);
    }
  });

  test('la voix est active par défaut, se coupe et se rallume', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await VoixGuide.active(), isTrue);
    await VoixGuide.activer(false);
    expect(await VoixGuide.active(), isFalse);
    await VoixGuide.activer(true);
    expect(await VoixGuide.active(), isTrue);
  });

  test("une consigne n'est dite qu'une fois, et pas du tout quand la voix est coupée", () async {
    SharedPreferences.setMockInitialValues({});
    await VoixGuide.dire('test_une_fois', 'Bonjour');
    expect(await VoixGuide.dejaDit('test_une_fois'), isTrue);

    SharedPreferences.setMockInitialValues({'voix_guide.active': false});
    await VoixGuide.dire('test_muette', 'Bonjour');
    expect(await VoixGuide.dejaDit('test_muette'), isFalse);
  });
}
