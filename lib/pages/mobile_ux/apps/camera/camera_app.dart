import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/apps/camera/camera_controls.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_photo_preview_screen.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_snackbar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CameraApp extends ConsumerStatefulWidget {
  const CameraApp({super.key, required this.cameras});

  final List<CameraDescription> cameras;

  @override
  ConsumerState<CameraApp> createState() {
    return _CameraAppState();
  }
}

class _CameraAppState extends ConsumerState<CameraApp> with WidgetsBindingObserver, TickerProviderStateMixin {
  CameraController? controller;

  double _minAvailableZoom = 1.0;
  double _maxAvailableZoom = 1.0;
  double _currentScale = 1.0;
  double _baseScale = 1.0;

  // Counting pointers (number of user fingers on screen)
  int _pointers = 0;
  int _currentCameraIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    onNewCameraSelected(widget.cameras[0]);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    controller?.dispose();
    super.dispose();
  }

  // #docregion AppLifecycle
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = controller;

    // App state changed before we got the chance to initialize.
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCameraController(cameraController.description);
    }
  }

  // #enddocregion AppLifecycle

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        crossAxisAlignment: .stretch,
        children: <Widget>[
          const SizedBox(height: MobileMetrics.statusBarHeight),
          Expanded(child: _cameraPreviewWidget()),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: .spaceEvenly,
              children: [
                Expanded(
                  child: Center(
                    child: LastPhotoButton(
                      lastPhotoUrl: ref.watch(capturedPhotosProvider.select((p) => p.lastOrNull)),
                      onPressed: _openLastPhoto,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(child: ShutterButton(onPressed: onTakePictureButtonPressed)),
                ),
                Expanded(
                  child: Center(child: CameraSwitchButton(onPressed: widget.cameras.length > 1 ? _switchCamera : null)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cameraPreviewWidget() {
    final CameraController? cameraController = controller;

    if (cameraController == null || !cameraController.value.isInitialized) {
      return const SizedBox();
    } else {
      return Listener(
        onPointerDown: (_) => _pointers++,
        onPointerUp: (_) => _pointers--,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: _handleScaleStart,
              onScaleUpdate: _handleScaleUpdate,
              onTapDown: (TapDownDetails details) => onViewFinderTap(details, constraints),
              child: controller?.value == null ? const SizedBox() : controller?.buildPreview() ?? const SizedBox(),
            );
          },
        ),
      );
    }
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _baseScale = _currentScale;
  }

  Future<void> _handleScaleUpdate(ScaleUpdateDetails details) async {
    // When there are not exactly two fingers on screen don't scale
    if (controller == null || _pointers != 2) {
      return;
    }

    _currentScale = (_baseScale * details.scale).clamp(_minAvailableZoom, _maxAvailableZoom);

    await controller!.setZoomLevel(_currentScale);
  }

  void _switchCamera() {
    _currentCameraIndex = (_currentCameraIndex + 1) % widget.cameras.length;
    onNewCameraSelected(widget.cameras[_currentCameraIndex]);
  }

  /// Releases the camera before leaving: this screen is not kept alive.
  Future<void> _openLastPhoto() async {
    final photos = ref.read(capturedPhotosProvider);
    if (photos.isEmpty) return;
    final cameraController = controller;
    controller = null;
    await cameraController?.dispose();
    if (!mounted) return;
    ref.read(mobileNavProvider.notifier).push(GalleryPhotoPreviewScreen(initialIndex: photos.length - 1));
  }

  void showInSnackBar(String message) {
    ref.read(mobileSnackbarProvider.notifier).show(message);
  }

  void onViewFinderTap(TapDownDetails details, BoxConstraints constraints) {
    try {
      if (controller == null) {
        return;
      }

      final CameraController cameraController = controller!;

      final offset = Offset(
        details.localPosition.dx / constraints.maxWidth,
        details.localPosition.dy / constraints.maxHeight,
      );

      cameraController.setExposurePoint(offset);
      cameraController.setFocusPoint(offset);
    } catch (_) {}
  }

  Future<void> onNewCameraSelected(CameraDescription cameraDescription) async {
    if (controller != null) {
      return controller!.setDescription(cameraDescription);
    } else {
      return _initializeCameraController(cameraDescription);
    }
  }

  Future<void> _initializeCameraController(CameraDescription cameraDescription) async {
    final cameraController = CameraController(
      cameraDescription,
      ResolutionPreset.max,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    controller = cameraController;

    // If the controller is updated then update the UI.
    cameraController.addListener(() {
      if (mounted) {
        setState(() {});
      }
      if (cameraController.value.hasError) {
        showInSnackBar('Camera error ${cameraController.value.errorDescription}');
      }
    });

    try {
      await cameraController.initialize();
      await Future.wait(<Future<Object?>>[
        cameraController.getMaxZoomLevel().then((double value) => _maxAvailableZoom = value),
        cameraController.getMinZoomLevel().then((double value) => _minAvailableZoom = value),
      ]);
    } on CameraException catch (e) {
      switch (e.code) {
        case 'CameraAccessDenied':
          showInSnackBar('You have denied camera access.');
        default:
          _showCameraException(e);
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  void onTakePictureButtonPressed() {
    if (!(controller != null && controller!.value.isInitialized)) return;

    takePicture().then((XFile? file) {
      if (mounted) {
        if (file != null) ref.read(capturedPhotosProvider.notifier).add(file.path);
      }
    });
  }

  Future<XFile?> takePicture() async {
    final CameraController? cameraController = controller;
    if (cameraController == null || !cameraController.value.isInitialized) {
      showInSnackBar('Error: select a camera first.');
      return null;
    }

    if (cameraController.value.isTakingPicture) {
      // A capture is already pending, do nothing.
      return null;
    }

    try {
      final XFile file = await cameraController.takePicture();
      return file;
    } on CameraException catch (e) {
      _showCameraException(e);
      return null;
    }
  }

  void _showCameraException(CameraException e) {
    showInSnackBar('Error: ${e.code}\n${e.description}');
  }
}
