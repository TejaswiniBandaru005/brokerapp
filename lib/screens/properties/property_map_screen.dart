import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../providers/property_provider.dart';
import '../../config/theme_config.dart';

class PropertyMapScreen extends StatefulWidget {
  const PropertyMapScreen({super.key});

  @override
  State<PropertyMapScreen> createState() => _PropertyMapScreenState();
}

class _PropertyMapScreenState extends State<PropertyMapScreen> {
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _loadPropertyMarkers();
  }

  void _loadPropertyMarkers() {
    final propertyProvider = Provider.of<PropertyProvider>(context, listen: false);
    final markers = <Marker>{};

    for (var property in propertyProvider.properties) {
      markers.add(
        Marker(
          markerId: MarkerId(property.id),
          position: LatLng(property.latitude, property.longitude),
          infoWindow: InfoWindow(
            title: property.title,
            snippet: property.priceDisplay,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );
    }

    setState(() {
      _markers = markers;
    });
  }

  @override
  Widget build(BuildContext context) {
    final propertyProvider = Provider.of<PropertyProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Property Map'),
        backgroundColor: ThemeConfig.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: propertyProvider.properties.isEmpty
          ? const Center(
              child: Text('No properties to display on map'),
            )
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(
                  propertyProvider.properties.first.latitude,
                  propertyProvider.properties.first.longitude,
                ),
                zoom: 12,
              ),
              markers: _markers,
              onMapCreated: (controller) {
                // Map controller available for future use
              },
              myLocationButtonEnabled: true,
              myLocationEnabled: true,
              zoomControlsEnabled: true,
              mapToolbarEnabled: true,
            ),
    );
  }
}
