/// Personal details that travel with every emergency SMS.
class UserProfile {
  const UserProfile({
    this.fullName = '',
    this.age = '',
    this.height = '',
    this.bloodGroup = '',
    this.address = '',
    this.medicalInfo = '',
  });

  final String fullName;
  final String age;
  final String height;
  final String bloodGroup;
  final String address;
  final String medicalInfo;

  bool get isEmpty => fullName.isEmpty && address.isEmpty;

  bool get isComplete =>
      fullName.trim().isNotEmpty &&
      age.trim().isNotEmpty &&
      bloodGroup.trim().isNotEmpty &&
      address.trim().isNotEmpty;

  UserProfile copyWith({
    String? fullName,
    String? age,
    String? height,
    String? bloodGroup,
    String? address,
    String? medicalInfo,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      height: height ?? this.height,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      address: address ?? this.address,
      medicalInfo: medicalInfo ?? this.medicalInfo,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'fullName': fullName,
        'age': age,
        'height': height,
        'bloodGroup': bloodGroup,
        'address': address,
        'medicalInfo': medicalInfo,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        fullName: (json['fullName'] as String?) ?? '',
        age: (json['age'] as String?) ?? '',
        height: (json['height'] as String?) ?? '',
        bloodGroup: (json['bloodGroup'] as String?) ?? '',
        address: (json['address'] as String?) ?? '',
        medicalInfo: (json['medicalInfo'] as String?) ?? '',
      );
}
