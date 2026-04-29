// ============================================================
// Donor Provider - Manages donor search and filtering
// ============================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/donor_model.dart';
import '../data/mock_data.dart';

// Donor state
class DonorState {
  final List<DonorModel> allDonors;
  final List<DonorModel> filteredDonors;
  final String? selectedBloodGroup;
  final String? selectedLocation;
  final bool isLoading;

  const DonorState({
    this.allDonors = const [],
    this.filteredDonors = const [],
    this.selectedBloodGroup,
    this.selectedLocation,
    this.isLoading = false,
  });

  DonorState copyWith({
    List<DonorModel>? allDonors,
    List<DonorModel>? filteredDonors,
    String? selectedBloodGroup,
    String? selectedLocation,
    bool? isLoading,
  }) {
    return DonorState(
      allDonors: allDonors ?? this.allDonors,
      filteredDonors: filteredDonors ?? this.filteredDonors,
      selectedBloodGroup: selectedBloodGroup ?? this.selectedBloodGroup,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class DonorNotifier extends StateNotifier<DonorState> {
  DonorNotifier() : super(const DonorState()) {
    loadDonors();
  }

  // Load mock donors
  Future<void> loadDonors() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(seconds: 1));
    state = DonorState(
      allDonors: MockData.donors,
      filteredDonors: MockData.donors,
      isLoading: false,
    );
  }

  // Filter donors by blood group
  void filterByBloodGroup(String? bloodGroup) {
    List<DonorModel> filtered = state.allDonors;

    if (bloodGroup != null && bloodGroup.isNotEmpty) {
      filtered = filtered.where((d) => d.bloodGroup == bloodGroup).toList();
    }

    if (state.selectedLocation != null && state.selectedLocation!.isNotEmpty) {
      filtered = filtered
          .where((d) =>
              d.location.toLowerCase().contains(state.selectedLocation!.toLowerCase()))
          .toList();
    }

    state = state.copyWith(
      filteredDonors: filtered,
      selectedBloodGroup: bloodGroup,
    );
  }

  // Filter donors by location
  void filterByLocation(String? location) {
    List<DonorModel> filtered = state.allDonors;

    if (state.selectedBloodGroup != null && state.selectedBloodGroup!.isNotEmpty) {
      filtered = filtered.where((d) => d.bloodGroup == state.selectedBloodGroup).toList();
    }

    if (location != null && location.isNotEmpty) {
      filtered = filtered
          .where((d) => d.location.toLowerCase().contains(location.toLowerCase()))
          .toList();
    }

    state = state.copyWith(
      filteredDonors: filtered,
      selectedLocation: location,
    );
  }

  // Reset all filters
  void resetFilters() {
    state = state.copyWith(
      filteredDonors: state.allDonors,
      selectedBloodGroup: null,
      selectedLocation: null,
    );
  }
}

final donorProvider = StateNotifierProvider<DonorNotifier, DonorState>((ref) {
  return DonorNotifier();
});
