import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Non-interactive mini map preview with a single marker.
class LocationMapWidget extends StatelessWidget {
  final double latitude;
  final double longitude;
  final double height;

  const LocationMapWidget({
    super.key,
    required this.latitude,
    required this.longitude,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    final target = LatLng(latitude, longitude);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: AbsorbPointer(
          child: GoogleMap(
            initialCameraPosition: CameraPosition(
              target: target,
              zoom: 15,
            ),
            markers: {
              Marker(
                markerId: const MarkerId('preview'),
                position: target,
              ),
            },
            zoomControlsEnabled: false,
            myLocationButtonEnabled: false,
            myLocationEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
            scrollGesturesEnabled: false,
            zoomGesturesEnabled: false,
            tiltGesturesEnabled: false,
            rotateGesturesEnabled: false,
            liteModeEnabled: true,
          ),
        ),
      ),
    );
  }
}
