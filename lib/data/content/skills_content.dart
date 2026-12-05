import 'package:portfolio/data/models/models.dart';

/// Skill groups shown in "Technical Expertise".
const List<SkillCategory> skillsContent = [
  SkillCategory(
    title: 'Core Expertise',
    skills: [
      Skill(label: 'Flutter', assetPng: 'assets/images/skills/skill-icon-flutter.png'),
      Skill(label: 'Dart', assetPng: 'assets/images/skills/skill-icon-dart.png'),
      Skill(
        label: 'Cross-platform Application Architecture (Mobile, Web, Desktop)',
        assetPng: 'assets/images/skills/skill-icon-cross-platform.webp',
      ),
      Skill(label: '.NET MAUI', assetPng: 'assets/images/skills/skill-icon-dotnet-maui.webp'),
      Skill(label: 'Native Android', assetPng: 'assets/images/skills/skill-icon-android.png'),
    ],
  ),
  SkillCategory(
    title: 'Architecture & State Management',
    skills: [
      Skill(label: 'Clean Architecture', assetPng: 'assets/images/skills/skill-icon-clean-architecture.webp'),
      Skill(label: 'BLoC', assetPng: 'assets/images/skills/skill-icon-bloc.webp'),
      Skill(label: 'MVVM', assetPng: 'assets/images/skills/skill-icon-mvvm.webp'),
      Skill(label: 'Riverpod', assetPng: 'assets/images/skills/skill-icon-riverpod.webp'),
      Skill(label: 'Provider', assetPng: 'assets/images/skills/skill-icon-flutter.png'),
      Skill(label: 'Dependency Injection', assetPng: 'assets/images/skills/skill-icon-dependency-injection.webp'),
    ],
  ),
  SkillCategory(
    title: 'Mobile & Platform Development',
    skills: [
      Skill(label: 'Android', assetPng: 'assets/images/skills/skill-icon-android.png'),
      Skill(label: 'iOS', assetPng: 'assets/images/skills/skill-icon-ios.png'),
      Skill(label: 'macOS', assetPng: 'assets/images/skills/skill-icon-macos.webp'),
      Skill(label: 'Windows', assetPng: 'assets/images/skills/skill-icon-windows.webp'),
      Skill(label: 'Linux', assetPng: 'assets/images/skills/skill-icon-linux.webp'),
    ],
  ),
  SkillCategory(
    title: 'Backend & APIs',
    skills: [
      Skill(label: 'REST APIs', assetPng: 'assets/images/skills/skill-icon-rest-api.webp'),
      Skill(label: 'WebSockets', assetPng: 'assets/images/skills/skill-icon-websockets.webp'),
      Skill(label: 'Node.js', assetPng: 'assets/images/skills/skill-icon-node-js.png'),
      Skill(label: 'ASP.NET Core', assetPng: 'assets/images/skills/skill-icon-asp-net.png'),
      Skill(label: 'PHP', assetPng: 'assets/images/skills/skill-icon-php-laravel.png'),
    ],
  ),
  SkillCategory(
    title: 'Data & Storage',
    skills: [
      Skill(label: 'Drift (SQLite ORM)', assetPng: 'assets/images/skills/skill-icon-drift.webp'),
      Skill(label: 'Firebase Firestore', assetPng: 'assets/images/skills/skill-icon-firestore.png'),
      Skill(label: 'Realtime Database', assetPng: 'assets/images/skills/skill-icon-firebase-realtime-database.webp'),
      Skill(label: 'SQLite', assetPng: 'assets/images/skills/skill-icon-sqlite.png'),
      Skill(label: 'MySQL', assetPng: 'assets/images/skills/skill-icon-my-sql.png'),
      Skill(label: 'PostgreSQL', assetPng: 'assets/images/skills/skill-icon-postgresql.webp'),
    ],
  ),
  SkillCategory(
    title: 'Firebase & Cloud Services',
    skills: [
      Skill(label: 'Authentication', assetPng: 'assets/images/skills/skill-icon-firebase-auth.webp'),
      Skill(label: 'FCM', assetPng: 'assets/images/skills/skill-icon-firebase-cloud-messaging.webp'),
      Skill(label: 'Crashlytics', assetPng: 'assets/images/skills/skill-icon-firebase-crashlytics.webp'),
      Skill(label: 'Remote Config', assetPng: 'assets/images/skills/skill-icon-firebase-remote-config.webp'),
      Skill(label: 'Analytics', assetPng: 'assets/images/skills/skill-icon-firebase-analytics.webp'),
      Skill(label: 'Supabase', assetPng: 'assets/images/skills/skill-icon-supabase.webp'),
    ],
  ),
  SkillCategory(
    title: 'Integrations & Advanced Features',
    skills: [
      Skill(label: 'Esri ArcGIS', assetPng: 'assets/images/skills/skill-icon-arcgis.webp'),
      Skill(label: 'Google Maps', assetPng: 'assets/images/skills/skill-icon-google-maps.webp'),
      Skill(label: 'Payment gateway & Banking APIs', assetPng: 'assets/images/skills/skill-icon-payment-banking.webp'),
      Skill(label: 'Push Notifications', assetPng: 'assets/images/skills/skill-icon-push-notifications.webp'),
      Skill(label: 'Location Tracking', assetPng: 'assets/images/skills/skill-icon-location-tracking.webp'),
      Skill(label: 'Deep Linking', assetPng: 'assets/images/skills/skill-icon-deep-linking.webp'),
      Skill(label: 'RFID scan', assetPng: 'assets/images/skills/skill-icon-rfid.webp'),
    ],
  ),
  SkillCategory(
    title: 'CI/CD & Tooling',
    skills: [
      Skill(label: 'GitHub Actions', assetPng: 'assets/images/skills/skill-icon-github.png'),
      Skill(label: 'Azure DevOps', assetPng: 'assets/images/skills/skill-icon-azure-devops.webp'),
      Skill(label: 'Shorebird', assetPng: 'assets/images/skills/skill-icon-shorebird.webp'),
      Skill(label: 'Melos (monorepo)', assetPng: 'assets/images/skills/skill-icon-melos.webp'),
      Skill(label: 'Git', assetPng: 'assets/images/skills/skill-icon-git.png'),
    ],
  ),
  SkillCategory(
    title: 'Store Publishing',
    skills: [
      Skill(label: 'App Store', assetPng: 'assets/images/stores/store-appstore.webp'),
      Skill(label: 'Play Store', assetPng: 'assets/images/stores/store-play.webp'),
      Skill(label: 'Microsoft Store', assetPng: 'assets/images/stores/store-microsoft.webp'),
      Skill(label: 'Snap Store', assetPng: 'assets/images/stores/store-snap.webp'),
    ],
  ),
];
