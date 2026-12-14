import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../models/mandi.dart';

// Shows every mandi from the API as a marker on Google Maps.
class MandiMapTab extends StatelessWidget {
  const MandiMapTab({
    super.key,
    required this.mandis,
    required this.onMandiTap,
    required this.onLongPress,
  });

  final List<Mandi> mandis;
  final void Function(Mandi mandi) onMandiTap;
  final void Function(LatLng point) onLongPress;

  @override
  Widget build(BuildContext context) {
    final markers = mandis.map((mandi) {
      return Marker(
        markerId: MarkerId(mandi.id),
        position: LatLng(mandi.lat, mandi.lng), // lat/lng from the API
        infoWindow: InfoWindow(
          title: mandi.name,
          snippet: '${mandi.mainCrop} - ${mandi.city}',
        ),
        onTap: () => onMandiTap(mandi),
      );
    }).toSet();

    return GoogleMap(
      initialCameraPosition: const CameraPosition(
        target: LatLng(31.0, 72.8),
        zoom: 6,
      ),
      markers: markers,
      onLongPress: onLongPress, // add a mandi at this point
    );
  }
}
