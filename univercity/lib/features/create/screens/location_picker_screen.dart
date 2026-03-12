import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:unipp/core/theme/app_colors.dart';
import 'package:unipp/core/theme/app_radius.dart';
import 'package:unipp/core/theme/app_shadows.dart';
import 'package:unipp/core/theme/app_text_styles.dart';
import 'package:unipp/core/utils/location_service.dart';
import 'package:unipp/features/create/models/location_model.dart';

/// Full-screen Google Maps location picker.
/// Returns a [SelectedLocation] via Get.back(result:).
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final LocationService _locationService = LocationService();
  final TextEditingController _searchCtrl = TextEditingController();

  GoogleMapController? _mapController;
  LatLng _center = const LatLng(41.0082, 28.9784); // Istanbul default
  String? _address;
  bool _loadingAddress = false;
  bool _loadingCurrentLocation = false;
  Timer? _debounce;

  // Search state
  List<_SearchResult> _searchResults = [];
  bool _showSearchResults = false;

  @override
  void initState() {
    super.initState();
    _goToCurrentLocation(initial: true);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _goToCurrentLocation({bool initial = false}) async {
    setState(() => _loadingCurrentLocation = true);
    try {
      final pos = await _locationService.getCurrentLocation();
      final newCenter = LatLng(pos.latitude, pos.longitude);
      setState(() => _center = newCenter);
      await _mapController?.animateCamera(CameraUpdate.newLatLngZoom(newCenter, 16));
      _reverseGeocode(newCenter);
    } catch (e) {
      if (!initial) {
        Get.snackbar(
          'Konum Hatasi',
          e.toString(),
          backgroundColor: AppColors.errorLight,
          colorText: AppColors.error,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      if (mounted) setState(() => _loadingCurrentLocation = false);
    }
  }

  void _reverseGeocode(LatLng pos) async {
    setState(() => _loadingAddress = true);
    final addr = await _locationService.getAddressFromCoords(
      pos.latitude,
      pos.longitude,
    );
    if (mounted) {
      setState(() {
        _address = addr;
        _loadingAddress = false;
      });
    }
  }

  void _onCameraIdle() {
    _reverseGeocode(_center);
  }

  void _onCameraMove(CameraPosition position) {
    _center = position.target;
  }

  void _confirmLocation() {
    Get.back(
      result: SelectedLocation(
        latitude: _center.latitude,
        longitude: _center.longitude,
        address: _address,
        placeName: _address,
      ),
    );
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearchResults = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 600), () async {
      try {
        final locations = await locationFromAddress(query);
        final results = <_SearchResult>[];
        for (final loc in locations.take(5)) {
          final placemarks = await placemarkFromCoordinates(
            loc.latitude,
            loc.longitude,
          );
          final p = placemarks.isNotEmpty ? placemarks.first : null;
          final parts = <String>[
            if (p?.thoroughfare?.isNotEmpty == true) p!.thoroughfare!,
            if (p?.subLocality?.isNotEmpty == true) p!.subLocality!,
            if (p?.locality?.isNotEmpty == true) p!.locality!,
            if (p?.administrativeArea?.isNotEmpty == true)
              p!.administrativeArea!,
            if (p?.country?.isNotEmpty == true) p!.country!,
          ];
          results.add(_SearchResult(
            name: parts.isNotEmpty ? parts.join(', ') : query,
            latLng: LatLng(loc.latitude, loc.longitude),
          ));
        }
        if (mounted) {
          setState(() {
            _searchResults = results;
            _showSearchResults = results.isNotEmpty;
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _searchResults = [];
            _showSearchResults = false;
          });
        }
      }
    });
  }

  void _selectSearchResult(_SearchResult result) {
    setState(() {
      _center = result.latLng;
      _address = result.name;
      _showSearchResults = false;
      _searchCtrl.clear();
    });
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(result.latLng, 16),
    );
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        foregroundColor: AppColors.black,
        title: Text(
          'Konum Sec',
          style: AppTextStyles.h4,
        ),
        actions: [
          TextButton(
            onPressed: _confirmLocation,
            child: Text(
              'Tamam',
              style: AppTextStyles.h5.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // ── Google Map ──────────────────────────────────────────
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _center,
              zoom: 14,
            ),
            onMapCreated: (controller) => _mapController = controller,
            onCameraMove: _onCameraMove,
            onCameraIdle: _onCameraIdle,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // ── Center pin (always at center of map) ───────────────
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 36),
              child: Icon(
                Icons.location_pin,
                size: 48,
                color: AppColors.error,
              ),
            ),
          ),

          // ── Search bar ─────────────────────────────────────────
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: AppShadows.sm,
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Konum ara...',
                      hintStyle: AppTextStyles.searchHint,
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.subtitleText,
                      ),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _searchResults = [];
                                  _showSearchResults = false;
                                });
                                FocusScope.of(context).unfocus();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    style: AppTextStyles.bodyMd,
                  ),
                ),
                // Search results dropdown
                if (_showSearchResults)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      boxShadow: AppShadows.sm,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: _searchResults.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, color: AppColors.divider),
                      itemBuilder: (_, i) {
                        final r = _searchResults[i];
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.location_on,
                            color: AppColors.error.withValues(alpha: 0.7),
                            size: 20,
                          ),
                          title: Text(
                            r.name,
                            style: AppTextStyles.bodySm,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => _selectSearchResult(r),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // ── Address bar at bottom ──────────────────────────────
          Positioned(
            bottom: 24,
            left: 16,
            right: 80, // leave room for FAB
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                boxShadow: AppShadows.sm,
              ),
              child: Row(
                children: [
                  Icon(Icons.location_pin, color: AppColors.error.withValues(alpha: 0.7), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _loadingAddress
                        ? const SizedBox(
                            height: 14,
                            width: 14,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _address ?? 'Haritada bir konum secin',
                            style: AppTextStyles.bodySm,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Current location FAB ───────────────────────────────────
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: FloatingActionButton(
          onPressed:
              _loadingCurrentLocation ? null : () => _goToCurrentLocation(),
          backgroundColor: AppColors.white,
          child: _loadingCurrentLocation
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location, color: AppColors.universityBlue),
        ),
      ),
    );
  }
}

class _SearchResult {
  final String name;
  final LatLng latLng;
  const _SearchResult({required this.name, required this.latLng});
}
