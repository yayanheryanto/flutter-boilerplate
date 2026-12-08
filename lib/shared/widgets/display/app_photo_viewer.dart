import 'package:material_ui/material_ui.dart';

import 'package:emas/shared/widgets/display/app_image.dart';

/// Tampilan foto layar penuh: latar hitam, cubit untuk zoom (1–4×), ketuk dua
/// kali untuk zoom / kembali, tombol tutup di kiri atas.
///
/// ```dart
/// await AppPhotoViewer.show(context, src: url, title: 'Foto KTP');
/// ```
class AppPhotoViewer extends StatefulWidget {
  final String src;
  final String? title;

  const AppPhotoViewer({super.key, required this.src, this.title});

  static Future<void> show(BuildContext context, {required String src, String? title}) {
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (_, _, _) => AppPhotoViewer(src: src, title: title),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  State<AppPhotoViewer> createState() => _AppPhotoViewerState();
}

class _AppPhotoViewerState extends State<AppPhotoViewer> {
  static const double _maxScale = 4;
  static const double _doubleTapScale = 2.5;

  final _controller = TransformationController();
  TapDownDetails? _doubleTapDetails;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Ketuk dua kali: zoom ke titik yang diketuk, atau kembali ke ukuran awal.
  void _onDoubleTap() {
    if (_controller.value.getMaxScaleOnAxis() > 1) {
      _controller.value = Matrix4.identity();
      return;
    }
    final position = _doubleTapDetails?.localPosition ?? Offset.zero;
    _controller.value = Matrix4.identity()
      ..translateByDouble(-position.dx * (_doubleTapScale - 1), -position.dy * (_doubleTapScale - 1), 0, 1)
      ..scaleByDouble(_doubleTapScale, _doubleTapScale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Tutup',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: widget.title == null ? null : Text(widget.title!, style: const TextStyle(color: Colors.white)),
      ),
      body: GestureDetector(
        onDoubleTapDown: (details) => _doubleTapDetails = details,
        onDoubleTap: _onDoubleTap,
        child: InteractiveViewer(
          transformationController: _controller,
          maxScale: _maxScale,
          child: SizedBox.expand(
            child: AppImage(
              src: widget.src,
              fit: BoxFit.contain,
              errorWidget: const Center(
                child: Icon(Icons.broken_image_outlined, size: 56, color: Colors.white54),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
