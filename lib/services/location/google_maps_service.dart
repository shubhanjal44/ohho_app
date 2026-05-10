import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GoogleMapsService {
  CameraPosition buildInitialCamera({
    required double latitude,
    required double longitude,
    double zoom = 14,
  }) {
    return CameraPosition(target: LatLng(latitude, longitude), zoom: zoom);
  }

  Marker buildMarker({
    required String markerId,
    required double latitude,
    required double longitude,
    String? title,
    String? snippet,
    BitmapDescriptor? icon,
  }) {
    return Marker(
      markerId: MarkerId(markerId),
      position: LatLng(latitude, longitude),
      infoWindow: InfoWindow(title: title, snippet: snippet),
      icon: icon ?? BitmapDescriptor.defaultMarker,
    );
  }

  Polyline buildRoutePolyline({
    required String id,
    required List<LatLng> points,
    Color color = Colors.orange,
    int width = 5,
  }) {
    return Polyline(
      polylineId: PolylineId(id),
      points: points,
      color: color,
      width: width,
    );
  }

  double calculateDistanceKm({required LatLng from, required LatLng to}) {
    return Geolocator.distanceBetween(
          from.latitude,
          from.longitude,
          to.latitude,
          to.longitude,
        ) /
        1000;
  }

  Duration estimateTravelTime({
    required double distanceKm,
    double averageSpeedKmh = 25,
  }) {
    if (averageSpeedKmh <= 0) {
      return const Duration(minutes: 30);
    }
    final hours = distanceKm / averageSpeedKmh;
    final minutes = (hours * 60).round();
    return Duration(minutes: minutes.clamp(1, 180));
  }
}
