import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'expiry_status.dart';

extension ExpiryStatusStyle on ExpiryStatus {
  Color get color => switch (this) {
    ExpiryStatus.expired => AppColors.danger,
    ExpiryStatus.pastBestBefore => AppColors.warning,
    ExpiryStatus.expiringSoon => AppColors.soon,
    ExpiryStatus.safe => AppColors.safe,
    ExpiryStatus.unknown => AppColors.unknown,
  };

  IconData get icon => switch (this) {
    ExpiryStatus.expired => Icons.dangerous_outlined,
    ExpiryStatus.pastBestBefore => Icons.warning_amber_rounded,
    ExpiryStatus.expiringSoon => Icons.schedule,
    ExpiryStatus.safe => Icons.check_circle_outline,
    ExpiryStatus.unknown => Icons.help_outline,
  };
}

/// A coloured status chip with an icon, so colour isn't the only signal.
class ExpiryChip extends StatelessWidget {
  const ExpiryChip(this.status, {super.key});

  final ExpiryStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.15),
        border: Border.all(color: status.color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 16, color: AppColors.text),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
