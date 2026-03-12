import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unipp/core/theme/app_animations.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/events/controllers/event_controller.dart';
import 'package:unipp/features/events/models/event_model.dart';
import 'package:unipp/routes/app_routes.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/shared/widgets/app_chip.dart';
import 'package:unipp/shared/widgets/app_empty_state.dart';
import 'package:unipp/shared/widgets/skeleton_loader.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EventController>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        title: Text('Etkinlikler', style: AppTextStyles.screenTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Obx(() => Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    AppChip(
                      label: 'Tumunu Goster',
                      isSelected:
                          controller.currentUniversityId.value == null,
                      onTap: () => controller.filterByUniversity(null),
                    ),
                  ],
                ),
              )),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(Routes.createEvent),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: AppColors.white),
        label: Text(
          'Etkinlik Oluştur',
          style: AppTextStyles.buttonLabel.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.events.isEmpty) {
          return ListView.builder(
            itemCount: 3,
            itemBuilder: (_, __) => const EventCardSkeleton(),
          );
        }
        if (controller.errorMessage.value != null &&
            controller.events.isEmpty) {
          return AppEmptyState(
            icon: Icons.error_outline,
            title: controller.errorMessage.value!,
            onRefresh: () => controller.fetchEvents(refresh: true),
            refreshLabel: 'Tekrar Dene',
          );
        }
        if (controller.events.isEmpty) {
          return AppEmptyState(
            icon: Icons.event_outlined,
            title: 'Henuz etkinlik yok',
            subtitle: 'Yeni etkinlikler burada gorunecek',
            onRefresh: () => controller.fetchEvents(refresh: true),
          );
        }
        return RefreshIndicator(
          onRefresh: () => controller.fetchEvents(refresh: true),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.events.length +
                (controller.hasMore.value ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == controller.events.length) {
                controller.fetchEvents();
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: EventCardSkeleton(),
                );
              }
              return _EventCard(event: controller.events[index]);
            },
          ),
        );
      }),
    );
  }
}

class _EventCard extends StatelessWidget {
  final Event event;

  const _EventCard({required this.event});

  String _formatDate(DateTime date) {
    final months = [
      'Oca', 'Sub', 'Mar', 'Nis', 'May', 'Haz',
      'Tem', 'Agu', 'Eyl', 'Eki', 'Kas', 'Ara'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EventController>();

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () => Get.toNamed(Routes.eventDetail, arguments: event.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image or gradient header
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
              child: _GradientHeader(),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          event.title,
                          style: AppTextStyles.cardTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 14, color: AppColors.subtitleText),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(event.eventDate),
                        style: AppTextStyles.cardSubtitle,
                      ),
                    ],
                  ),
                  if (event.location != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 14, color: AppColors.subtitleText),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.location!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardSubtitle,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.people_outline,
                          size: 16, color: AppColors.hintText),
                      const SizedBox(width: 4),
                      if (event.maxAttendees != null)
                        Text(
                          'Maks ${event.maxAttendees} kisi',
                          style: AppTextStyles.meta,
                        ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => controller.toggleAttendance(event),
                        child: AnimatedContainer(
                          duration: AppAnimations.normal,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: event.isAttending
                                ? AppColors.success.withValues(alpha: 0.12)
                                : AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadius.chip),
                            border: event.isAttending
                                ? Border.all(color: AppColors.success)
                                : null,
                          ),
                          child: Text(
                            event.isAttending ? 'Katiliyorum' : 'Katil',
                            style: AppTextStyles.buttonLabel.copyWith(
                              color: event.isAttending
                                  ? AppColors.verified
                                  : AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    return Container(
      height: r.bannerHeight,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppGradients.universityCard(AppGradients.universityCards[0]),
      ),
      child: Center(
        child: Icon(Icons.event, size: r.scale(48), color: AppColors.white.withValues(alpha: 0.54)),
      ),
    );
  }
}
