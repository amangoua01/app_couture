import 'package:ateliya/views/static/auth/forgot_password/forgot_password_page.dart';
import 'package:ateliya/views/static/auth/login_page.dart';
import 'package:ateliya/views/static/auth/register/register_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'store_harness.dart';

Widget _app(Widget w) => GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Geist', useMaterial3: true),
      home: w,
    );

void main() {
  final pages = <String, Widget>{
    'auth_login': const LoginPage(),
    'auth_inscription1': const RegisterPage(),
    'auth_oublie': const ForgotPasswordPage(),
  };
  pages.forEach((nom, page) {
    testWidgets(nom, (t) async {
      SharedPreferences.setMockInitialValues({'voix_guide.active': false});
      await loadStoreFonts();
      Get.reset();
      await shoot(t, nom, _app(page));
    });
  });
}
