// ============================================================
// Donor Model - Represents a blood donor
// ============================================================

class DonorModel {
  final String id;
  final String name;
  final String bloodGroup;
  final String location;
  final double distance; // in km
  final String phone;
  final DateTime lastDonationDate;
  final bool isAvailable;
  final double latitude;
  final double longitude;

  const DonorModel({
    required this.id,
    required this.name,
    required this.bloodGroup,
    required this.location,
    required this.distance,
    required this.phone,
    required this.lastDonationDate,
    this.isAvailable = true,
    this.latitude = 0.0,
    this.longitude = 0.0,
  });
}
