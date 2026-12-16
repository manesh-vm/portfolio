import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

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
    _focusTimer?.cancel();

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
    final latest = ref.watch(galleryPhotosProvider.select((p) => p.lastOrNull));
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        crossAxisAlignment: .stretch,
        children: <Widget>[
          const SizedBox(height: MobileMetrics.statusBarHeight),
          _topBar(),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _cameraPreviewWidget(),
                const ViewfinderGrid(),
                if (_focusPoint != null)
                  Positioned(
                    left: _focusPoint!.dx - 32,
                    top: _focusPoint!.dy - 32,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _focusVisible ? 1 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: const FocusRing(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: SizedBox(
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ZoomPill(stops: _zoomStops, selected: _zoomIndex, onSelected: _selectZoom),
                  Positioned(
                    right: 16,
                    child: DotsButton(onPressed: () => showInSnackBar('Not available in this preview')),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 10, 0, 8),
            child: Row(
              children: [
                Expanded(
                  child: Center(
                    child: LastPhotoButton(lastPhotoUrl: latest, onPressed: _openLastPhoto),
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
          ModeSelector(onOther: (mode) => showInSnackBar('Only Photo mode is available')),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _topBar() {
    return SizedBox(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TopBarButton(
            tooltip: 'Flash ${_flash.name}',
            icon: switch (_flash) {
              FlashMode.off => Icons.flash_off,
              FlashMode.auto => Icons.flash_auto,
              _ => Icons.flash_on,
            },
            onPressed: _toggleFlash,
          ),
          TopBarButton(
            tooltip: 'Picture size',
            text: '12M',
            onPressed: () => showInSnackBar('Not available in this preview'),
          ),
          TopBarButton(
            tooltip: 'Timer',
            icon: Icons.timer_outlined,
            onPressed: () => showInSnackBar('Not available in this preview'),
          ),
          TopBarButton(
            tooltip: 'Effects',
            icon: Icons.auto_awesome_outlined,
            onPressed: () => showInSnackBar('Not available in this preview'),
          ),
          const SizedBox(width: 6),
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
              child: ClipRect(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: _digitalZoom),
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                  child: controller?.value == null ? const SizedBox() : controller?.buildPreview() ?? const SizedBox(),
                ),
              ),
            );
          },
        ),
      );
    }
  }

  static const List<double> _zoomStops = [0.6, 1, 2, 3, 10];
  int _zoomIndex = 1;
  FlashMode _flash = FlashMode.off;
  Offset? _focusPoint;
  bool _focusVisible = false;
  Timer? _focusTimer;

  /// Zoom the user asked for (1 is no zoom).
  double _zoom = 1;

  /// 1x is slightly zoomed in, which leaves room to show the camera's full frame as .6x.
  static const double _baseCrop = 1.2;

  /// How far into the camera's full frame the picture is. .6x is the whole frame (1.0).
  double get _totalZoom => math.max(1.0, _zoom * _baseCrop);

  /// Zoom applied to the picture itself, for what the camera cannot zoom (all of it on most webcams).
  double get _digitalZoom => _totalZoom > _maxAvailableZoom ? _totalZoom / _maxAvailableZoom : 1;

  Future<void> _selectZoom(int index) async {
    setState(() => _zoomIndex = index);
    await _applyZoom(_zoomStops[index]);
  }

  /// Uses the camera's own zoom as far as it goes, and crops the picture digitally for the rest.
  Future<void> _applyZoom(double zoom) async {
    setState(() => _zoom = zoom.clamp(_zoomStops.first, _zoomStops.last));
    _currentScale = _totalZoom.clamp(_minAvailableZoom, _maxAvailableZoom);
    final cameraController = controller;
    if (cameraController == null || !cameraController.value.isInitialized) return;
    try {
      await cameraController.setZoomLevel(_currentScale);
    } catch (_) {
      // Zoom is not supported at all (many webcams): everything is digital.
      _maxAvailableZoom = 1;
      if (mounted) setState(() {});
    }
  }

  /// Crops a captured picture to what the digitally zoomed viewfinder showed.
  Future<String> _cropToZoom(XFile file, double factor) async {
    try {
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      final paint = Paint()..filterQuality = FilterQuality.high;
      final full = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
      // Keep the middle part, as the zoomed viewfinder shows.
      final w = image.width / factor;
      final h = image.height / factor;
      canvas.drawImageRect(image, Rect.fromLTWH((image.width - w) / 2, (image.height - h) / 2, w, h), full, paint);
      final cropped = await recorder.endRecording().toImage(image.width, image.height);
      final png = await cropped.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) return file.path;
      final path = XFile.fromData(png.buffer.asUint8List(), mimeType: 'image/png', name: 'zoom.png').path;
      return path.isEmpty ? file.path : path;
    } catch (_) {
      return file.path;
    }
  }

  Future<void> _toggleFlash() async {
    final next = switch (_flash) {
      FlashMode.off => FlashMode.auto,
      FlashMode.auto => FlashMode.always,
      _ => FlashMode.off,
    };
    setState(() => _flash = next);
    try {
      await controller?.setFlashMode(next);
    } catch (_) {}
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _baseScale = _zoom;
  }

  Future<void> _handleScaleUpdate(ScaleUpdateDetails details) async {
    // When there are not exactly two fingers on screen don't scale
    if (controller == null || _pointers != 2) {
      return;
    }

    final zoom = (_baseScale * details.scale).clamp(_zoomStops.first, 10.0);
    // Keep the pill on the step nearest to the pinched zoom.
    var nearest = 0;
    for (var i = 1; i < _zoomStops.length; i++) {
      if ((_zoomStops[i] - zoom).abs() < (_zoomStops[nearest] - zoom).abs()) nearest = i;
    }
    if (nearest != _zoomIndex && mounted) setState(() => _zoomIndex = nearest);
    await _applyZoom(zoom);
  }

  void _switchCamera() {
    _currentCameraIndex = (_currentCameraIndex + 1) % widget.cameras.length;
    onNewCameraSelected(widget.cameras[_currentCameraIndex]);
  }

  /// Releases the camera before leaving: this screen is not kept alive.
  Future<void> _openLastPhoto() async {
    final photos = ref.read(galleryPhotosProvider);
    if (photos.isEmpty) return;
    final cameraController = controller;
    controller = null;
    await cameraController?.dispose();
    if (!mounted) return;
    // The newest photo comes first, like the Gallery, so it is the left-most in the strip.
    final newestFirst = photos.reversed.toList();
    ref.read(mobileNavProvider.notifier).push(GalleryPhotoPreviewScreen(initialIndex: 0, sequence: newestFirst));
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
      // Show the focus ring for a moment where the viewfinder was tapped.
      setState(() {
        _focusPoint = details.localPosition;
        _focusVisible = true;
      });
      _focusTimer?.cancel();
      _focusTimer = Timer(const Duration(milliseconds: 1100), () {
        if (mounted) setState(() => _focusVisible = false);
      });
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
      // 1x is slightly zoomed in from the start.
      await _applyZoom(_zoom);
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

    final digital = _digitalZoom;
    takePicture().then((XFile? file) async {
      if (file == null) return;
      final path = digital > 1.01 ? await _cropToZoom(file, digital) : file.path;
      if (mounted) ref.read(capturedPhotosProvider.notifier).add(path);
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
