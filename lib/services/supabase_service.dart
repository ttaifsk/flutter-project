import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();
  static final instance = SupabaseService._();

  final _client = Supabase.instance.client;

  // Auth
  Future<void> signUp({required String email, required String password}) async {
    final res = await _client.auth.signUp(email: email, password: password);
    if (res.user == null) {
      throw AuthException('Sign up failed.');
    }
  }

  Future<void> login({required String email, required String password}) async {
    final res = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (res.session == null) {
      throw AuthException('Login failed.');
    }
  }

  Future<void> logout() async => _client.auth.signOut();

  String get userId {
    final user = _client.auth.currentUser;
    if (user == null) throw AuthException('Not authenticated');
    return user.id;
  }

  // Readings CRUD
  Future<void> addReading({
    required String type,
    required double value1,
    double? value2,
    String? note,
  }) async {
    await _client.from('readings').insert({
      'user_id': userId,
      'type': type,
      'value1': value1,
      'value2': value2,
      'note': note,
    });
  }

  Future<List<Map<String, dynamic>>> fetchReadings({required String type}) async {
    if (type == 'all') {
      final res = await _client
          .from('readings')
          .select()
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(res);
    } else {
      final res = await _client
          .from('readings')
          .select()
          .eq('type', type)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(res);
    }
  }

  // ✅ لازم تضيفينها عشان زر الحذف يشتغل
  Future<void> deleteReading(String id) async {
    await _client.from('readings').delete().eq('id', id);
  }
}