import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/property_provider.dart';
import '../../config/theme_config.dart';
import '../../models/property_model.dart';
import 'location_picker_screen.dart';

class EditPropertyScreen extends StatefulWidget {
  final PropertyModel property;

  const EditPropertyScreen({super.key, required this.property});

  @override
  State<EditPropertyScreen> createState() => _EditPropertyScreenState();
}

class _EditPropertyScreenState extends State<EditPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _rentPriceController;
  late TextEditingController _salePriceController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _amenityController;
  late TextEditingController _imageUrlController;

  late String _availabilityStatus;
  late List<String> _amenities;
  late List<String> _imageUrls;
  late Map<String, TextEditingController> _nearbyControllers;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.property.title);
    _descriptionController = TextEditingController(text: widget.property.description);
    _rentPriceController = TextEditingController(
        text: widget.property.rentPrice != null ? widget.property.rentPrice!.toStringAsFixed(0) : '');
    _salePriceController = TextEditingController(
        text: widget.property.salePrice != null ? widget.property.salePrice!.toStringAsFixed(0) : '');
    _latitudeController = TextEditingController(text: widget.property.latitude.toStringAsFixed(6));
    _longitudeController = TextEditingController(text: widget.property.longitude.toStringAsFixed(6));
    _amenityController = TextEditingController();
    _imageUrlController = TextEditingController();
    _availabilityStatus = widget.property.availabilityStatus;
    _amenities = [...widget.property.amenities];
    _imageUrls = [...widget.property.images];
    _nearbyControllers = {
      'roads': TextEditingController(text: widget.property.nearbyFacilities['roads']?.toString() ?? ''),
      'schools': TextEditingController(text: widget.property.nearbyFacilities['schools']?.toString() ?? ''),
      'markets': TextEditingController(text: widget.property.nearbyFacilities['markets']?.toString() ?? ''),
      'transport': TextEditingController(text: widget.property.nearbyFacilities['transport']?.toString() ?? ''),
    };
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _rentPriceController.dispose();
    _salePriceController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _amenityController.dispose();
    _imageUrlController.dispose();
    for (final c in _nearbyControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => LocationPickerScreen(
          initialLatitude: double.tryParse(_latitudeController.text),
          initialLongitude: double.tryParse(_longitudeController.text),
        ),
      ),
    );
    if (result != null && result is LatLng) {
      _latitudeController.text = result.latitude.toStringAsFixed(6);
      _longitudeController.text = result.longitude.toStringAsFixed(6);
      setState(() {});
    }
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final propertyProvider = Provider.of<PropertyProvider>(context, listen: false);

    final success = await propertyProvider.updateProperty(
      propertyId: widget.property.id,
      brokerId: authProvider.currentBroker!.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      availabilityStatus: _availabilityStatus,
      rentPrice: _rentPriceController.text.isNotEmpty ? double.parse(_rentPriceController.text) : null,
      salePrice: _salePriceController.text.isNotEmpty ? double.parse(_salePriceController.text) : null,
      images: _imageUrls,
      amenities: _amenities,
      nearbyFacilities: {
        'roads': _nearbyControllers['roads']!.text.trim(),
        'schools': _nearbyControllers['schools']!.text.trim(),
        'markets': _nearbyControllers['markets']!.text.trim(),
        'transport': _nearbyControllers['transport']!.text.trim(),
      },
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Property updated'),
          backgroundColor: ThemeConfig.successColor,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(propertyProvider.errorMessage ?? 'Update failed'),
          backgroundColor: ThemeConfig.errorColor,
        ),
      );
    }
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (image == null) return;
    
    if (!mounted) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final propertyProvider = Provider.of<PropertyProvider>(context, listen: false);
    setState(() {
      _isUploadingImage = true;
    });
    final url = await propertyProvider.uploadPropertyImage(authProvider.currentBroker!.id, image.path);
    if (!mounted) return;
    setState(() {
      _isUploadingImage = false;
      if (url != null && url.isNotEmpty) {
        _imageUrls.add(url);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(propertyProvider.errorMessage ?? 'Upload failed'), backgroundColor: ThemeConfig.errorColor),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Property'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _latitudeController,
                        decoration: const InputDecoration(labelText: 'Latitude'),
                        keyboardType: TextInputType.number,
                        validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _longitudeController,
                        decoration: const InputDecoration(labelText: 'Longitude'),
                        keyboardType: TextInputType.number,
                        validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _pickLocation,
                      icon: const Icon(Icons.location_on, color: ThemeConfig.primaryColor),
                      tooltip: 'Pick from Map',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _rentPriceController,
                        decoration: const InputDecoration(labelText: 'Rent Price (₹/month)'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _salePriceController,
                        decoration: const InputDecoration(labelText: 'Sale Price (₹)'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _availabilityStatus,
                  decoration: const InputDecoration(labelText: 'Availability'),
                  items: const [
                    DropdownMenuItem(value: 'available', child: Text('Available')),
                    DropdownMenuItem(value: 'rented', child: Text('Rented')),
                    DropdownMenuItem(value: 'sold', child: Text('Sold')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _availabilityStatus = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                const Text('Amenities', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _amenityController,
                        decoration: const InputDecoration(
                          hintText: 'e.g., Parking',
                          prefixIcon: Icon(Icons.add_circle_outline),
                        ),
                        onSubmitted: (_) {
                          if (_amenityController.text.trim().isEmpty) return;
                          setState(() {
                            _amenities.add(_amenityController.text.trim());
                            _amenityController.clear();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        if (_amenityController.text.trim().isEmpty) return;
                        setState(() {
                          _amenities.add(_amenityController.text.trim());
                          _amenityController.clear();
                        });
                      },
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _amenities
                      .map(
                        (a) => Chip(
                          label: Text(a),
                          onDeleted: () {
                            setState(() {
                              _amenities.remove(a);
                            });
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                const Text('Images', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _imageUrlController,
                        decoration: const InputDecoration(hintText: 'https://... or use upload below', prefixIcon: Icon(Icons.link)),
                        onSubmitted: (_) {
                          if (_imageUrlController.text.trim().isEmpty) return;
                          setState(() {
                            _imageUrls.add(_imageUrlController.text.trim());
                            _imageUrlController.clear();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        if (_imageUrlController.text.trim().isEmpty) return;
                        setState(() {
                          _imageUrls.add(_imageUrlController.text.trim());
                          _imageUrlController.clear();
                        });
                      },
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isUploadingImage ? null : _pickAndUploadImage,
                      icon: _isUploadingImage
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.upload_file),
                      label: Text(_isUploadingImage ? 'Uploading...' : 'Upload from device'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _imageUrls
                      .map(
                        (u) => Stack(
                          alignment: Alignment.topRight,
                          children: [
                            Container(
                              width: 100,
                              height: 70,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: NetworkImage(u),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _imageUrls.remove(u);
                                });
                              },
                              icon: const Icon(Icons.close, size: 18),
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                const Text('Nearby Facilities', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _nearbyControllers['roads'],
                  decoration: const InputDecoration(
                    labelText: 'Nearby Roads',
                    hintText: 'e.g., 200m to NH48',
                    prefixIcon: Icon(Icons.alt_route),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nearbyControllers['schools'],
                  decoration: const InputDecoration(
                    labelText: 'Schools',
                    hintText: 'e.g., 1km to DPS',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nearbyControllers['markets'],
                  decoration: const InputDecoration(
                    labelText: 'Markets',
                    hintText: 'e.g., 500m to Central Market',
                    prefixIcon: Icon(Icons.store_mall_directory_outlined),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nearbyControllers['transport'],
                  decoration: const InputDecoration(
                    labelText: 'Transport',
                    hintText: 'e.g., 300m to Metro Station',
                    prefixIcon: Icon(Icons.directions_transit_outlined),
                  ),
                ),
                const SizedBox(height: 32),
                Consumer<PropertyProvider>(
                  builder: (context, provider, _) {
                    return ElevatedButton(
                      onPressed: provider.isLoading ? null : _handleUpdate,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: provider.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Update Property'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


