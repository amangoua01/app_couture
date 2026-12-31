import 'dart:ui' as ui;

import 'package:ateliya/services/voix_guide.dart';
import 'package:ateliya/api/auth_api.dart';
import 'package:ateliya/api/pays_api.dart';
import 'package:ateliya/data/dto/user_register_dto.dart';
import 'package:ateliya/data/models/pays.dart';
import 'package:ateliya/tools/components/session_manager_view_controller.dart';
import 'package:ateliya/tools/constants/env.dart';
import 'package:ateliya/tools/extensions/future.dart';
import 'package:ateliya/tools/widgets/messages/c_choice_message_dialog.dart';
import 'package:ateliya/tools/widgets/messages/c_message_dialog.dart';
import 'package:ateliya/views/static/home/home_windows.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class RegisterPageVctl extends SessionManagerViewController {
  final paysApi = PaysApi();
  Pays? selectedPays;
  List<Pays> _paysCache = [];
  final emailCtl = TextEditingController();
  final passwordCtl = TextEditingController();
  final codeParrainCtl = TextEditingController();
  final formKey1 = GlobalKey<FormState>();
  final api = AuthApi();
  bool showPassword = false;

  @override
  void onInit() {
    super.onInit();
    _preselectPays();
  }

  Future<List<Pays>> fetchPays() async {
    if (_paysCache.isNotEmpty) return _paysCache;
    final response = await paysApi.getAllPays();
    _paysCache = response.status ? (response.data ?? []) : [];
    return _paysCache;
  }

  /// Pré-sélectionne le pays détecté depuis la langue/région du téléphone, pour
  /// épargner ce choix à l'utilisateur. Reste visible et modifiable.
  Future<void> _preselectPays() async {
    final liste = await fetchPays();
    final deviceCode = ui.PlatformDispatcher.instance.locale.countryCode;
    if (deviceCode == null || liste.isEmpty) return;

    for (final p in liste) {
      if ((p.code ?? '').toUpperCase() == deviceCode.toUpperCase()) {
        selectedPays = p;
        update();
        break;
      }
    }
  }

  /// Inscription en une étape : l'entreprise est créée avec un nom provisoire,
  /// modifiable ensuite depuis Profil > Mon entreprise.
  Future<void> submit() async {
    if (formKey1.currentState!.validate()) {
      final rep = await CChoiceMessageDialog.show(
        title: "Confirmation",
        message: "Voulez-vous vraiment créer ce compte ?",
      );

      if (rep == true) {
        final data = UserRegisterDto(
          email: emailCtl.text,
          password: passwordCtl.text,
          confirmPassword: passwordCtl.text,
          denominationEntreprise: "Mon entreprise",
          emailEntreprise: "",
          numeroEntreprise: "",
          pays: selectedPays!.id!,
          device: Env.deviceType,
          codeParrain: codeParrainCtl.text,
        );
        final res = await api.register(data).load();
        if (res.status) {
          user = res.data!;
          Get.offAll(() => const HomeWindows());
        } else {
          VoixGuide.lireSiActive(res.message);
        CMessageDialog.show(message: res.message);
        }
      }
    }
  }
}
