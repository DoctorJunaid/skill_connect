import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class LocationService {
  static LocationService? _instance;
  static LocationService get instance => _instance ??= LocationService._();
  LocationService._();

  Position? _currentPosition;
  String? _currentAddress;
  bool _isLocationEnabled = false;

  Position? get currentPosition => _currentPosition;
  String? get currentAddress => _currentAddress;
  bool get isLocationEnabled => _isLocationEnabled;

  /// Initialize location service and request permissions with Android-specific handling
  Future<LocationPermissionResult> initialize() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _isLocationEnabled = false;
        return LocationPermissionResult.serviceDisabled;
      }

      // Android-specific permission handling
      if (Platform.isAndroid) {
        // Check both location permissions for Android
        PermissionStatus fineLocationStatus = await Permission.locationWhenInUse.status;
        PermissionStatus coarseLocationStatus = await Permission.location.status;
        
        // Request permissions if denied
        if (fineLocationStatus.isDenied || coarseLocationStatus.isDenied) {
          Map<Permission, PermissionStatus> statuses = await [
            Permission.locationWhenInUse,
            Permission.location,
          ].request();
          
          fineLocationStatus = statuses[Permission.locationWhenInUse] ?? PermissionStatus.denied;
          coarseLocationStatus = statuses[Permission.location] ?? PermissionStatus.denied;
        }

        // Check if any permission is permanently denied
        if (fineLocationStatus.isPermanentlyDenied || coarseLocationStatus.isPermanentlyDenied) {
          _isLocationEnabled = false;
          return LocationPermissionResult.permanentlyDenied;
        }

        // Check if permissions are granted
        if (fineLocationStatus.isGranted || coarseLocationStatus.isGranted) {
          _isLocationEnabled = true;
          return LocationPermissionResult.granted;
        } else {
          _isLocationEnabled = false;
          return LocationPermissionResult.denied;
        }
      } else {
        // iOS and other platforms
        PermissionStatus permissionStatus = await Permission.location.status;
        
        if (permissionStatus.isDenied) {
          permissionStatus = await Permission.location.request();
        }

        if (permissionStatus.isDenied) {
          _isLocationEnabled = false;
          return LocationPermissionResult.denied;
        }

        if (permissionStatus.isPermanentlyDenied) {
          _isLocationEnabled = false;
          return LocationPermissionResult.permanentlyDenied;
        }

        _isLocationEnabled = true;
        return LocationPermissionResult.granted;
      }
    } catch (e) {
      _isLocationEnabled = false;
      return LocationPermissionResult.error;
    }
  }

  /// Get current location using GPS + network with Android optimization
  Future<LocationResult> getCurrentLocation() async {
    try {
      if (!_isLocationEnabled) {
        LocationPermissionResult permissionResult = await initialize();
        if (permissionResult != LocationPermissionResult.granted) {
          return LocationResult.error(permissionResult);
        }
      }

      // Try to get current position with high accuracy first
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw Exception('Location timeout'),
      );

      _currentPosition = position;
      await _getAddressFromCoordinates(position);
      return LocationResult.success(position);
    } catch (e) {
      // Enhanced fallback strategy
      try {
        // Try last known position first
        Position? lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          _currentPosition = lastPosition;
          await _getAddressFromCoordinates(lastPosition);
          return LocationResult.success(lastPosition);
        }

        // Try with lower accuracy as final fallback
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
        ).timeout(const Duration(seconds: 10));

        _currentPosition = position;
        await _getAddressFromCoordinates(position);
        return LocationResult.success(position);
      } catch (fallbackError) {
        return LocationResult.error(LocationPermissionResult.error);
      }
    }
  }

  /// Get address from coordinates (simplified version)
  Future<void> _getAddressFromCoordinates(Position position) async {
    try {
      // For now, we'll use a simplified address format
      // In a real app, you'd use geocoding services like Google Maps API
      _currentAddress = 'Lat: ${position.latitude.toStringAsFixed(4)}, '
          'Lng: ${position.longitude.toStringAsFixed(4)}';
      
      // You can integrate with geocoding services here
      // For example: Google Geocoding API, Mapbox, etc.
    } catch (e) {
      _currentAddress = 'Location detected';
    }
  }

  /// Get formatted location string for display
  String getLocationDisplayText() {
    if (_currentAddress != null && _currentAddress!.isNotEmpty) {
      return _currentAddress!;
    }
    if (_currentPosition != null) {
      return 'Current Location';
    }
    return 'Location not available';
  }

  /// Check if location permission is granted with Android-specific checks
  Future<bool> hasLocationPermission() async {
    if (Platform.isAndroid) {
      PermissionStatus fineLocation = await Permission.locationWhenInUse.status;
      PermissionStatus coarseLocation = await Permission.location.status;
      return fineLocation.isGranted || coarseLocation.isGranted;
    } else {
      PermissionStatus status = await Permission.location.status;
      return status.isGranted;
    }
  }

  /// Open app settings for location permission
  Future<void> openLocationSettings() async {
    await openAppSettings();
  }

  /// Set manual location (when user enters manually)
  void setManualLocation(String address, {double? lat, double? lng}) {
    _currentAddress = address;
    if (lat != null && lng != null) {
      _currentPosition = Position(
        latitude: lat,
        longitude: lng,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
    }
  }

  /// Clear current location data
  void clearLocation() {
    _currentPosition = null;
    _currentAddress = null;
  }
}

enum LocationPermissionResult {
  granted,
  denied,
  permanentlyDenied,
  serviceDisabled,
  error,
}

class LocationResult {
  final Position? position;
  final LocationPermissionResult? error;
  final bool isSuccess;

  LocationResult.success(this.position) : error = null, isSuccess = true;
  LocationResult.error(this.error) : position = null, isSuccess = false;
}