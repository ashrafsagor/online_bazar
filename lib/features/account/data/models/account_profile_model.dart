class AccountProfileModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final bool isVerified;

  const AccountProfileModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    this.isVerified = true,
  });

  AccountProfileModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? address,
  }) {
    return AccountProfileModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      isVerified: isVerified,
    );
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'OB';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  static List<AccountProfileModel> savedSwitchProfiles(
    AccountProfileModel current,
  ) {
    return [
      current,
      const AccountProfileModel(
        id: 'profile-tanvir',
        fullName: 'Tanvir Ahmed',
        email: 'tanvir.ahmed@gmail.com',
        phone: '+880 1712-345678',
        address: 'House 22, Road 11, Banani, Dhaka 1213',
      ),
      const AccountProfileModel(
        id: 'profile-office',
        fullName: 'Office Account',
        email: 'procurement@dhakatech.com',
        phone: '+880 1823-908112',
        address: 'Level 7, Karwan Bazar, Tejgaon, Dhaka 1215',
      ),
    ];
  }
}
