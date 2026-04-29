// ============================================================
// User Model
// ============================================================

class UserModel {
  final String id;
  final String name;
  final String email;
  final String bloodGroup;
  final String location;
  final String? avatarUrl;
  final DateTime? lastDonationDate;
  final bool isAvailable;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.bloodGroup,
    required this.location,
    this.avatarUrl,
    this.lastDonationDate,
    this.isAvailable = true,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? bloodGroup,
    String? location,
    String? avatarUrl,
    DateTime? lastDonationDate,
    bool? isAvailable,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      location: location ?? this.location,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
