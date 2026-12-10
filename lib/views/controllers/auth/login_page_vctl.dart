import 'package:ateliya/services/voix_guide.dart';
import 'package:ateliya/api/auth_api.dart';
import 'package:ateliya/tools/components/session_manager_view_controller.dart';
import 'package:ateliya/tools/extensions/future.dart';
import 'package:ateliya/tools/widgets/messages/c_message_dialog.dart';
import 'package:ateliya/views/static/home/home_windows.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginPageVctl extends SessionManagerViewController {
  final loginCtl = TextEditingController();
  final passwordCtl = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final api = AuthApi();
  bool passwordHide = true;
  Future<void> submit() async {
    if (formKey.currentState!.validate()) {
      final res = await api
          .login(login: loginCtl.text, password: passwordCtl.text)
          .load();
      if (res.status) {
        user = res.data!;
        await res.data!.saveInCache();
        Get.offAll(() => const HomeWindows());
      } else {
        VoixGuide.lireSiActive(res.message);
        CMessageDialog.show(message: res.message);
      }
    }
  }
}
