import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../orders/data/models/order_model.dart';

class _TrackingStepData {
  final int step;
  final String title;
  final String subtitle;
  final String timeLabel;
  final IconData activeIcon;
  final String? transitNote;

  const _TrackingStepData({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    required this.activeIcon,
    this.transitNote,
  });
}

class TrackTimelineCard extends StatelessWidget {
  final OrderModel order;

  const TrackTimelineCard({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (order.status == OrderStatus.cancelled) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSizes.p20),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(AppSizes.radius16),
          border: Border.all(color: AppColors.rose500.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cancel_outlined,
              color: AppColors.error,
              size: AppSizes.iconMedium,
            ),
            const SizedBox(width: AppSizes.p12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.orderFilterCancelled,
                    style: const TextStyle(
                      fontSize: AppSizes.fontBody,
                      fontWeight: FontWeight.w800,
                      color: AppColors.error,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p4),
                  Text(
                    AppStrings.orderCancelledSuccess,
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final currentStep = order.status.trackingStep;
    final steps = [
      _TrackingStepData(
        step: 1,
        title: AppStrings.stepOrderConfirmedTitle,
        subtitle: '${AppStrings.stepPaymentModePrefix} ${order.paymentBadgeText}',
        timeLabel: order.formattedDate,
        activeIcon: Icons.check_rounded,
      ),
      _TrackingStepData(
        step: 2,
        title: AppStrings.stepPackedTitle,
        subtitle: AppStrings.stepPackedSubtitle,
        timeLabel: AppStrings.stepCompletedLabel,
        activeIcon: Icons.inventory_2_outlined,
      ),
      _TrackingStepData(
        step: 3,
        title: AppStrings.stepDispatchedTitle,
        subtitle: AppStrings.stepDispatchedSubtitle,
        timeLabel: AppStrings.stepHubScanLabel,
        activeIcon: Icons.hub_outlined,
      ),
      _TrackingStepData(
        step: 4,
        title: AppStrings.stepOutForDeliveryTitle,
        subtitle: AppStrings.stepOutForDeliverySubtitle,
        timeLabel: currentStep == 4
            ? AppStrings.stepInTransitLabel
            : AppStrings.stepCourierLabel,
        activeIcon: Icons.near_me_rounded,
        transitNote: currentStep == 4
            ? '${AppStrings.stepTransitNotePrefix} ${order.deliveryAddress.split(',').first} ${AppStrings.stepTransitNoteSuffix}'
            : null,
      ),
      _TrackingStepData(
        step: 5,
        title: AppStrings.stepDeliveredTitle,
        subtitle: AppStrings.stepDeliveredSubtitle,
        timeLabel: currentStep == 5
            ? AppStrings.stepDoneLabel
            : AppStrings.stepExpectedTomorrowLabel,
        activeIcon: Icons.home_outlined,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.p20),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: AppSizes.p8,
            offset: const Offset(0, AppSizes.p2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.liveTrackingTitle,
                style: TextStyle(
                  fontSize: AppSizes.fontSmall,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                'Step $currentStep of 5',
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p16),
          ...List.generate(steps.length, (index) {
            final item = steps[index];
            final isLast = index == steps.length - 1;
            final isCompleted = item.step < currentStep ||
                (currentStep == 5 && item.step == 5);
            final isActive = item.step == currentStep && currentStep < 5;

            return _TimelineStepRow(
              data: item,
              isCompleted: isCompleted,
              isActive: isActive,
              isLast: isLast,
            );
          }),
        ],
      ),
    );
  }
}

class _TimelineStepRow extends StatelessWidget {
  final _TrackingStepData data;
  final bool isCompleted;
  final bool isActive;
  final bool isLast;

  const _TimelineStepRow({
    required this.data,
    required this.isCompleted,
    required this.isActive,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final nodeColor = isCompleted
        ? AppColors.primary
        : isActive
        ? colors.primarySoftBorder
        : colors.surfaceMuted;
    final iconColor = isCompleted
        ? AppColors.white
        : isActive
        ? colors.primary
        : colors.textSecondary;
    final lineColor = isCompleted ? AppColors.primary : colors.surfaceMuted;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: AppSizes.timelineNodeSize,
            child: Column(
              children: [
                Container(
                  width: AppSizes.timelineNodeSize,
                  height: AppSizes.timelineNodeSize,
                  decoration: BoxDecoration(
                    color: nodeColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_rounded : data.activeIcon,
                    size: AppSizes.iconXS,
                    color: iconColor,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: AppSizes.p2,
                      color: lineColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.p12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                top: AppSizes.p2,
                bottom: isLast ? 0 : AppSizes.p20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          data.title,
                          style: TextStyle(
                            fontSize: AppSizes.fontSmall,
                            fontWeight: isCompleted || isActive
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: isActive
                                ? colors.primary
                                : isCompleted
                                ? colors.textPrimary
                                : colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.p8),
                      Text(
                        data.timeLabel,
                        style: TextStyle(
                          fontSize: AppSizes.fontXXS,
                          fontWeight: isActive
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isActive
                              ? colors.primary
                              : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.p4),
                  Text(
                    data.subtitle,
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      color: isActive
                          ? colors.textPrimary
                          : colors.textSecondary,
                    ),
                  ),
                  if (data.transitNote != null) ...[
                    const SizedBox(height: AppSizes.p10),
                    Container(
                      padding: const EdgeInsets.all(AppSizes.p10),
                      decoration: BoxDecoration(
                        color: colors.primarySoftBg,
                        borderRadius: BorderRadius.circular(AppSizes.radius12),
                        border: Border.all(color: colors.primarySoftBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.explore_outlined,
                            size: AppSizes.iconXS,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSizes.p8),
                          Expanded(
                            child: Text(
                              data.transitNote!,
                              style: TextStyle(
                                fontSize: AppSizes.fontCaption,
                                fontWeight: FontWeight.w600,
                                color: colors.primaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
