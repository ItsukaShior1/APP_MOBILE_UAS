import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../models/models.dart';

class SupabaseAuthService {
  final supabase.SupabaseClient _client = supabase.Supabase.instance.client;

  // Get current user
  supabase.User? get currentSupabaseUser => _client.auth.currentUser;

  // Get current app User
  User? get currentUser {
    final sUser = currentSupabaseUser;
    if (sUser == null) return null;
    return _mapSupabaseUserToUser(sUser);
  }

  Future<User?> _fetchProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return User.fromMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<User?> getProfile(String userId) => _fetchProfile(userId);

  User _mapSupabaseUserToUser(supabase.User sUser) {
    final meta = sUser.userMetadata ?? {};
    return User(
      id: sUser.id,
      name: meta['name'] ?? sUser.email?.split('@').first ?? 'User',
      email: sUser.email ?? '',
      username: meta['username'] ?? (sUser.email?.split('@').first ?? ''),
      role: meta['role'] ?? 'user',
      phoneNumber: meta['phone_number'],
      department: meta['department'],
      createdAt: DateTime.tryParse(sUser.createdAt) ?? DateTime.now(),
    );
  }

  // Sign in with username/email + password
  Future<Map<String, dynamic>> signIn({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: identifier.contains('@') ? identifier : '$identifier@ticketing.local',
        password: password,
      );

      if (response.user == null) {
        return {'success': false, 'message': 'Login gagal', 'user': null};
      }

      // Ensure a profile row exists, then load it
      await _ensureProfile(response.user!);
      final user = await _fetchProfile(response.user!.id);

      return {
        'success': true,
        'message': 'Login berhasil',
        'user': user ?? _mapSupabaseUserToUser(response.user!),
      };
    } on supabase.AuthException catch (e) {
      return {'success': false, 'message': e.message, 'user': null};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e', 'user': null};
    }
  }

  // Register new user
  Future<Map<String, dynamic>> signUp({
    required String name,
    required String email,
    required String username,
    required String password,
    required String phoneNumber,
    String? department,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'username': username,
          'phone_number': phoneNumber,
          'department': department ?? 'General',
          'role': 'user',
        },
      );

      if (response.user == null) {
        return {'success': false, 'message': 'Registrasi gagal', 'user': null};
      }

      // Insert into profiles table
      try {
        await _client.from('profiles').insert({
          'id': response.user!.id,
          'name': name,
          'email': email,
          'username': username,
          'role': 'user',
          'phone_number': phoneNumber,
          'department': department ?? 'General',
        });
      } catch (e) {
        // Profile may already exist
      }

      final user = await _fetchProfile(response.user!.id);
      return {
        'success': true,
        'message': 'Registrasi berhasil',
        'user': user ?? _mapSupabaseUserToUser(response.user!),
      };
    } on supabase.AuthException catch (e) {
      return {'success': false, 'message': e.message, 'user': null};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e', 'user': null};
    }
  }

  // Reset password
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'io.supabase.flutterapptest://reset-callback',
      );
      return {
        'success': true,
        'message': 'Email reset password telah dikirim ke $email',
      };
    } on supabase.AuthException catch (e) {
      return {'success': false, 'message': e.message};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Update password
  Future<Map<String, dynamic>> updatePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(supabase.UserAttributes(password: newPassword));
      return {'success': true, 'message': 'Password berhasil diperbarui'};
    } on supabase.AuthException catch (e) {
      return {'success': false, 'message': e.message};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Update profile (nama, telepon)
  Future<Map<String, dynamic>> updateProfile({
    required String userId,
    String? name,
    String? phoneNumber,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (phoneNumber != null) updates['phone_number'] = phoneNumber;
      if (updates.isEmpty) {
        return {'success': false, 'message': 'Tidak ada perubahan'};
      }
      await _client.from('profiles').update(updates).eq('id', userId);

      // re-fetch
      final user = await _fetchProfile(userId);
      return {
        'success': true,
        'message': 'Profil berhasil diperbarui',
        'user': user,
      };
    } on supabase.AuthException catch (e) {
      return {'success': false, 'message': e.message};
    } catch (e) {
      return {'success': false, 'message': 'Gagal update profil: $e'};
    }
  }

  // Upload avatar -> storage bucket 'avatars/<uid>/avatar.png'
  Future<Map<String, dynamic>> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    String mime = 'image/png',
  }) async {
    try {
      final ext = mime == 'image/jpeg'
          ? 'jpg'
          : mime == 'image/webp'
              ? 'webp'
              : 'png';
      final fileName = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';

      await _client.storage
          .from('avatars')
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: supabase.FileOptions(
              contentType: mime,
              upsert: true,
            ),
          );

      final publicUrl = _client.storage
          .from('avatars')
          .getPublicUrl(fileName);

      await _client
          .from('profiles')
          .update({'avatar_url': publicUrl})
          .eq('id', userId);

      final user = await _fetchProfile(userId);
      return {
        'success': true,
        'message': 'Foto profil diperbarui',
        'user': user,
        'url': publicUrl,
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal upload avatar: $e'};
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // Get all helpdesk/admin users
  Future<List<User>> getHelpdeskUsers() async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .inFilter('role', ['helpdesk', 'admin']);
      return (response as List)
          .map((map) => User.fromMap(map))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Get user by ID
  Future<User?> getUserById(String id) async {
    return _fetchProfile(id);
  }

  // Ensure profile exists for authenticated user
  Future<void> _ensureProfile(supabase.User sUser) async {
    try {
      final existing = await _client
          .from('profiles')
          .select('id')
          .eq('id', sUser.id)
          .maybeSingle();

      if (existing == null) {
        final meta = sUser.userMetadata ?? {};
        await _client.from('profiles').insert({
          'id': sUser.id,
          'name': meta['name'] ?? sUser.email?.split('@').first ?? 'User',
          'email': sUser.email ?? '',
          'username': meta['username'] ?? (sUser.email?.split('@').first ?? ''),
          'role': meta['role'] ?? 'user',
          'phone_number': meta['phone_number'],
          'department': meta['department'],
        });
      }
    } catch (e) {
      // ignore
    }
  }
}