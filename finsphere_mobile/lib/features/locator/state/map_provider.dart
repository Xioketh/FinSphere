import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class PlaceResult {
  final String id;
  final String name;
  final double lat;
  final double lng;
  final String type; // 'atm' or 'bank'

  PlaceResult({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.type,
  });
}

class LocatorState {
  final Position? currentPosition;
  final String selectedFilter; // 'all', 'atm', 'bank'
  final Set<Marker> markers;
  final bool isLoading;
  final String? errorMessage;

  LocatorState({
    this.currentPosition,
    this.selectedFilter = 'all',
    this.markers = const {},
    this.isLoading = true,
    this.errorMessage,
  });

  LocatorState copyWith({
    Position? currentPosition,
    String? selectedFilter,
    Set<Marker>? markers,
    bool? isLoading,
    String? errorMessage,
  }) {
    return LocatorState(
      currentPosition: currentPosition ?? this.currentPosition,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      markers: markers ?? this.markers,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class LocatorNotifier extends StateNotifier<LocatorState> {
  List<PlaceResult> _allFetchedPlaces = [];

  LocatorNotifier() : super(LocatorState()) {
    initializeLocator();
  }

  Future<void> initializeLocator() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Location services are disabled on your device.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied.';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied.';
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      state = state.copyWith(currentPosition: position);
      await fetchNearbyPlaces();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> fetchNearbyPlaces() async {
    if (state.currentPosition == null) return;

    try {
      final apiKey = await const MethodChannel('app/config')
          .invokeMethod<String>('getMapsApiKey') ?? '';

      final lat = state.currentPosition!.latitude;
      final lng = state.currentPosition!.longitude;

      final response = await http.post(
        Uri.parse('https://places.googleapis.com/v1/places:searchNearby'),
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': apiKey,
          'X-Goog-FieldMask': 'places.id,places.displayName,places.location,places.types',
        },
        body: jsonEncode({
          'includedTypes': ['atm', 'bank'],
          'maxResultCount': 20,
          'locationRestriction': {
            'circle': {
              'center': {'latitude': lat, 'longitude': lng},
              'radius': 5000.0,
            },
          },
        }),
      );

      if (response.statusCode != 200) {
        throw 'Places API error ${response.statusCode}: ${response.body}';
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final places = (data['places'] as List<dynamic>?) ?? [];

      _allFetchedPlaces = places.map((p) {
        final types = List<String>.from(p['types'] ?? []);
        final type = types.contains('atm') ? 'atm' : 'bank';
        return PlaceResult(
          id: p['id'] as String,
          name: (p['displayName']?['text'] as String?) ?? 'Unknown',
          lat: (p['location']['latitude'] as num).toDouble(),
          lng: (p['location']['longitude'] as num).toDouble(),
          type: type,
        );
      }).toList();

      _applyFilterAndBuildMarkers();
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void updateFilter(String filter) {
    state = state.copyWith(selectedFilter: filter);
    _applyFilterAndBuildMarkers();
  }

  void _applyFilterAndBuildMarkers() {
    final filtered = _allFetchedPlaces.where((p) {
      if (state.selectedFilter == 'all') return true;
      return p.type == state.selectedFilter;
    }).toList();

    final Set<Marker> computedMarkers = filtered.map((p) {
      return Marker(
        markerId: MarkerId(p.id),
        position: LatLng(p.lat, p.lng),
        infoWindow: InfoWindow(title: p.name, snippet: p.type.toUpperCase()),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          p.type == 'atm' ? BitmapDescriptor.hueCyan : BitmapDescriptor.hueBlue,
        ),
      );
    }).toSet();

    state = state.copyWith(markers: computedMarkers, isLoading: false);
  }
}

final locatorProvider = StateNotifierProvider<LocatorNotifier, LocatorState>((ref) {
  return LocatorNotifier();
});
