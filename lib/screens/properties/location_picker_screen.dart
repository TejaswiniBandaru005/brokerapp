import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../config/theme_config.dart';

class LocationPickerScreen extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;

  const LocationPickerScreen({super.key, this.initialLatitude, this.initialLongitude});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  LatLng? _selected;

  @override
  void initState() {
    super.initState();
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      _selected = LatLng(widget.initialLatitude!, widget.initialLongitude!);
    }
  }

  CameraPosition get _initialCameraPosition {
    if (_selected != null) {
      return CameraPosition(target: _selected!, zoom: 14);
    }
    // Default to a neutral location (latitude/longitude of 0) with a world view
    return const CameraPosition(target: LatLng(20.5937, 78.9629), zoom: 4); // India centroid
  }

  void _onTap(LatLng latLng) {
    setState(() {
      _selected = latLng;
    });
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>{};
    if (_selected != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('picked'),
          position: _selected!,
          infoWindow: const InfoWindow(title: 'Selected Location'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick Location'),
        backgroundColor: ThemeConfig.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _selected == null
                ? null
                : () {
                    Navigator.of(context).pop(_selected);
                  },
            child: const Text(
              'USE',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: GoogleMap(
        initialCameraPosition: _initialCameraPosition,
        markers: markers,
        onTap: _onTap,
        onMapCreated: (controller) {
          // Map controller available for future use
        },
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        zoomControlsEnabled: true,
        mapToolbarEnabled: true,
      ),
    );
  }
}




