import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// 1. Define a clean data structure for our Map State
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

// 2. The StateNotifier handling business logic
class LocatorNotifier extends StateNotifier<LocatorState> {
  LocatorNotifier() : super(LocatorState()) {
    initializeLocator();
  }

  Future<void> initializeLocator() async {
    try {
      // Handle Location Permissions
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

      // Get current location coordinates
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      state = state.copyWith(currentPosition: position, isLoading: false);
      generateMockPins(); // Seed map markers around user location
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // Changes the active filter and updates visible markers
  void updateFilter(String filter) {
    state = state.copyWith(selectedFilter: filter);
    generateMockPins();
  }

  // Generates smart mock data relative to the user's physical test location
  void generateMockPins() {
    if (state.currentPosition == null) return;

    final lat = state.currentPosition!.latitude;
    final lng = state.currentPosition!.longitude;

    // Hardcoded raw list of institutions
    final allLocations = [
      {
        'id': 'atm_1',
        'title': 'FinSphere Smart ATM 01',
        'type': 'atm',
        'lat': lat + 0.002,
        'lng': lng + 0.002
      },
      {
        'id': 'atm_2',
        'title': 'FinSphere Express ATM 02',
        'type': 'atm',
        'lat': lat - 0.003,
        'lng': lng + 0.004
      },
      {
        'id': 'bank_1',
        'title': 'Apex Central Bank - Branch',
        'type': 'bank',
        'lat': lat + 0.004,
        'lng': lng - 0.002
      },
      {
        'id': 'bank_2',
        'title': 'Vertex Trust Bank',
        'type': 'bank',
        'lat': lat - 0.001,
        'lng': lng - 0.003
      },
    ];

    // Filter based on active Riverpod selection state
    final filteredLocations = allLocations.where((loc) {
      if (state.selectedFilter == 'all') return true;
      return loc['type'] == state.selectedFilter;
    }).toList();

    // Convert raw configurations into formal Google Map Markers
    final Set<Marker> computedMarkers = filteredLocations.map((loc) {
      return Marker(
        markerId: MarkerId(loc['id'] as String),
        position: LatLng(loc['lat'] as double, loc['lng'] as double),
        infoWindow: InfoWindow(title: loc['title'] as String, snippet: (loc['type'] as String).toUpperCase()),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          loc['type'] == 'atm' ? BitmapDescriptor.hueCyan : BitmapDescriptor.hueBlue,
        ),
      );
    }).toSet();

    state = state.copyWith(markers: computedMarkers);
  }
}

// 3. Global provider exposure
final locatorProvider = StateNotifierProvider<LocatorNotifier, LocatorState>((ref) {
  return LocatorNotifier();
});