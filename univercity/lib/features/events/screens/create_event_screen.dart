import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_responsive.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/features/events/controllers/event_controller.dart';
import 'package:unipp/features/events/widgets/location_picker_screen.dart';
import 'package:unipp/shared/widgets/app_snackbar.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _maxAttendeesCtrl = TextEditingController();

  DateTime _eventDate = DateTime.now().add(const Duration(days: 1));
  LatLng? _pickedLatLng;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    _maxAttendeesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.of(context).push<LocationPickResult>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(initialLocation: _pickedLatLng),
      ),
    );
    if (result != null) {
      setState(() {
        _pickedLatLng = result.latLng;
        _locationCtrl.text = result.address;
      });
    }
  }

  Future<void> _pickEventDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_eventDate),
    );
    if (time == null) return;
    setState(() {
      _eventDate = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final ctrl = Get.find<EventController>();
      await ctrl.createEvent(
        title: _titleCtrl.text.trim(),
        eventDate: _eventDate,
        description: _descCtrl.text.trim().isEmpty
            ? null
            : _descCtrl.text.trim(),
        location: _locationCtrl.text.trim().isEmpty
            ? null
            : _locationCtrl.text.trim(),
        maxAttendees: int.tryParse(_maxAttendeesCtrl.text.trim()),
      );
      Get.back();
      AppSnackbar.success('Başarılı', message: 'Etkinlik oluşturuldu');
    } catch (e) {
      AppSnackbar.error('Hata', message: 'Etkinlik oluşturulamadı');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _formatDateTime(DateTime dt) {
    return DateFormat('d MMM yyyy, HH:mm', 'tr_TR').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        title: Text(
          'Etkinlik Oluştur',
          style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Builder(builder: (context) {
          final r = AppResponsive.of(context);
          return ListView(
          padding: EdgeInsets.all(r.screenPadding),
          children: [
            // Title
            const _SectionLabel('Etkinlik Adı'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleCtrl,
              decoration: _inputDecoration('Etkinlik başlığı girin'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Başlık zorunlu' : null,
            ),
            const SizedBox(height: 20),

            // Description
            const _SectionLabel('Açıklama'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: _inputDecoration('Etkinlik hakkında yazın...'),
            ),
            const SizedBox(height: 20),

            // Date & Time
            const _SectionLabel('Tarih ve Saat'),
            const SizedBox(height: 8),
            _DatePickerTile(
              label: 'Etkinlik Tarihi',
              value: _formatDateTime(_eventDate),
              onTap: _pickEventDate,
            ),
            const SizedBox(height: 20),

            // Location
            const _SectionLabel('Konum'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _locationCtrl,
              readOnly: true,
              decoration: _inputDecoration('Haritadan konum seç').copyWith(
                suffixIcon: const Icon(Icons.map_outlined,
                    color: AppColors.followBlue),
              ),
              onTap: _pickLocation,
            ),
            if (_pickedLatLng != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox(
                  height: r.scale(150),
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _pickedLatLng!,
                      zoom: 15,
                    ),
                    markers: {
                      Marker(
                        markerId: const MarkerId('picked'),
                        position: _pickedLatLng!,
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
                ),
              ),
            ],
            const SizedBox(height: 20),

            // Max Attendees
            const _SectionLabel('Maksimum Katılımcı (opsiyonel)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _maxAttendeesCtrl,
              keyboardType: TextInputType.number,
              decoration: _inputDecoration('Boş bırakırsanız sınırsız'),
            ),
            const SizedBox(height: 20),

            const SizedBox(height: 12),

            // Submit
            SizedBox(
              width: double.infinity,
              height: r.scale(52),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.searchBar),
                  ),
                ),
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Etkinlik Oluştur',
                        style: AppTextStyles.buttonLabel.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        );
        }),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.body.copyWith(
        color: AppColors.hintText,
      ),
      filled: true,
      fillColor: AppColors.sectionBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.cardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.h6.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.sectionBg,
          border: Border.all(color: AppColors.cardBorder),
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.smallLabel.copyWith(
                fontWeight: FontWeight.w400,
                color: AppColors.subtitleText,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 14, color: AppColors.followBlue),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    value,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

