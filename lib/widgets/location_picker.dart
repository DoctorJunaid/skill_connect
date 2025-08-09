import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/location_service.dart';

class LocationPicker extends StatefulWidget {
  final Function(String address)? onLocationSelected;
  
  const LocationPicker({
    super.key,
    this.onLocationSelected,
  });

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentLocation();
  }

  Future<void> _loadCurrentLocation() async {
    final location = LocationService.instance.getLocationDisplayText();
    setState(() {
      _controller.text = location;
    });
  }

  Future<void> _detectLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await LocationService.instance.getCurrentLocation();
      if (result.isSuccess && result.position != null) {
        final location = LocationService.instance.getLocationDisplayText();
        setState(() {
          _controller.text = location;
        });
        widget.onLocationSelected?.call(location);
      } else {
        _showLocationError(result.error);
      }
    } catch (e) {
      _showLocationError(null);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showLocationError(LocationPermissionResult? error) {
    String message;
    bool showSettings = false;

    switch (error) {
      case LocationPermissionResult.denied:
        message = 'Location permission denied. Please grant permission to detect your location.';
        break;
      case LocationPermissionResult.permanentlyDenied:
        message = 'Location permission permanently denied. Please enable it in app settings.';
        showSettings = true;
        break;
      case LocationPermissionResult.serviceDisabled:
        message = 'Location services are disabled. Please enable them in device settings.';
        break;
      default:
        message = 'Unable to detect location. Please enter manually.';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
        action: showSettings ? SnackBarAction(
          label: 'Settings',
          textColor: Colors.white,
          onPressed: () {
            LocationService.instance.openLocationSettings();
          },
        ) : null,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Select Location',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: 'Enter your location',
              prefixIcon: const Icon(Icons.location_on_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onChanged: (value) {
              widget.onLocationSelected?.call(value);
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _detectLocation,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded),
                  label: Text(_isLoading ? 'Detecting...' : 'Auto-detect'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}