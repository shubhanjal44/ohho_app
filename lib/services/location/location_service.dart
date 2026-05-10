import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  Future<LocationPermission> requestPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission;
  }

  Future<bool> hasPermission() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  Future<Position> getCurrentLocation({
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) async {
    final enabled = await isLocationServiceEnabled();
    if (!enabled) {
      throw Exception('Location services are disabled.');
    }

    final permission = await requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Location permission not granted.');
    }

    return Geolocator.getCurrentPosition(desiredAccuracy: accuracy);
  }

  Stream<Position> watchLocation({
    LocationAccuracy accuracy = LocationAccuracy.best,
    int distanceFilterMeters = 10,
  }) {
    final settings = LocationSettings(
      accuracy: accuracy,
      distanceFilter: distanceFilterMeters,
    );
    return Geolocator.getPositionStream(locationSettings: settings);
  }

  Future<List<Location>> geocodeAddress(String address) {
    return locationFromAddress(address);
  }

  Future<List<Placemark>> reverseGeocode({
    required double latitude,
    required double longitude,
  }) {
    return placemarkFromCoordinates(latitude, longitude);
  }

  double calculateDistanceKm({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    return Geolocator.distanceBetween(
          startLatitude,
          startLongitude,
          endLatitude,
          endLongitude,
        ) /
        1000;
  }

  bool isWithinRadiusKm({
    required double centerLatitude,
    required double centerLongitude,
    required double targetLatitude,
    required double targetLongitude,
    required double radiusKm,
  }) {
    final distanceKm = calculateDistanceKm(
      startLatitude: centerLatitude,
      startLongitude: centerLongitude,
      endLatitude: targetLatitude,
      endLongitude: targetLongitude,
    );
    return distanceKm <= radiusKm;
  }
}
