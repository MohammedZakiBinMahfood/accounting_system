import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/base_repository.dart';
import '../../../core/services/result.dart';
import '../models/user_model.dart';

class AuthRepository extends BaseRepository {
  final SupabaseClient _client;

  const AuthRepository(this._client);

  Future<Result<UserModel>> login(String email, String password) async {
    return execute(() async {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      final user = response.user;
      if (user == null || user.email == null) {
        throw Exception('Login failed');
      }
      
      return UserModel(
        id: user.id,
        email: user.email!,
      );
    });
  }

  Future<Result<void>> logout() async {
    return execute(() async {
      await _client.auth.signOut();
    });
  }

  UserModel? getCurrentUser() {
    final user = _client.auth.currentUser;
    if (user != null && user.email != null) {
      return UserModel(id: user.id, email: user.email!);
    }
    return null;
  }
  
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
}
