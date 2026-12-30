# Ateliya — App mobile (app_mobile)

App Flutter (GetX) pour les couturiers/ateliers, consommant l'API Symfony de `couture_apps`. C'est l'app de référence du produit : les versions web (`app_web`) doivent lui être fonctionnellement fidèles, pas l'inverse.

Ce fichier ne documente que ce qui n'est pas déjà évident en lisant le code : interdits, pièges déjà rencontrés, budgets à respecter. Pour la structure détaillée (`lib/views`, `lib/api`, `lib/data`), lire le code directement.

## Le reste du workspace

Dossier parmi sept d'un même projet (voir `ateliyaspace.code-workspace` dans `couture_apps`) :
- `Backend/couture_apps` — API Symfony consommée par cette app
- `Front-end/Tanstack/app_web` — portage web de cette app : **doit avoir toutes ses fonctions**, lire l'écran mobile correspondant avant de porter quoi que ce soit côté web
- `Front-end/Tanstack/admin_version2` — back-office admin séparé
- `Front-end/NextJs/mall_atelya` — site public Ateliya Mall, produit distinct
- `Video/ateliya_videos` — vidéos marketing (Remotion)

## Sécurité

- Secrets (clé Gemini, etc.) passent par `--dart-define` / `String.fromEnvironment`, jamais en dur dans le code. `.env` est gitignoré (`.env.example` sert de modèle) — ne jamais committer de vraies clés.
- `AppEnv` (`lib/tools/constants/app_env.dart`) sépare dev (`backend.ateliya.com`) et prod (`backendprod.ateliya.com`) : vérifier qu'une nouvelle fonctionnalité réseau respecte cette séparation plutôt que de coder une URL en dur.
- Le token JWT et les données de session sont sensibles : ne jamais les logger en clair, même en debug.

## Performance perçue

Le backend vise 2 à 3 secondes par appel API (voir `CLAUDE.md` de `couture_apps`) — côté mobile, cela doit se traduire par une UI qui **dégrade gracieusement** plutôt que de bloquer : état de chargement visible immédiatement, pas de `setState`/`update()` GetX coûteux dans une boucle, pagination des listes longues (ventes, modèles, notifications) plutôt que tout charger d'un coup, cache local (`lib/data/local`) pour éviter un aller-retour réseau à chaque réouverture d'écran quand c'est raisonnable.

## Design system

`lib/tools/constants/app_colors.dart` est la palette officielle de cette app (vert `primary` `#0A3A30`, or `secondary` `#D19E49`, etc.) et `lib/tools/widgets/inputs` les composants de champ/sélecteur de référence. Pour toute nouvelle UI :
- Réutiliser `AppColors` et les widgets de `lib/tools/widgets`, ne jamais introduire une couleur en dur ou importée d'un autre projet.
- Cette palette est **distincte** de celle du Mall (nuit dorée, voir `docs/CHARTE_VIDEO_ATELIYA_MALL.md` côté backend) et de celle d'`app_web`/`admin_version2` (vert sauge clair) — ce sont trois identités de produits différents, ne pas les mélanger même si les trois tournent autour du vert.

## Déploiement

- Pas de CI/fastlane : build et publication sur les stores (iOS `com.ateliya.app`, Android `com.ateliya.app`) manuels. Version dans `pubspec.yaml` (`version: x.y.z+build`), à incrémenter à chaque livraison.
- Branches : `main` = référence, `dev` = intégration, `feature/*`/`update_*` = travaux en cours. Pas d'équivalent `trueProduction` séparé comme côté backend — la publication store est l'étape de mise en prod.

## Contexte métier

Utilisateurs cibles : artisans/couturiers souvent peu ou pas scolarisés, acquisition difficile. Toute nouvelle fonctionnalité doit minimiser les étapes et les champs de configuration, pas les multiplier — un écran simple et guidé plutôt qu'exhaustif.
