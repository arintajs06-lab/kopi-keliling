enum UserRole { admin, driver }

class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
  });

  final String id;
  final String email;
  final String name;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;
  bool get isDriver => role == UserRole.driver;

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    final roleRaw = (data['role'] as String? ?? 'driver').toLowerCase();
    return AppUser(
      id: id,
      email: data['email'] as String? ?? '',
      name: data['name'] as String? ?? 'Pengguna',
      role: roleRaw == 'admin' ? UserRole.admin : UserRole.driver,
    );
  }

  Map<String, dynamic> toMap() => {
    'email': email,
    'name': name,
    'role': isAdmin ? 'admin' : 'driver',
  };
}
