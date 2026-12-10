import 'package:ateliya/services/measure_starter_pack.dart';
import 'package:ateliya/tools/widgets/messages/c_message_dialog.dart';
import 'package:get/get.dart';

class MeasureStarterPackVctl extends GetxController {
  List<StarterPackItem> items = [];
  bool isLoading = true;
  bool isApplying = false;
  String? erreur;

  @override
  void onReady() {
    charger();
    super.onReady();
  }

  Future<void> charger() async {
    isLoading = true;
    erreur = null;
    update();
    try {
      items = await MeasureStarterPack.charger();
    } catch (e) {
      erreur = "Impossible de lire vos types de mesure. Vérifiez votre connexion.";
    }
    isLoading = false;
    update();
  }

  Future<void> installer() async {
    if (isApplying || items.isEmpty) return;
    isApplying = true;
    update();
    final res = await MeasureStarterPack.appliquer(items);
    isApplying = false;
    update();
    if (res.tout) {
      await CMessageDialog.show(
        message: res.configures > 1
            ? "${res.configures} vêtements sont prêts. Vous pouvez prendre des mesures."
            : "Votre vêtement est prêt. Vous pouvez prendre des mesures.",
        isSuccess: true,
      );
      Get.back(result: true);
    } else if (res.configures > 0) {
      await CMessageDialog.show(
        message:
            "${res.configures} vêtement(s) prêts. Échec pour : ${res.echecs.join(', ')}. Réessayez plus tard.",
      );
      await charger();
    } else {
      await CMessageDialog.show(
        message: "L'installation a échoué. Vérifiez votre connexion et réessayez.",
      );
    }
  }
}
