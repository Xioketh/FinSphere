import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../state/map_provider.dart';
import '../../../core/theme/app_colors.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mapState = ref.watch(locatorProvider);

    // Guard Clause 1: Loading State
    if (mapState.isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: AppColors.primaryBlue)),
      );
    }

    // Guard Clause 2: Permission/Hardware Error Handling
    if (mapState.errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.white,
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        // elevation: 1,
        shadowColor: Colors.black12,
        // titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              const Text(
                    'Service Locator',
                    style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    ),
                    ),
          ],
        ),
      ),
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
            zoomControlsEnabled: false,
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
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textDark,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        fontSize: 13,
      ),
      selected: isSelected,
      showCheckmark: isSelected,
      checkmarkColor: Colors.white,
      selectedColor: AppColors.primaryBlue,
      backgroundColor: Colors.white.withOpacity(0.8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide.none,
      ),
      onSelected: (selected) {
        if (selected) {
          ref.read(locatorProvider.notifier).updateFilter(value);
        }
      },
    );
  }
}