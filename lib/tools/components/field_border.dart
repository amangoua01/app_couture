import 'package:ateliya/tools/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Bordures et styles partagés par tous les champs de saisie.
///
/// Point unique de réglage : modifier une valeur ici se répercute sur les
/// champs texte, dates, sélecteurs simples et multiples de toute l'app.
abstract class FieldBorder {
  static const double radius = 16;

  static OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: color, width: width),
      );

  /// État par défaut : une teinte de marque déjà visible au repos — la même
  /// identité que le champ de recherche du Mall (bordure primary diluée),
  /// pour que tous les champs de saisie de l'app se reconnaissent du premier
  /// coup d'œil comme faisant partie d'Ateliya.
  static final enabled = _border(AppColors.primary.withValues(alpha: 0.6), 1.6);

  /// État actif : la couleur de marque monte en saturation, trait épaissi pour
  /// bien marquer le champ actuellement édité — comme le focus du Mall.
  static final focused = _border(AppColors.primary, 2);

  /// Valeur choisie dans un sélecteur (sans y être pour autant "en focus") :
  /// une marche entre le repos et le focus, pour que le champ rempli se
  /// distingue toujours du champ vide.
  static final selected = _border(AppColors.primary.withValues(alpha: 0.85), 1.8);

  static final error = _border(AppColors.danger, 1.2);

  static final focusedError = _border(AppColors.danger, 1.6);

  /// Champ non modifiable : plus clair pour ne pas attirer l'œil.
  static final disabled = _border(AppColors.ligthGrey);

  static final enabledSearch = OutlineInputBorder(
    borderRadius: BorderRadius.circular(33),
    borderSide: const BorderSide(color: AppColors.primary),
  );

  /// Libellé affiché au-dessus du champ.
  static const labelStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
    letterSpacing: -0.1,
  );

  static final hintStyle = TextStyle(
    fontSize: 14,
    color: Colors.grey[400],
    fontWeight: FontWeight.w400,
  );

  static const contentPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 15,
  );

  /// Fond d'un champ désactivé, pour le distinguer d'un champ saisissable.
  static final disabledFillColor = Colors.grey[50];
}
