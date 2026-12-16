/// The apps on the simulated phone's home screen that can appear in Recent apps.
enum PhoneApp {
  gallery('Gallery', 'assets/images/app_icons/app-icon-photos.png', keepsStateInBackground: true),
  camera('Camera', 'assets/images/app_icons/app-icon-camera.png', keepsStateInBackground: false),
  portfolio('Portfolio', 'assets/images/app_icons/app-icon-portfolio.png', keepsStateInBackground: true);

  const PhoneApp(this.title, this.icon, {required this.keepsStateInBackground});

  final String title;
  final String icon;

  /// Whether the app stays mounted (tab, scroll position) while it is in the background.
  /// The camera is not: it must release the device when you leave it.
  final bool keepsStateInBackground;
}
