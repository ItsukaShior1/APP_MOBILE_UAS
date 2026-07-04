import '../models/models.dart';

class AuthService {
  // Dummy users data
  static final List<User> _allUsers = [
    // Admin users
    User(
      id: 'admin001',
      name: 'Admin System',
      email: 'admin@ticketing.com',
      username: 'admin',
      password: 'admin123',
      role: UserRole.admin,
      phoneNumber: '081234567890',
      department: 'IT System',
      createdAt: DateTime(2026, 1, 1),
    ),
    // Helpdesk users
    User(
      id: 'helpdesk001',
      name: 'John Helpdesk',
      email: 'john@ticketing.com',
      username: 'johnhd',
      password: 'john123',
      role: UserRole.helpdesk,
      phoneNumber: '081234567891',
      department: 'Support',
      createdAt: DateTime(2026, 1, 15),
    ),
    User(
      id: 'helpdesk002',
      name: 'Sarah Support',
      email: 'sarah@ticketing.com',
      username: 'sarahsupport',
      password: 'sarah123',
      role: UserRole.helpdesk,
      phoneNumber: '081234567892',
      department: 'Support',
      createdAt: DateTime(2026, 1, 20),
    ),
    // Regular users
    User(
      id: 'user001',
      name: 'Budi Santoso',
      email: 'budi@company.com',
      username: 'budi',
      password: 'budi123',
      role: UserRole.user,
      phoneNumber: '081234567893',
      department: 'Finance',
      createdAt: DateTime(2026, 2, 1),
    ),
    User(
      id: 'user002',
      name: 'Siti Nurhaliza',
      email: 'siti@company.com',
      username: 'siti',
      password: 'siti123',
      role: UserRole.user,
      phoneNumber: '081234567894',
      department: 'HR',
      createdAt: DateTime(2026, 2, 5),
    ),
    User(
      id: 'user003',
      name: 'Ahmad Rasyid',
      email: 'ahmad@company.com',
      username: 'ahmad',
      password: 'ahmad123',
      role: UserRole.user,
      phoneNumber: '081234567895',
      department: 'Operations',
      createdAt: DateTime(2026, 2, 10),
    ),
  ];

  // Current logged in user
  static User? _currentUser;

  // Login method
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      // Find user by username and password
      final user = _allUsers.firstWhere(
        (u) => u.username == username && u.password == password,
        orElse: () => throw Exception('Username atau password salah'),
      );

      _currentUser = user;
      return {
        'success': true,
        'message': 'Login berhasil',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
        'user': null,
      };
    }
  }

  // Register method (user only)
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String username,
    required String password,
    required String phoneNumber,
    String? department,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      // Check if username already exists
      final existingUser = _allUsers.firstWhere(
        (u) => u.username == username,
        orElse: () => throw Exception(''),
      );

      if (existingUser.username == username) {
        return {
          'success': false,
          'message': 'Username sudah terdaftar',
          'user': null,
        };
      }
    } catch (e) {
      // Username not found, proceed
    }

    try {
      // Check if email already exists
      final existingEmail = _allUsers.firstWhere(
        (u) => u.email == email,
        orElse: () => throw Exception(''),
      );

      if (existingEmail.email == email) {
        return {
          'success': false,
          'message': 'Email sudah terdaftar',
          'user': null,
        };
      }
    } catch (e) {
      // Email not found, proceed
    }

    // Create new user
    final newUser = User(
      id: 'user${_allUsers.length + 1}',
      name: name,
      email: email,
      username: username,
      password: password,
      role: UserRole.user,
      phoneNumber: phoneNumber,
      department: department ?? 'General',
      createdAt: DateTime.now(),
    );

    _allUsers.add(newUser);
    _currentUser = newUser;

    return {
      'success': true,
      'message': 'Registrasi berhasil',
      'user': newUser,
    };
  }

  // Reset password method
  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final userIndex = _allUsers.indexWhere((u) => u.email == email);

      if (userIndex == -1) {
        return {
          'success': false,
          'message': 'Email tidak ditemukan',
        };
      }

      // Update password
      _allUsers[userIndex] = _allUsers[userIndex].copyWith(
        password: newPassword,
      );

      return {
        'success': true,
        'message': 'Password berhasil direset',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan',
      };
    }
  }

  // Logout method
  static Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
  }

  // Get current user
  static User? getCurrentUser() {
    return _currentUser;
  }

  // Set current user (for testing)
  static void setCurrentUser(User? user) {
    _currentUser = user;
  }

  // Get user by ID
  static User? getUserById(String id) {
    try {
      return _allUsers.firstWhere((u) => u.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get all helpdesk/admin users
  static List<User> getHelpdeskUsers() {
    return _allUsers
        .where((u) => u.role == UserRole.helpdesk || u.role == UserRole.admin)
        .toList();
  }
}
