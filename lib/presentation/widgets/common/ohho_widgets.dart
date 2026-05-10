import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';

enum SnackBarType { success, error, warning, info }

class OhhoAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color backgroundColor;
  final double elevation;

  const OhhoAppBar({
    Key? key,
    required this.title,
    this.showBackButton = false,
    this.onBackPressed,
    this.actions,
    this.centerTitle = true,
    this.backgroundColor = AppColors.darkCharcoal,
    this.elevation = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: AppTextStyles.heading2),
      backgroundColor: backgroundColor,
      elevation: elevation,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: AppColors.neonOrange,
              ),
              onPressed: onBackPressed ?? () => Navigator.pop(context),
            )
          : null,
      actions: actions,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class OhhoLoadingIndicator extends StatelessWidget {
  final Color color;
  final double size;
  final String? message;

  const OhhoLoadingIndicator({
    Key? key,
    this.color = AppColors.neonOrange,
    this.size = 50,
    this.message,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.mediumGrey,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class OhhoEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onActionPressed;
  final String? actionLabel;
  final Color iconColor;

  const OhhoEmptyState({
    Key? key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onActionPressed,
    this.actionLabel,
    this.iconColor = AppColors.neonOrange,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconColor.withValues(alpha: 0.1),
            ),
            child: Icon(icon, color: iconColor, size: 40),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: AppTextStyles.heading2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (onActionPressed != null && actionLabel != null) ...[
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onActionPressed,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class OhhoBottomSheet extends StatelessWidget {
  final Widget child;
  final String? title;
  final VoidCallback? onClosePressed;
  final Color backgroundColor;

  const OhhoBottomSheet({
    Key? key,
    required this.child,
    this.title,
    this.onClosePressed,
    this.backgroundColor = AppColors.darkCharcoal,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppSpacing.radiusXL),
          topRight: Radius.circular(AppSpacing.radiusXL),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: AppSpacing.md),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.mediumGrey,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          if (title != null) ...[
            const SizedBox(height: 16),
            Text(title!, style: AppTextStyles.heading2),
          ],
          // Content
          Padding(padding: const EdgeInsets.all(AppSpacing.md), child: child),
        ],
      ),
    );
  }
}

class OhhoSnackBar extends StatelessWidget {
  final String message;
  final String actionLabel;
  final VoidCallback? onActionPressed;
  final SnackBarType type;

  const OhhoSnackBar({
    Key? key,
    required this.message,
    this.actionLabel = 'Dismiss',
    this.onActionPressed,
    this.type = SnackBarType.info,
  }) : super(key: key);

  Color get _backgroundColor {
    switch (type) {
      case SnackBarType.success:
        return AppColors.successGreen;
      case SnackBarType.error:
        return AppColors.errorRed;
      case SnackBarType.warning:
        return AppColors.warningOrange;
      case SnackBarType.info:
        return AppColors.infoBlue;
    }
  }

  IconData get _icon {
    switch (type) {
      case SnackBarType.success:
        return Icons.check_circle;
      case SnackBarType.error:
        return Icons.error;
      case SnackBarType.warning:
        return Icons.warning;
      case SnackBarType.info:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: _backgroundColor.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(_icon, color: AppColors.white, size: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.white),
            ),
          ),
          if (onActionPressed != null)
            GestureDetector(
              onTap: onActionPressed,
              child: Text(
                actionLabel,
                style: AppTextStyles.buttonMedium.copyWith(
                  color: AppColors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PriceRow extends StatelessWidget {
  final String label;
  final String price;
  final Color priceColor;
  final bool isBold;

  const PriceRow({
    Key? key,
    required this.label,
    required this.price,
    this.priceColor = AppColors.white,
    this.isBold = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isBold ? AppTextStyles.bodyLarge : AppTextStyles.bodyMedium,
        ),
        Text(
          price,
          style: (isBold ? AppTextStyles.bodyLarge : AppTextStyles.bodyMedium)
              .copyWith(color: priceColor),
        ),
      ],
    );
  }
}

class OrderStatusTimeline extends StatelessWidget {
  final List<String> statuses;
  final int currentStatusIndex;
  final List<String> timestamps;

  const OrderStatusTimeline({
    Key? key,
    required this.statuses,
    required this.currentStatusIndex,
    required this.timestamps,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(statuses.length, (index) {
        final isCompleted = index <= currentStatusIndex;
        final isCurrent = index == currentStatusIndex;

        return Column(
          children: [
            Row(
              children: [
                // Status indicator
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? AppColors.neonOrange
                        : AppColors.darkGrey,
                    boxShadow: isCurrent
                        ? [
                            BoxShadow(
                              color: AppColors.neonOrange.withValues(
                                alpha: 0.4,
                              ),
                              blurRadius: 12,
                            ),
                          ]
                        : [],
                  ),
                  child: Icon(
                    isCompleted ? Icons.check : Icons.access_time,
                    color: AppColors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                // Status text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        statuses[index],
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: isCompleted
                              ? AppColors.white
                              : AppColors.mediumGrey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(timestamps[index], style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
            // Connector line
            if (index < statuses.length - 1) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Container(
                  height: 20,
                  width: 2,
                  color: isCompleted
                      ? AppColors.neonOrange
                      : AppColors.darkGrey,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      }),
    );
  }
}

class RatingBar extends StatefulWidget {
  final int initialRating;
  final Function(int) onRatingChanged;
  final Color activeColor;
  final Color inactiveColor;
  final double size;

  const RatingBar({
    Key? key,
    required this.initialRating,
    required this.onRatingChanged,
    this.activeColor = AppColors.electricYellow,
    this.inactiveColor = AppColors.darkGrey,
    this.size = 32,
  }) : super(key: key);

  @override
  State<RatingBar> createState() => _RatingBarState();
}

class _RatingBarState extends State<RatingBar> {
  late int currentRating;

  @override
  void initState() {
    super.initState();
    currentRating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final isActive = index < currentRating;

        return GestureDetector(
          onTap: () {
            setState(() {
              currentRating = index + 1;
            });
            widget.onRatingChanged(currentRating);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.star,
              size: widget.size,
              color: isActive ? widget.activeColor : widget.inactiveColor,
            ),
          ),
        );
      }),
    );
  }
}
