import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/auction/presentation/bloc/npl_verify/npl_verify_cubit.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/buttons/app_button.dart';
import 'package:emas/shared/widgets/typography/app_text.dart';

/// Tombol "Ikut Lelang": minta NPL dulu, lalu buka live auction bila valid.
/// Selesai saat halaman live auction ditutup (atau dialog dibatalkan).
Future<void> joinLiveAuction(BuildContext context, String auctionId) async {
  final verified = await NplDialog.show(context, auctionId: auctionId);
  if (!verified || !context.mounted) return;
  await context.push(AppRoutes.liveAuctionPath(auctionId));
}

/// Dialog memasukkan Nomor Peserta Lelang (8 digit) untuk satu lelang.
/// Mengembalikan `true` bila NPL valid.
class NplDialog extends StatefulWidget {
  final String auctionId;

  const NplDialog._({required this.auctionId});

  static const int nplLength = 8;

  static Future<bool> show(BuildContext context, {required String auctionId}) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider(
        create: (_) => getIt<NplVerifyCubit>(),
        child: NplDialog._(auctionId: auctionId),
      ),
    );
    return result ?? false;
  }

  @override
  State<NplDialog> createState() => _NplDialogState();
}

class _NplDialogState extends State<NplDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // Isi otomatis NPL yang sudah pernah terverifikasi untuk lelang ini.
    final last = context.read<NplVerifyCubit>().lastVerified(widget.auctionId);
    _controller = TextEditingController(text: last ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final npl = _controller.text.trim();
    if (npl.length != NplDialog.nplLength) return;
    unawaited(context.read<NplVerifyCubit>().submit(auctionId: widget.auctionId, nplNumber: npl));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NplVerifyCubit, NplVerifyState>(
      listener: (context, state) {
        if (state.status == NplVerifyStatus.success) Navigator.of(context).pop(true);
      },
      builder: (context, state) {
        final loading = state.status == NplVerifyStatus.loading;
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacings.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText('Masukkan Nomor NPL', variant: AppTextVariant.titleMedium, fontWeight: FontWeight.w600),
                const SizedBox(height: 4),
                const AppText(
                  'Nomor Peserta Lelang (NPL) diperlukan untuk ikut menawar di lelang ini.',
                  variant: AppTextVariant.bodySmall,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: AppSpacings.md),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) => TextField(
                    controller: _controller,
                    autofocus: true,
                    enabled: !loading,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(NplDialog.nplLength),
                    ],
                    onChanged: (_) => context.read<NplVerifyCubit>().clearError(),
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: 'Nomor NPL',
                      hintText: '8 digit angka',
                      counterText: '${value.text.length}/${NplDialog.nplLength}',
                      errorText: state.status == NplVerifyStatus.failure ? state.errorMessage : null,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacings.md),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Batal',
                        variant: AppButtonVariant.outlined,
                        onPressed: loading ? null : () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: AppSpacings.sm),
                    Expanded(
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _controller,
                        builder: (context, value, _) => AppButton(
                          label: 'Masuk Lelang',
                          isLoading: loading,
                          onPressed: value.text.length == NplDialog.nplLength && !loading ? _submit : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
