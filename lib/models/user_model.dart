/// Model đại diện cho người dùng
class UserModel {
  final String email;
  final String displayName;
  final String? phoneNumber;
  final String? avatarUrl;
  final String? address;

  const UserModel({
    required this.email,
    required this.displayName,
    this.phoneNumber,
    this.avatarUrl,
    this.address,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'displayName': displayName,
        'phoneNumber': phoneNumber,
        'avatarUrl': avatarUrl,
        'address': address,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        email: json['email'] as String,
        displayName: json['displayName'] as String,
        phoneNumber: json['phoneNumber'] as String?,
        avatarUrl: json['avatarUrl'] as String?,
        address: json['address'] as String?,
      );
}
