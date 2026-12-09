import 'package:material_ui/material_ui.dart';

import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/auction/domain/entities/auction_participation.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/typography/app_text.dart';

/// Badge keikutsertaan user di kartu lelang: hijau "Tawaran tertinggi" atau
/// merah "Tawaran disalip". Tidak tampil bila user belum menawar.
class ParticipationBadge extends StatelessWidget {
  final AuctionParticipation participation;

  /// Tampilkan nominal tawaran tertinggi user (untuk ruang yang lebih lebar).
  final bool showAmount;

  const ParticipationBadge({super.key, required this.participation, this.showAmount = false});

  @override
  Widget build(BuildContext context) {
    if (!participation.hasBid) return const SizedBox.shrink();
    final top = participation.isTopBidder;
    final color = top ? AppColors.success500 : AppColors.error500;
    final amount = participation.myHighestBid;
    final label = top ? 'Tawaran Anda tertinggi' : 'Tawaran Anda disalip';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(top ? Icons.emoji_events_outlined : Icons.trending_down_rounded, size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: AppText(
              showAmount && amount != null ? '$label · ${CurrencyFormatter.rupiah(amount)}' : label,
              variant: AppTextVariant.labelSmall,
              fontWeight: FontWeight.w600,
              color: color,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Label tombol masuk room: "Lanjutkan Lelang" bila user sudah menawar.
String joinAuctionLabel(AuctionParticipation participation) =>
    participation.hasBid ? 'Lanjutkan Lelang' : 'Ikut Lelang';
