import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../models/property_model.dart';
import '../../config/theme_config.dart';

class PropertyDetailScreen extends StatelessWidget {
  final PropertyModel property;

  const PropertyDetailScreen({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(property.title),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 240,
              child: property.images.isEmpty
                  ? Container(
                      color: Colors.grey[200],
                      child: const Center(child: Icon(Icons.image_not_supported_outlined, size: 48)),
                    )
                  : PageView.builder(
                      itemCount: property.images.length,
                      itemBuilder: (context, index) {
                        return Image.network(
                          property.images[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[200],
                              child: const Center(child: Icon(Icons.broken_image_outlined, size: 48)),
                            );
                          },
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.title,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: ThemeConfig.textPrimaryColor),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    property.address,
                    style: const TextStyle(color: ThemeConfig.textSecondaryColor),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Chip(
                        label: Text(property.propertyType.toUpperCase()),
                        backgroundColor: ThemeConfig.primaryColor.withValues(alpha: 0.1),
                        labelStyle: const TextStyle(color: ThemeConfig.primaryColor),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(property.availabilityStatus.toUpperCase()),
                        backgroundColor: ThemeConfig.successColor.withValues(alpha: 0.1),
                        labelStyle: const TextStyle(color: ThemeConfig.successColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    property.priceDisplay,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ThemeConfig.primaryColor),
                  ),
                  const SizedBox(height: 8),
                  Text('${property.areaSqft.toStringAsFixed(0)} sqft', style: const TextStyle(color: ThemeConfig.textSecondaryColor)),
                  const SizedBox(height: 16),
                  const Text('Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(property.description, style: const TextStyle(height: 1.5)),
                  const SizedBox(height: 16),
                  if (property.amenities.isNotEmpty) ...[
                    const Text('Amenities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: property.amenities.map((a) => Chip(label: Text(a))).toList(),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const Text('Nearby Facilities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  _FacilityRow(label: 'Roads', value: property.nearbyFacilities['roads']?.toString()),
                  _FacilityRow(label: 'Schools', value: property.nearbyFacilities['schools']?.toString()),
                  _FacilityRow(label: 'Markets', value: property.nearbyFacilities['markets']?.toString()),
                  _FacilityRow(label: 'Transport', value: property.nearbyFacilities['transport']?.toString()),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(property.latitude, property.longitude),
                        zoom: 14,
                      ),
                      markers: {
                        Marker(
                          markerId: MarkerId(property.id),
                          position: LatLng(property.latitude, property.longitude),
                          infoWindow: InfoWindow(title: property.title),
                        ),
                      },
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                    ),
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

class _FacilityRow extends StatelessWidget {
  final String label;
  final String? value;

  const _FacilityRow({required this.label, this.value});

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: const TextStyle(color: ThemeConfig.textSecondaryColor))),
          const SizedBox(width: 8),
          Expanded(child: Text(value!)),
        ],
      ),
    );
  }
}




