class UserModel {
  const UserModel({
    required this.uid,
    required this.username,
    required this.name,
    required this.address,
    required this.phone,
    required this.gender,
    required this.profileImageUrl,
    required this.createdAtMillis,
  });

  final String uid;
  final String username;
  final String name;
  final String address;
  final String phone;
  final String gender;
  final String profileImageUrl;
  final int createdAtMillis;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'name': name,
      'address': address,
      'phone': phone,
      'gender': gender,
      'profileImageUrl': profileImageUrl,
      'createdAtMillis': createdAtMillis,
    };
  }

  static UserModel fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: (map['uid'] ?? '') as String,
      username: (map['username'] ?? '') as String,
      name: (map['name'] ?? '') as String,
      address: (map['address'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      gender: (map['gender'] ?? '') as String,
      profileImageUrl: (map['profileImageUrl'] ?? '') as String,
      createdAtMillis: (map['createdAtMillis'] ?? 0) as int,
    );
  }
}

