import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/order_model.dart';

/// Interactive animated delivery journey widget showing where the package is:
/// Seller Store -> Packaged -> Delivery Vehicle (in transit) -> Customer Home.
class OrderDeliveryJourneyAnimator extends StatefulWidget {
  final OrderStatus status;

  const OrderDeliveryJourneyAnimator({
    super.key,
    required this.status,
  });

  @override
  State<OrderDeliveryJourneyAnimator> createState() =>
      _OrderDeliveryJourneyAnimatorState();
}

class _OrderDeliveryJourneyAnimatorState
    extends State<OrderDeliveryJourneyAnimator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _progressAnimation;

  double _targetProgressForStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 0.14;
      case OrderStatus.processing:
        return 0.42;
      case OrderStatus.shipped:
        return 0.74;
      case OrderStatus.delivered:
        return 1.0;
      case OrderStatus.cancelled:
        return 0.0;
    }
  }

  int _activeStageIndex(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 0;
      case OrderStatus.processing:
        return 1;
      case OrderStatus.shipped:
        return 2;
      case OrderStatus.delivered:
        return 3;
      case OrderStatus.cancelled:
        return -1;
    }
  }

  String _stageStatusHeadline(OrderStatus status) {
    final isBn = AppStrings.isBangla;
    switch (status) {
      case OrderStatus.pending:
        return isBn
            ? 'অর্ডার পেন্ডিং আছে, কনফার্মেশনের অপেক্ষায়'
            : 'Order is pending confirmation';
      case OrderStatus.processing:
        return isBn
            ? 'প্রোডাক্ট প্যাকিং সম্পন্ন হয়েছে, কুরিয়ারের অপেক্ষায়'
            : 'Package packed & ready for courier pickup';
      case OrderStatus.shipped:
        return isBn
            ? 'ডেলিভারি গাড়িতে করে আপনার ঠিকানায় আসছে!'
            : 'On the delivery vehicle heading to your address!';
      case OrderStatus.delivered:
        return isBn
            ? 'প্রোডাক্ট সফলভাবে আপনার ঠিকানায় পৌঁছে গেছে'
            : 'Package delivered to your doorstep!';
      case OrderStatus.cancelled:
        return AppStrings.orderCancelledSuccess;
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _progressAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant OrderDeliveryJourneyAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (widget.status == OrderStatus.cancelled) {
      return Container(
        margin: const EdgeInsets.only(bottom: AppSizes.p12),
        padding: const EdgeInsets.all(AppSizes.p12),
        decoration: BoxDecoration(
          color: colors.roseSoftBg,
          borderRadius: BorderRadius.circular(AppSizes.radius12),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cancel_rounded,
              color: AppColors.error,
              size: AppSizes.iconSmall,
            ),
            const SizedBox(width: AppSizes.p8),
            Expanded(
              child: Text(
                _stageStatusHeadline(widget.status),
                style: const TextStyle(
                  fontSize: AppSizes.fontCaption,
                  fontWeight: FontWeight.w700,
                  color: AppColors.error,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final targetProgress = _targetProgressForStatus(widget.status);
    final activeStage = _activeStageIndex(widget.status);
    final isBn = AppStrings.isBangla;

    final stages = [
      _StageMeta(
        icon: Icons.hourglass_top_rounded,
        label: isBn ? 'পেন্ডিং' : 'Pending',
      ),
      _StageMeta(
        icon: Icons.inventory_2_rounded,
        label: isBn ? 'প্যাকেজড' : 'Packaged',
      ),
      _StageMeta(
        icon: Icons.local_shipping_rounded,
        label: isBn ? 'শিপড' : 'Shipped',
      ),
      _StageMeta(
        icon: Icons.check_circle_rounded,
        label: isBn ? 'ডেলিভারড' : 'Delivered',
      ),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.p12),
      padding: const EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: colors.primarySoftBg.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: Border.all(color: colors.primarySoftBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Live Status Banner Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSizes.p6),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  activeStage == 2
                      ? Icons.local_shipping_rounded
                      : activeStage == 1
                      ? Icons.inventory_2_rounded
                      : activeStage == 3
                      ? Icons.check_circle_rounded
                      : Icons.storefront_rounded,
                  size: AppSizes.iconXXS,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              Expanded(
                child: Text(
                  _stageStatusHeadline(widget.status),
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p16),

          // Animated Road & Moving Delivery Truck / Package
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, _) {
              final currentProgress =
                  (_progressAnimation.value * targetProgress).clamp(0.0, 1.0);

              return LayoutBuilder(
                builder: (context, constraints) {
                  final trackWidth = constraints.maxWidth;
                  final vehicleLeft = ((trackWidth - 36) * currentProgress)
                      .clamp(0.0, trackWidth - 36);

                  return SizedBox(
                    height: 44,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.centerLeft,
                      children: [
                        // Background Road Track
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 10,
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: colors.border,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusFull,
                              ),
                            ),
                          ),
                        ),

                        // Active Emerald Progress Road
                        Positioned(
                          left: 8,
                          bottom: 10,
                          child: Container(
                            width: (trackWidth - 16) * currentProgress,
                            height: 6,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.primaryAccent,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusFull,
                              ),
                            ),
                          ),
                        ),

                        // Moving Vehicle / Package Badge along the Road
                        Positioned(
                          left: vehicleLeft,
                          top: 0,
                          child: Container(
                            width: 36,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.amber400,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius8,
                              ),
                              border: Border.all(
                                color: AppColors.white,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.25,
                                  ),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              activeStage <= 1
                                  ? Icons.inventory_2_rounded
                                  : Icons.local_shipping_rounded,
                              size: AppSizes.iconXS,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: AppSizes.p6),

          // 4 Checkpoint Nodes: Seller -> Packaged -> On Truck -> Home
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(stages.length, (index) {
              final stage = stages[index];
              final isReached = index <= activeStage;
              final isCurrent = index == activeStage;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isReached ? AppColors.primary : colors.card,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isCurrent
                            ? AppColors.amber400
                            : isReached
                            ? AppColors.primary
                            : colors.border,
                        width: isCurrent ? 2.0 : 1.2,
                      ),
                    ),
                    child: Icon(
                      stage.icon,
                      size: AppSizes.iconXXS,
                      color: isReached ? AppColors.white : colors.textHint,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p4),
                  Text(
                    stage.label,
                    style: TextStyle(
                      fontSize: AppSizes.fontMicro,
                      fontWeight: isReached ? FontWeight.w800 : FontWeight.w600,
                      color: isReached
                          ? colors.primaryText
                          : colors.textSecondary,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _StageMeta {
  final IconData icon;
  final String label;

  const _StageMeta({
    required this.icon,
    required this.label,
  });
}
