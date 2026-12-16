import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_app.dart';
import 'package:portfolio/pages/mobile_ux/apps/camera/camera_app.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/portfolio_app.dart';
import 'package:portfolio/pages/mobile_ux/utils/app_time.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/state/phone_app.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_snackbar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/widgets/bouncing_button.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_dialog.dart';

class MobileHomeScreen extends ConsumerStatefulWidget {
  const MobileHomeScreen({super.key});

  @override
  ConsumerState<MobileHomeScreen> createState() => _MobileHomeScreenState();
}

class _MobileHomeScreenState extends ConsumerState<MobileHomeScreen> {
  MobileNavController get _nav => ref.read(mobileNavProvider.notifier);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(image: AssetImage('assets/images/wallpaper.webp'), fit: .cover),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: MobileMetrics.statusBarHeight),

            _buildTimeHomeWidget(),

            const Spacer(),

            _buildHomeIconGrid(),

            _buildGoogleSearchBarHomeWidget(),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeHomeWidget() {
    return Padding(
      padding: const EdgeInsets.only(top: 45),
      child: ValueListenableBuilder(
        valueListenable: AppTime.listenable,
        builder: (context, time, _) => Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            Text(
              DateFormat('h:mm').format(time),
              textAlign: .center,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 56,
                height: 1.05,
                fontWeight: FontWeight.w300,
                letterSpacing: -1.5,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              DateFormat('EEE, MMM d').format(time),
              textAlign: .center,
              style: const TextStyle(color: Colors.black87, fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoogleSearchBarHomeWidget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        margin: const EdgeInsets.only(top: 2),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(100),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 14, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Image.asset('assets/images/ic-google-g.png', height: 18, width: 18),
            const Spacer(),
            const Icon(Icons.mic, color: Colors.black87, size: 20),
            const SizedBox(width: 10),
            Image.asset('assets/images/ic-google-lens.png', height: 18, width: 18, color: Colors.black87),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeIconGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: 9 / 11),
        children: [
          BouncingButton(icon: 'assets/images/app_icons/app-icon-phone.png', name: 'Phone', onTap: _onAppOpenPhone),
          BouncingButton(icon: 'assets/images/app_icons/app-icon-photos.png', name: 'Gallery', onTap: _onAppOpenPhotos),
          BouncingButton(icon: 'assets/images/app_icons/app-icon-camera.png', name: 'Camera', onTap: _onAppOpenCamera),
          BouncingButton(
            icon: 'assets/images/app_icons/app-icon-portfolio.png',
            name: 'Portfolio',
            onTap: _onAppOpenPortfolio,
            showRipple: true,
          ),
        ],
      ),
    );
  }

  void _onAppOpenPortfolio() {
    _nav.launchApp(PhoneApp.portfolio, const PortfolioApp());
  }

  void _onAppOpenPhone() {
    showMobileDialog<void>(
      context,
      title: 'Phone is not available yet',
      actions: const [MobileDialogAction('OK', null)],
    );
  }

  Future<void> _onAppOpenCamera() async {
    try {
      final List<CameraDescription> cameras = await availableCameras();
      if (!mounted) return;
      if (cameras.isEmpty) {
        message('No cameras found');
      } else {
        _nav.launchApp(PhoneApp.camera, CameraApp(cameras: cameras));
      }
    } catch (_, _) {
      message('Unable to open Camera');
    }
  }

  void _onAppOpenPhotos() {
    _nav.launchApp(PhoneApp.gallery, const GalleryApp());
  }

  void message(String message) {
    ref.read(mobileSnackbarProvider.notifier).show(message);
  }
}
