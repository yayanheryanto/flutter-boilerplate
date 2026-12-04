import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';

import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/services/permission_service.dart';
import 'package:emas/core/utils/navigation_extension.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Kamera foto KTP dengan bingkai panduan (area NIK & pas foto).
///
/// Hasil foto dipotong sesuai bingkai, jadi yang dikirim ke OCR hanya area
/// KTP. `pop` dengan [File] hasil potongan, atau `null` bila dibatalkan.
class KtpCameraPage extends StatefulWidget {
  const KtpCameraPage({super.key});

  @override
  State<KtpCameraPage> createState() => _KtpCameraPageState();
}

enum _CameraIssue { none, permissionDenied, unavailable }

class _KtpCameraPageState extends State<KtpCameraPage> with WidgetsBindingObserver {
  /// Separuh tombol kamera (64) di bawah area preview.
  static const double _shutterOverlap = 32;

  CameraController? _controller;
  _CameraIssue _issue = _CameraIssue.none;
  bool _isCapturing = false;

  /// Hasil potongan, ditampilkan untuk konfirmasi.
  File? _photo;

  /// Ukuran area preview terakhir; dipakai memetakan bingkai ke foto.
  Size _boxSize = Size.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final ctrl = _controller;
      if (ctrl == null) return;
      setState(() => _controller = null);
      unawaited(ctrl.dispose());
    } else if (state == AppLifecycleState.resumed && _controller == null && _photo == null) {
      // Termasuk kembali dari Pengaturan setelah memberi izin kamera.
      unawaited(_initCamera());
    }
  }

  Future<void> _initCamera() async {
    setState(() => _issue = _CameraIssue.none);
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _issue = _CameraIssue.unavailable);
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final ctrl = CameraController(
        back,
        // Cukup tajam untuk OCR tanpa file terlalu besar.
        ResolutionPreset.veryHigh,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await ctrl.initialize();
      // Flash memantul di permukaan KTP yang mengilap.
      await ctrl.setFlashMode(FlashMode.off);
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() => _controller = ctrl);
    } on CameraException catch (e) {
      if (!mounted) return;
      final denied = e.code.startsWith('CameraAccessDenied') || e.code == 'CameraAccessRestricted';
      setState(() => _issue = denied ? _CameraIssue.permissionDenied : _CameraIssue.unavailable);
    } catch (_) {
      if (mounted) setState(() => _issue = _CameraIssue.unavailable);
    }
  }

  Future<void> _capture() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized || _isCapturing || _boxSize.isEmpty) return;

    setState(() => _isCapturing = true);
    try {
      final shot = await ctrl.takePicture();
      final previewSize = ctrl.value.previewSize!;
      final cropped = await _cropToFrame(
        sourcePath: shot.path,
        box: _boxSize,
        frame: _KtpFrame.rectIn(_boxSize),
        // previewSize selalu landscape; tampilannya portrait.
        previewAspect: previewSize.height / previewSize.width,
      );
      if (mounted) setState(() => _photo = cropped);
    } catch (_) {
      if (mounted) AppSnackbar.error(context, 'Gagal mengambil foto. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  void _retake() {
    setState(() => _photo = null);
    if (_controller == null) unawaited(_initCamera());
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _photo != null;

    return AppScaffoldWrapper(
      backgroundColor: AppColors.white,
      appBar: AppPageBar(title: 'Foto KTP', onBack: () => context.popOrGo()),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.sm, AppSpacings.md, AppSpacings.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(
                hasPhoto ? 'Periksa Foto KTP' : 'Ambil Foto KTP',
                variant: AppTextVariant.headlineSmall,
                fontWeight: FontWeight.bold,
              ),
              const AppSpacer.md(),
              Expanded(
                child: Stack(
                  children: [
                    // Tombol kamera menumpang di tepi bawah area preview; ruang
                    // di bawahnya tetap di dalam Stack agar tombol bisa di-tap.
                    Positioned.fill(
                      bottom: hasPhoto ? 0 : _shutterOverlap,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            _boxSize = constraints.biggest;
                            return ColoredBox(color: AppColors.neutral700, child: _buildViewport());
                          },
                        ),
                      ),
                    ),
                    if (!hasPhoto)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Center(
                          child: _ShutterButton(
                            isBusy: _isCapturing,
                            onTap: _controller == null ? null : _capture,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const AppSpacer.md(),
              AppText(
                hasPhoto
                    ? 'Pastikan NIK, pas foto, dan tulisan pada KTP terlihat jelas dan tidak terpotong.'
                    : 'Tempatkan KTP di dalam area yang tersedia.',
                variant: AppTextVariant.bodySmall,
                color: AppColors.textLabel,
                textAlign: TextAlign.center,
              ),
              if (hasPhoto) ...[
                const AppSpacer.md(),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(label: 'Foto Ulang', variant: AppButtonVariant.outlined, onPressed: _retake),
                    ),
                    const AppSpacer.sm(horizontal: true),
                    Expanded(
                      child: AppButton(label: 'Gunakan Foto', onPressed: () => context.pop(_photo)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewport() {
    final photo = _photo;
    if (photo != null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacings.md),
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Image.file(photo, fit: BoxFit.contain),
          ),
        ),
      );
    }

    switch (_issue) {
      case _CameraIssue.permissionDenied:
        return _CameraMessage(
          message: 'Izin kamera belum diberikan. Aktifkan izin kamera untuk memfoto KTP.',
          actionLabel: 'Buka Pengaturan',
          onAction: () => unawaited(getIt<PermissionService>().openSettings()),
        );
      case _CameraIssue.unavailable:
        return _CameraMessage(
          message: 'Kamera tidak dapat dibuka.',
          actionLabel: 'Coba Lagi',
          onAction: () => unawaited(_initCamera()),
        );
      case _CameraIssue.none:
        break;
    }

    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(color: AppColors.white));
    }

    final previewSize = ctrl.value.previewSize!;
    return Stack(
      fit: StackFit.expand,
      children: [
        FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: previewSize.height,
            height: previewSize.width,
            child: CameraPreview(ctrl),
          ),
        ),
        const CustomPaint(painter: _KtpFramePainter()),
      ],
    );
  }
}

/// Posisi bingkai KTP di dalam area preview. Dipakai bersama oleh painter
/// dan pemotongan foto, jadi yang dipotong sama dengan yang terlihat.
abstract final class _KtpFrame {
  /// Rasio KTP (ID-1): 85,6 × 54 mm.
  static const double aspectRatio = 85.6 / 54;
  static const double horizontalMargin = AppSpacings.md;
  static const double radius = 12;

  static Rect rectIn(Size box) {
    final width = box.width - horizontalMargin * 2;
    final height = width / aspectRatio;
    return Rect.fromLTWH(horizontalMargin, (box.height - height) / 2, width, height);
  }
}

class _KtpFramePainter extends CustomPainter {
  const _KtpFramePainter();

  static const _guide = Color(0xFFFFB59E);

  @override
  void paint(Canvas canvas, Size size) {
    final frame = _KtpFrame.rectIn(size);
    final card = RRect.fromRectAndRadius(frame, const Radius.circular(_KtpFrame.radius));

    // Gelapkan area di luar bingkai.
    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), Path()..addRRect(card)),
      Paint()..color = AppColors.black.withValues(alpha: 0.55),
    );

    canvas.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = AppColors.white,
    );

    final guide = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = _guide;
    final w = frame.width;
    final h = frame.height;

    // Posisi relatif mengikuti tata letak e-KTP (diukur dari contoh KTP).
    // Label "NIK" + kotak NIK (kiri atas).
    final label = TextPainter(
      text: TextSpan(
        text: 'NIK',
        style: TextStyle(color: _guide, fontSize: h * 0.075, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final nikTop = frame.top + h * 0.15;
    label.paint(canvas, Offset(frame.left + w * 0.03, nikTop + (h * 0.09 - label.height) / 2));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(frame.left + w * 0.2, nikTop, w * 0.47, h * 0.09),
        const Radius.circular(4),
      ),
      guide,
    );

    // Pas foto (kanan; di bawahnya tempat & tanggal terbit, di luar kotak).
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(frame.left + w * 0.70, frame.top + h * 0.19, w * 0.255, h * 0.50),
        const Radius.circular(6),
      ),
      guide,
    );
  }

  @override
  bool shouldRepaint(_KtpFramePainter oldDelegate) => false;
}

/// Potong foto kamera ke area bingkai (sedikit dilebihkan agar tepi KTP tidak
/// terpotong), lalu simpan sebagai JPEG baru. Dikerjakan di isolate.
///
/// Preview ditampilkan `BoxFit.cover` di [box]; foto bisa beresolusi/rasio
/// lain, jadi pemetaan lewat koordinat relatif terhadap area preview, dengan
/// asumsi foto = preview yang diperluas dari tengah.
Future<File> _cropToFrame({
  required String sourcePath,
  required Size box,
  required Rect frame,
  required double previewAspect,
}) async {
  final bytes = await File(sourcePath).readAsBytes();
  final boxW = box.width;
  final boxH = box.height;
  final area = frame.inflate(frame.width * 0.03);
  final (areaL, areaT, areaR, areaB) = (area.left, area.top, area.right, area.bottom);

  final jpg = await Isolate.run(() {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw const FormatException('Foto tidak bisa dibaca');
    final photo = img.bakeOrientation(decoded);

    // Ukuran preview saat ditampilkan cover di box.
    final dispW = math.max(boxW, boxH * previewAspect);
    final dispH = dispW / previewAspect;
    final offX = (dispW - boxW) / 2;
    final offY = (dispH - boxH) / 2;

    // Bagian foto yang sama dengan preview (crop tengah ke rasio preview).
    final photoAspect = photo.width / photo.height;
    final regionW = photoAspect > previewAspect ? photo.height * previewAspect : photo.width.toDouble();
    final regionH = regionW / previewAspect;
    final regionX = (photo.width - regionW) / 2;
    final regionY = (photo.height - regionH) / 2;

    double toX(double x) => regionX + (x + offX) / dispW * regionW;
    double toY(double y) => regionY + (y + offY) / dispH * regionH;

    final left = toX(areaL).clamp(0, photo.width - 1).round();
    final top = toY(areaT).clamp(0, photo.height - 1).round();
    final right = toX(areaR).clamp(left + 1, photo.width).round();
    final bottom = toY(areaB).clamp(top + 1, photo.height).round();

    var cropped = img.copyCrop(photo, x: left, y: top, width: right - left, height: bottom - top);
    if (cropped.width > 1600) cropped = img.copyResize(cropped, width: 1600);
    return img.encodeJpg(cropped, quality: 90);
  });

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/ktp_${DateTime.now().millisecondsSinceEpoch}.jpg');
  await file.writeAsBytes(jpg, flush: true);
  // File asli kamera tidak dipakai lagi.
  unawaited(File(sourcePath).delete().catchError((Object _) => File(sourcePath)));
  return file;
}

class _ShutterButton extends StatelessWidget {
  final bool isBusy;
  final VoidCallback? onTap;

  const _ShutterButton({required this.isBusy, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary500,
      shape: const CircleBorder(side: BorderSide(color: AppColors.white, width: 4)),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: isBusy ? null : onTap,
        child: SizedBox.square(
          dimension: 64,
          child: Center(
            child: isBusy
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.onPrimary),
                  )
                : const Icon(Icons.photo_camera_outlined, size: 30, color: AppColors.onPrimary),
          ),
        ),
      ),
    );
  }
}

class _CameraMessage extends StatelessWidget {
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _CameraMessage({required this.message, required this.actionLabel, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacings.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.no_photography_outlined, size: 40, color: AppColors.white),
          const AppSpacer.md(),
          AppText(message, color: AppColors.white, textAlign: TextAlign.center),
          const AppSpacer.md(),
          AppButton(label: actionLabel, onPressed: onAction, size: AppButtonSize.small),
        ],
      ),
    );
  }
}
