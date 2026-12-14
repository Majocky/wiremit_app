import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/services.dart';
import '../../data/camera_access.dart';

enum CameraGateState { checking, explain, denied, permanentlyDenied, starting, ready, unavailable, error }

/// Asks for the camera just in time, with an explanation first, handles
/// denied and permanently denied, and falls back gracefully when there is
/// no camera (simulators).
///
/// [builder] receives the state, the live camera (only when ready) and a
/// `preview` widget to place inside a frame: the camera feed, a placeholder,
/// or a message panel with the right button.
class CameraGate extends StatefulWidget {
  const CameraGate({super.key, required this.lens, required this.purpose, required this.builder});

  final CameraLensDirection lens;

  /// Why we need the camera, shown before the system prompt.
  final String purpose;
  final Widget Function(BuildContext context, CameraGateState state, CameraController? camera, Widget preview) builder;

  @override
  State<CameraGate> createState() => _CameraGateState();
}

class _CameraGateState extends State<CameraGate> with WidgetsBindingObserver {
  late final CameraAccess _access = context.read<AppServices>().cameraAccess;
  CameraGateState _state = CameraGateState.checking;
  CameraDescription? _description;
  CameraController? _camera;

  /// True while the system permission dialog is open. The dialog pauses and
  /// resumes the app; without this flag the resume handler would start a
  /// second camera at the same time as [_request] (found on an emulator).
  bool _requesting = false;

  /// True while a camera is being opened, so two never open at once.
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final camera = _camera;
    if (camera != null) _release(camera);
    super.dispose();
  }

  /// Disposing a controller whose preview never started throws inside the
  /// Android camera plugin, so failures here are ignored.
  Future<void> _release(CameraController camera) async {
    try {
      await camera.dispose();
    } catch (_) {
      // Nothing left to clean up.
    }
  }

  void _set(CameraGateState s) {
    if (mounted) setState(() => _state = s);
  }

  Future<void> _check() async {
    final cameras = await _access.cameras();
    if (!mounted) return;
    if (cameras.isEmpty) return _set(CameraGateState.unavailable);
    _description = cameras.firstWhere((c) => c.lensDirection == widget.lens, orElse: () => cameras.first);
    final status = await _access.status();
    switch (status) {
      case CameraPermission.granted:
        await _start();
      case CameraPermission.permanentlyDenied:
      case CameraPermission.restricted:
        _set(CameraGateState.permanentlyDenied);
      case CameraPermission.denied:
        // Never asked, or asked once: explain first, then ask.
        if (_state != CameraGateState.denied) _set(CameraGateState.explain);
    }
  }

  Future<void> _request() async {
    _requesting = true;
    final CameraPermission result;
    try {
      result = await _access.request();
    } finally {
      _requesting = false;
    }
    switch (result) {
      case CameraPermission.granted:
        await _start();
      case CameraPermission.permanentlyDenied:
      case CameraPermission.restricted:
        _set(CameraGateState.permanentlyDenied);
      case CameraPermission.denied:
        _set(CameraGateState.denied);
    }
  }

  Future<void> _start() async {
    final description = _description;
    if (description == null) return _set(CameraGateState.unavailable);
    if (_starting || _camera != null) return;
    _starting = true;
    _set(CameraGateState.starting);
    final camera = CameraController(description, ResolutionPreset.high, enableAudio: false);
    try {
      await camera.initialize();
    } on CameraException {
      await _release(camera);
      return _set(CameraGateState.error);
    } finally {
      _starting = false;
    }
    if (!mounted) {
      await _release(camera);
      return;
    }
    setState(() {
      _camera = camera;
      _state = CameraGateState.ready;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_requesting) return; // our own permission dialog, not the customer leaving
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      // Release the camera in the background, as the camera plugin requires.
      final camera = _camera;
      if (camera != null) {
        _camera = null;
        _release(camera);
        _set(CameraGateState.starting);
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_state == CameraGateState.starting && _camera == null) {
        _start();
      } else if (_state == CameraGateState.permanentlyDenied ||
          _state == CameraGateState.denied ||
          _state == CameraGateState.explain) {
        // The customer may have just allowed it in Settings.
        _check();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _state, _camera, _preview(context));
  }

  Widget _preview(BuildContext context) {
    final c = WmColors.of(context);
    switch (_state) {
      case CameraGateState.ready:
        final camera = _camera!;
        final size = camera.value.previewSize;
        if (size == null) return CameraPreview(camera);
        // Fill the frame (cover), keeping the camera's aspect ratio.
        return ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(width: size.height, height: size.width, child: CameraPreview(camera)),
          ),
        );
      case CameraGateState.checking:
      case CameraGateState.starting:
        return Semantics(label: 'Starting the camera', child: ColoredBox(color: c.surfaceMuted));
      case CameraGateState.unavailable:
        return _Panel(
          icon: Icons.no_photography_outlined,
          title: 'No camera on this device',
          message: "You can still continue: we'll use a sample photo, or you can upload a file.",
        );
      case CameraGateState.explain:
        return _Panel(
          icon: Icons.photo_camera_outlined,
          title: 'Allow camera access',
          message: widget.purpose,
          action: WmPrimaryButton(label: 'Continue', onPressed: _request),
        );
      case CameraGateState.denied:
        return _Panel(
          icon: Icons.no_photography_outlined,
          title: 'Camera access is off',
          message: 'We need the camera for this step. You can allow it, or upload a file instead.',
          action: WmSecondaryButton(label: 'Allow camera', onPressed: _request),
        );
      case CameraGateState.permanentlyDenied:
        return _Panel(
          icon: Icons.settings_outlined,
          title: 'Turn on the camera in Settings',
          message: 'Camera access is blocked for Wiremit. Open Settings, allow Camera, then come back.',
          action: WmSecondaryButton(label: 'Open Settings', onPressed: _access.openSettings),
        );
      case CameraGateState.error:
        return _Panel(
          icon: Icons.error_outline,
          title: "The camera didn't start",
          message: 'Close other apps that use the camera, then try again.',
          action: WmSecondaryButton(label: 'Try again', onPressed: _start),
        );
    }
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.icon, required this.title, required this.message, this.action});

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return ColoredBox(
      color: c.surfaceMuted,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(WmSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: c.textSecondary, size: 32),
              const SizedBox(height: WmSpace.sm),
              Text(title, textAlign: TextAlign.center, style: WmText.heading.copyWith(color: c.textPrimary)),
              const SizedBox(height: WmSpace.xs),
              Text(message, textAlign: TextAlign.center, style: WmText.caption.copyWith(color: c.textSecondary)),
              if (action != null) ...[const SizedBox(height: WmSpace.lg), action!],
            ],
          ),
        ),
      ),
    );
  }
}
