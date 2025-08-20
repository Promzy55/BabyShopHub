class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final List<String> addresses; // ✅ add addresses

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.addresses = const [], // default empty list
  });

  factory AppUser.fromMap(Map<String, dynamic> data, String uid) {
    return AppUser(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      addresses: List<String>.from(data['addresses'] ?? []), // load addresses
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'addresses': addresses, // include addresses
    };
  }
}
