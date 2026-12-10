import 'dart:async';

import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/payment/domain/entities/payment.dart';
import 'package:emas/features/payment/presentation/bloc/payment_guide/payment_guide_cubit.dart';
import 'package:emas/features/payment/presentation/bloc/payment_instructions/payment_instructions_cubit.dart';
import 'package:emas/shared/widgets/skeleton/skeleton_atoms.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

String _formatCurrency(int value) => NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0).format(value);

/// "Cara Pembayaran": nomor virtual account yang harus dibayar + langkah
/// pembayaran per kanal.
///
/// - Dengan [paymentId]: data dari `GET /payments/{payment_id}`, batas waktu
///   bayar, status dipantau otomatis (tiap 5 detik) dan lewat tombol
///   "Cek Status Pembayaran". Begitu `paid` → halaman sesuai `reference`
///   tagihan ([_routeAfterPaid]). Back → halaman sebelumnya bila dibuka dengan
///   push (mis. tab Tagihan), selain itu Beranda (tagihan tetap bisa dibayar).
/// - Tanpa [paymentId]: tampilan statis dari parameter — dipakai alur lama.
///
/// Panduan bayar per kanal selalu dari `GET /payment-methods/{method_id}/instructions`
/// (mode tagihan: metode tagihan itu; mode statis: [methodId]).
class PaymentGuidePage extends StatelessWidget {
  final String? paymentId;

  final String methodId;
  final String bankName;
  final String accountNumber;
  final int totalPayment;

  const PaymentGuidePage({
    super.key,
    this.paymentId,
    this.methodId = 'allo_bank',
    this.bankName = 'Allo Bank',
    this.accountNumber = '83573687539',
    this.totalPayment = 23971000,
  });

  @override
  Widget build(BuildContext context) {
    final id = paymentId;
    if (id == null || id.isEmpty) {
      return AppScaffoldWrapper(
        backgroundColor: AppColors.neutral50,
        appBar: const AppPageBar(title: 'Cara Pembayaran'),
        body: _GuideList(
          bankName: bankName,
          accountNumber: accountNumber,
          totalPayment: totalPayment,
          methodId: methodId,
        ),
      );
    }

    return BlocProvider<PaymentGuideCubit>(
      create: (_) {
        final cubit = getIt<PaymentGuideCubit>();
        unawaited(cubit.load(id));
        return cubit;
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave(context);
        },
        child: BlocConsumer<PaymentGuideCubit, PaymentGuideState>(
          listenWhen: (prev, curr) =>
              prev.payment?.status != curr.payment?.status || prev.noticeId != curr.noticeId,
          listener: (context, state) {
            if (state.payment?.isPaid ?? false) {
              AppToast.show('Pembayaran berhasil', type: AppToastType.success);
              context.go(_routeAfterPaid(state.payment!.reference));
            } else if (state.noticeMessage != null) {
              AppToast.show(state.noticeMessage!, type: AppToastType.info);
            }
          },
          builder: (context, state) {
            final payment = state.payment;
            return AppScaffoldWrapper(
              backgroundColor: AppColors.neutral50,
              appBar: AppPageBar(title: 'Cara Pembayaran', onBack: () => _leave(context)),
              body: switch (state.status) {
                PaymentGuideStatus.loading => const _GuideSkeleton(),
                PaymentGuideStatus.failure => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppText(state.errorMessage ?? 'Gagal memuat tagihan', color: AppColors.textSecondary),
                        TextButton(
                          onPressed: () => unawaited(context.read<PaymentGuideCubit>().load(id)),
                          child: const AppText('Coba lagi', color: AppColors.info500),
                        ),
                      ],
                    ),
                  ),
                PaymentGuideStatus.loaded => Column(
                    children: [
                      Expanded(
                        child: _GuideList(
                          bankName: payment!.methodName,
                          accountNumber: payment.vaNumber,
                          totalPayment: payment.amount,
                          methodId: payment.methodId,
                          header: _DeadlineBanner(payment: payment),
                        ),
                      ),
                      _BottomBar(
                        expired: payment.isExpired,
                        isChecking: state.isChecking,
                        onCheck: () => unawaited(context.read<PaymentGuideCubit>().checkStatus()),
                        onSimulatePaid: AppConfig.useMock
                            ? () => unawaited(context.read<PaymentGuideCubit>().simulatePaid())
                            : null,
                        onHome: () => context.go(AppRoutes.dashboard),
                      ),
                    ],
                  ),
              },
            );
          },
        ),
      ),
    );
  }
}

/// Back dari mode tagihan: pop bila ada halaman sebelumnya (dibuka dari tab
/// Tagihan), selain itu Beranda (dibuka dengan `go` dari alur beli).
void _leave(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.dashboard);
  }
}

/// Halaman setelah lunas, menurut pemilik tagihan. Jenis tagihan baru
/// (mis. pelunasan lelang) cukup ditambah satu `case` di sini.
String _routeAfterPaid(PaymentReference reference) => switch (reference.type) {
      PaymentReferenceType.nplOrder =>
        Uri(path: AppRoutes.buyNplSuccess, queryParameters: {'order_id': reference.id}).toString(),
      // TODO: halaman pelunasan berhasil setelah alur pelunasan lelang dibuat.
      PaymentReferenceType.auctionSettlement || PaymentReferenceType.unknown => AppRoutes.dashboard,
    };

class _GuideList extends StatelessWidget {
  final String bankName;
  final String accountNumber;
  final int totalPayment;
  final String methodId;
  final Widget? header;

  const _GuideList({
    required this.bankName,
    required this.accountNumber,
    required this.totalPayment,
    required this.methodId,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacings.md),
      children: [
        if (header != null) ...[header!, const SizedBox(height: AppSpacings.md)],
        _BankAccountCard(
          bankName: bankName,
          accountNumber: accountNumber,
          totalPayment: totalPayment,
        ),
        const SizedBox(height: AppSpacings.md),
        _InstructionsSection(methodId: methodId),
      ],
    );
  }
}

/// Panduan bayar per kanal (accordion), dimuat per metode pembayaran.
class _InstructionsSection extends StatelessWidget {
  final String methodId;

  const _InstructionsSection({required this.methodId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PaymentInstructionsCubit>(
      create: (_) => getIt<PaymentInstructionsCubit>()..load(methodId),
      child: BlocBuilder<PaymentInstructionsCubit, PaymentInstructionsState>(
        builder: (context, state) => switch (state.status) {
          PaymentInstructionsStatus.loading => const Column(
              children: [
                SkeletonBox(width: double.infinity, height: 56, borderRadius: AppRadius.lg),
                SizedBox(height: AppSpacings.sm),
                SkeletonBox(width: double.infinity, height: 56, borderRadius: AppRadius.lg),
                SizedBox(height: AppSpacings.sm),
                SkeletonBox(width: double.infinity, height: 56, borderRadius: AppRadius.lg),
              ],
            ),
          PaymentInstructionsStatus.failure => Center(
              child: Column(
                children: [
                  AppText(state.errorMessage ?? 'Gagal memuat panduan pembayaran', color: AppColors.textSecondary),
                  TextButton(
                    onPressed: () => unawaited(context.read<PaymentInstructionsCubit>().load(methodId)),
                    child: const AppText('Coba lagi', color: AppColors.info500),
                  ),
                ],
              ),
            ),
          PaymentInstructionsStatus.loaded => Column(
              children: [
                for (var i = 0; i < state.items.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacings.sm),
                    child: _AccordionSection(
                      title: state.items[i].title,
                      steps: state.items[i].steps,
                      initiallyExpanded: i == 0,
                    ),
                  ),
              ],
            ),
        },
      ),
    );
  }
}

// ─── Deadline banner & bottom bar (mode tagihan) ─────────────────────────────

class _DeadlineBanner extends StatelessWidget {
  final Payment payment;

  const _DeadlineBanner({required this.payment});

  static final _format = DateFormat('d MMMM yyyy, HH.mm', 'id_ID');

  @override
  Widget build(BuildContext context) {
    final expired = payment.isExpired;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacings.md),
      decoration: BoxDecoration(
        color: expired ? AppColors.error50 : AppColors.warning50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Icon(
            expired ? Icons.error_outline_rounded : Icons.schedule_rounded,
            size: 20,
            color: expired ? AppColors.error500 : AppColors.warning500,
          ),
          const SizedBox(width: AppSpacings.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  expired ? 'Tagihan kedaluwarsa' : 'Selesaikan pembayaran sebelum',
                  variant: AppTextVariant.labelSmall,
                  color: AppColors.textSecondary,
                ),
                AppText('${_format.format(payment.expiredAt)} WIB', fontWeight: FontWeight.w700),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final bool expired;
  final bool isChecking;
  final VoidCallback onCheck;
  final VoidCallback onHome;

  /// Hanya saat mock: anggap tagihan sudah ditransfer.
  final VoidCallback? onSimulatePaid;

  const _BottomBar({
    required this.expired,
    required this.isChecking,
    required this.onCheck,
    required this.onHome,
    this.onSimulatePaid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.sm, AppSpacings.md, AppSpacings.md),
          child: expired
              ? AppButton(label: 'Kembali ke Beranda', borderRadius: AppRadius.full, onPressed: onHome)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onSimulatePaid != null)
                      TextButton.icon(
                        onPressed: isChecking ? null : onSimulatePaid,
                        icon: const Icon(Icons.science_outlined, size: 18, color: AppColors.info500),
                        label: const AppText('Simulasi Bayar (mock)', color: AppColors.info500),
                      ),
                    AppButton(
                      label: 'Cek Status Pembayaran',
                      borderRadius: AppRadius.full,
                      isLoading: isChecking,
                      onPressed: onCheck,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _GuideSkeleton extends StatelessWidget {
  const _GuideSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacings.md),
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        SkeletonBox(width: double.infinity, height: 64, borderRadius: AppRadius.lg),
        SizedBox(height: AppSpacings.md),
        SkeletonBox(width: double.infinity, height: 150, borderRadius: AppRadius.lg),
        SizedBox(height: AppSpacings.md),
        SkeletonBox(width: double.infinity, height: 56, borderRadius: AppRadius.lg),
        SizedBox(height: AppSpacings.sm),
        SkeletonBox(width: double.infinity, height: 56, borderRadius: AppRadius.lg),
        SizedBox(height: AppSpacings.sm),
        SkeletonBox(width: double.infinity, height: 56, borderRadius: AppRadius.lg),
      ],
    );
  }
}

// ─── Bank account card ──────────────────────────────────────────────────────────

class _BankAccountCard extends StatelessWidget {
  final String bankName;
  final String accountNumber;
  final int totalPayment;

  const _BankAccountCard({
    required this.bankName,
    required this.accountNumber,
    required this.totalPayment,
  });

  Future<void> _copy(BuildContext context, String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    AppToast.show('$label disalin', type: AppToastType.success);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      padding: const EdgeInsets.all(AppSpacings.md),
      borderColor: AppColors.neutral300,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.warning500,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: const Icon(Icons.account_balance_rounded, size: 14, color: AppColors.white),
              ),
              const SizedBox(width: AppSpacings.sm),
              AppText(bankName, fontWeight: FontWeight.w700),
            ],
          ),
          const SizedBox(height: AppSpacings.md),
          _copyRow(context, label: 'Nomor Rekening', value: accountNumber),
          const SizedBox(height: AppSpacings.md),
          _copyRow(context, label: 'Total Pembayaran', value: _formatCurrency(totalPayment)),
        ],
      ),
    );
  }

  Widget _copyRow(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                label,
                variant: AppTextVariant.labelSmall,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: 2),
              AppText(value, fontWeight: FontWeight.w700),
            ],
          ),
        ),
        SizedBox(
          width: 76,
          child: AppButton(
            label: 'Salin',
            variant: AppButtonVariant.outlined,
            size: AppButtonSize.small,
            isExpanded: false,
            borderRadius: AppRadius.full,
            borderColor: AppColors.blue100,
            borderWidth: 2,
            foregroundColor: AppColors.textPrimary,
            onPressed: () async => _copy(context, value, label),
          ),
        ),
      ],
    );
  }
}

// ─── Accordion section ────────────────────────────────────────────────────────

class _AccordionSection extends StatefulWidget {
  final String title;
  final List<String> steps;
  final bool initiallyExpanded;

  const _AccordionSection({
    required this.title,
    required this.steps,
    this.initiallyExpanded = false,
  });

  @override
  State<_AccordionSection> createState() => _AccordionSectionState();
}

class _AccordionSectionState extends State<_AccordionSection> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      padding: EdgeInsets.zero,
      borderColor: AppColors.neutral300,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacings.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(widget.title, fontWeight: FontWeight.w700),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacings.md, 0, AppSpacings.md, AppSpacings.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < widget.steps.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == widget.steps.length - 1 ? 0 : AppSpacings.sm,
                      ),
                      child: _StepText(
                        number: i + 1,
                        raw: widget.steps[i],
                        onLinkTap: () {
                          // TODO: buka aplikasi/tautan Allo Bank
                        },
                      ),
                    ),
                ],
              ),
            ),
            crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 180),
            sizeCurve: Curves.easeInOut,
          ),
        ],
      ),
    );
  }
}

// ─── Step text (bold `**..**` & link `[[..]]` mini-markup) ────────────────────

class _StepText extends StatefulWidget {
  final int number;
  final String raw;
  final VoidCallback? onLinkTap;

  const _StepText({required this.number, required this.raw, this.onLinkTap});

  @override
  State<_StepText> createState() => _StepTextState();
}

class _StepTextState extends State<_StepText> {
  TapGestureRecognizer? _linkRecognizer;

  @override
  void dispose() {
    _linkRecognizer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _linkRecognizer?.dispose();
    _linkRecognizer = TapGestureRecognizer()..onTap = widget.onLinkTap;

    const baseStyle = TextStyle(
      fontFamily: 'Inter',
      fontSize: 13,
      height: 1.4,
      color: AppColors.textPrimary,
    );

    final spans = <InlineSpan>[];
    final pattern = RegExp(r'\*\*(.+?)\*\*|\[\[(.+?)\]\]');
    var start = 0;

    for (final match in pattern.allMatches(widget.raw)) {
      if (match.start > start) {
        spans.add(TextSpan(text: widget.raw.substring(start, match.start)));
      }
      final bold = match.group(1);
      final link = match.group(2);
      if (bold != null) {
        spans.add(TextSpan(text: bold, style: const TextStyle(fontWeight: FontWeight.w700)));
      } else if (link != null) {
        spans.add(
          TextSpan(
            text: link,
            style: const TextStyle(color: AppColors.info500, fontWeight: FontWeight.w600),
            recognizer: _linkRecognizer,
          ),
        );
      }
      start = match.end;
    }
    if (start < widget.raw.length) {
      spans.add(TextSpan(text: widget.raw.substring(start)));
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          child: AppText(
            '${widget.number}.',
            variant: AppTextVariant.bodySmall,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: RichText(text: TextSpan(style: baseStyle, children: spans)),
        ),
      ],
    );
  }
}
