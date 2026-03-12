import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_gradients.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/events/controllers/event_controller.dart';
import 'package:unipp/features/events/models/event_model.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final EventController _ctrl = Get.find<EventController>();

  LatLng? _eventLatLng;
  bool _isGeocoding = false;

  @override
  void initState() {
    super.initState();
    final id = Get.arguments as String?;
    if (id != null) {
      _ctrl.loadEventDetail(id).then((_) => _geocodeLocation());
    }
  }

  Future<void> _geocodeLocation() async {
    final event = _ctrl.selectedEvent.value;
    if (event?.location == null || event!.location!.isEmpty) return;
    setState(() => _isGeocoding = true);
    try {
      final locations = await locationFromAddress(event.location!);
      if (locations.isNotEmpty && mounted) {
        setState(() {
          _eventLatLng = LatLng(
            locations.first.latitude,
            locations.first.longitude,
          );
        });
      }
    } catch (_) {
      // Geocoding başarısız olursa haritayı gösterme
    } finally {
      if (mounted) setState(() => _isGeocoding = false);
    }
  }

  Future<void> _openInMaps(String location) async {
    final query = Uri.encodeComponent(location);
    final uri =
        Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Ocak', 'Subat', 'Mart', 'Nisan', 'Mayis', 'Haziran',
      'Temmuz', 'Agustos', 'Eylul', 'Ekim', 'Kasim', 'Aralik'
    ];
    final weekdays = [
      'Pazartesi', 'Sali', 'Carsamba', 'Persembe', 'Cuma', 'Cumartesi', 'Pazar'
    ];
    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Obx(() {
        if (_ctrl.isLoading.value && _ctrl.selectedEvent.value == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final event = _ctrl.selectedEvent.value;
        if (event == null) {
          return const Center(child: Text('Etkinlik bulunamadi'));
        }
        return CustomScrollView(
          slivers: [
            // Hero image sliver app bar — expandedHeight: 260
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.white,
              title: Text(
                event.title,
                style: AppTextStyles.h5.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.white,
                  letterSpacing: -0.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: event.imageUrl != null
                    ? Image.network(event.imageUrl!, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildGradientHeader())
                    : _buildGradientHeader(),
              ),
              leading: Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: AppColors.black.withValues(alpha: 0.38),
                  child: IconButton(
                    icon: const Icon(CupertinoIcons.back,
                        color: AppColors.white, size: 20),
                    onPressed: () => Get.back(),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Scope badge
                    if (event.scope == EventScope.between)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accentLight,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Text(
                          'Universite Arasi',
                          style: AppTextStyles.smallLabel.copyWith(
                            fontSize: 12,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    // Title
                    Text(
                      event.title,
                      style: AppTextStyles.h2.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Organizer
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.universityBlueBg,
                          child: Text(
                            event.organizerName.isNotEmpty
                                ? event.organizerName[0].toUpperCase()
                                : '?',
                            style: AppTextStyles.username.copyWith(
                              color: AppColors.universityBlue,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Organizator',
                              style: AppTextStyles.smallLabel.copyWith(
                                fontWeight: FontWeight.w400,
                                color: AppColors.subtitleText,
                              ),
                            ),
                            Text(
                              event.organizerName,
                              style: AppTextStyles.bodySm.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Info rows
                    _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      title: 'Tarih',
                      value: _formatDate(event.startDate),
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(
                      icon: Icons.access_time_outlined,
                      title: 'Saat',
                      value:
                          '${_formatTime(event.startDate)} - ${_formatTime(event.endDate)}',
                    ),
                    if (event.location != null) ...[
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => _openInMaps(event.location!),
                        child: _InfoRow(
                          icon: Icons.location_on_outlined,
                          title: 'Konum',
                          value: '${event.location!}  →',
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Mini Google Map
                      if (_eventLatLng != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: SizedBox(
                            height: 180,
                            child: Stack(
                              children: [
                                GoogleMap(
                                  initialCameraPosition: CameraPosition(
                                    target: _eventLatLng!,
                                    zoom: 15,
                                  ),
                                  markers: {
                                    Marker(
                                      markerId: const MarkerId('event'),
                                      position: _eventLatLng!,
                                    ),
                                  },
                                  zoomControlsEnabled: false,
                                  scrollGesturesEnabled: false,
                                  zoomGesturesEnabled: false,
                                  rotateGesturesEnabled: false,
                                  tiltGesturesEnabled: false,
                                  myLocationButtonEnabled: false,
                                  liteModeEnabled: true,
                                ),
                                // Overlay to open Google Maps on tap
                                Positioned.fill(
                                  child: Material(
                                    color: AppColors.white.withValues(alpha: 0.0),
                                    child: InkWell(
                                      onTap: () =>
                                          _openInMaps(event.location!),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (_isGeocoding)
                        Container(
                          height: 180,
                          decoration: BoxDecoration(
                            color: AppColors.sectionBg,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                    ],
                    const SizedBox(height: 12),
                    _InfoRow(
                      icon: Icons.people_outline,
                      title: 'Katilimci',
                      value: event.maxAttendees != null
                          ? '${event.attendeeCount} / ${event.maxAttendees}'
                          : '${event.attendeeCount} kisi',
                    ),
                    const Divider(height: 32),
                    // Description
                    Text(
                      'Hakkinda',
                      style: AppTextStyles.h4.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.description,
                      style: AppTextStyles.bodyLg.copyWith(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 100), // Space for FAB
                  ],
                ),
              ),
            ),
          ],
        );
      }),
      // Gradient FAB — pink→redAccent→orange (create_screen pattern)
      floatingActionButton: Obx(() {
        final event = _ctrl.selectedEvent.value;
        if (event == null) return const SizedBox.shrink();
        return GestureDetector(
          onTap: () {
            HapticFeedback.mediumImpact();
            _ctrl.toggleAttendance(event);
          },
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
            decoration: BoxDecoration(
              gradient: event.isAttending
                  ? const LinearGradient(
                      colors: [
                        AppColors.success,
                        AppColors.verified,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : const LinearGradient(
                      colors: AppColors.instagramGradient,
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
              borderRadius: BorderRadius.circular(AppRadius.xl),
              boxShadow: [
                BoxShadow(
                  color: event.isAttending
                      ? AppColors.success.withValues(alpha: 0.4)
                      : AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  event.isAttending
                      ? Icons.check_circle_outline
                      : Icons.add,
                  color: AppColors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  event.isAttending ? 'Katiliyorum' : 'Katil',
                  style: AppTextStyles.buttonLabel.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildGradientHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppGradients.purpleDark,
      ),
      child: Center(
        child: Icon(Icons.event, size: 72, color: AppColors.white.withValues(alpha: 0.54)),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.followBlue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.followBlue.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.xs + 2),
            ),
            child: Icon(icon, size: 20, color: AppColors.followBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.subtitleText,
                  ),
                ),
                Text(
                  value,
                  style: AppTextStyles.h6,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
