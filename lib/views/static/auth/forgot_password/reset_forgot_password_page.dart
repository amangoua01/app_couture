import 'package:ateliya/services/parcours_demarrage.dart';
import 'package:ateliya/tools/widgets/sika_bulle.dart';
import 'package:ateliya/tools/extensions/ternary_fn.dart';
import 'package:ateliya/tools/widgets/buttons/c_button.dart';
import 'package:ateliya/tools/widgets/inputs/c_text_form_field.dart';
import 'package:ateliya/views/controllers/auth/forgot_password/reset_forgot_password_page_vctl.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class ResetForgotPasswordPage extends StatelessWidget {
  final String email;
  final String otp;
  const ResetForgotPasswordPage(this.email, this.otp, {super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
        init: ResetForgotPasswordPageVctl(email, otp),
        builder: (ctl) {
          return Scaffold(
            appBar:
                AppBar(title: const Text("Réinitialisation du mot de passe")),
            body: Form(
              key: ctl.formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SikaBulle(cle: 'mdp_nouveau', texte: Narration.nouveauMotDePasse),
                  const SizedBox(height: 10),
                  CTextFormField(
                    controller: ctl.newPasswordCtl,
                    obscureText: ctl.passwordHide,
                    externalLabel: 'Nouveau mot de passe',
                    suffixIcon: IconButton(
                      onPressed: () {
                        ctl.passwordHide = !ctl.passwordHide;
                        ctl.update();
                      },
                      icon: Icon(
                        ternaryFn(
                          condition: ctl.passwordHide,
                          ifTrue: Icons.visibility,
                          ifFalse: Icons.visibility_off,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Veuillez saisir le nouveau mot de passe";
                      }
                      if (value.length < 6) {
                        return "Le mot de passe doit contenir au moins 6 caractères";
                      }
                      return null;
                    },
                  ),
                  CTextFormField(
                    controller: ctl.confirmPasswordCtl,
                    obscureText: ctl.confirmPasswordHide,
                    externalLabel: 'Confirmer le nouveau mot de passe',
                    suffixIcon: IconButton(
                      onPressed: () {
                        ctl.confirmPasswordHide = !ctl.confirmPasswordHide;
                        ctl.update();
                      },
                      icon: Icon(
                        ternaryFn(
                          condition: ctl.confirmPasswordHide,
                          ifTrue: Icons.visibility,
                          ifFalse: Icons.visibility_off,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Veuillez confirmer le nouveau mot de passe";
                      }
                      if (value != ctl.newPasswordCtl.text) {
                        return "Les mots de passe ne correspondent pas";
                      }
                      return null;
                    },
                  ),
                  const Gap(10),
                  CButton(
                    onPressed: ctl.submit,
                  ),
                ],
              ),
            ),
          );
        });
  }
}
