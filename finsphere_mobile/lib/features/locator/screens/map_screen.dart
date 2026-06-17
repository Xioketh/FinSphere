import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../state/map_provider.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mapState = ref.watch(locatorProvider);

    // Guard Clause 1: Loading State
    if (mapState.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Guard Clause 2: Permission/Hardware Error Handling
    if (mapState.errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Error initializing locator:\n${mapState.errorMessage}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );
    }

    // Main Structural UI View
    return Scaffold(
      appBar: AppBar(title: const Text('Service Locator')),
      body: Stack(
        children: [
          // The Google Map Canvas Layer
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: LatLng(
                mapState.currentPosition!.latitude,
                mapState.currentPosition!.longitude,
              ),
              zoom: 14.5,
            ),
            myLocationEnabled: true, // Drops a blue dot on your precise location
            myLocationButtonEnabled: true,
            markers: mapState.markers,
          ),

          // Floating Filter Chips Layer
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(ref, 'All Services', 'all', mapState.selectedFilter),
                  const SizedBox(width: 8),
                  _buildFilterChip(ref, 'ATMs', 'atm', mapState.selectedFilter),
                  const SizedBox(width: 8),
                  _buildFilterChip(ref, 'Banks', 'bank', mapState.selectedFilter),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(WidgetRef ref, String label, String value, String activeValue) {
    final isSelected = value == activeValue;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          ref.read(locatorProvider.notifier).updateFilter(value);
        }
      },
    );
  }
}