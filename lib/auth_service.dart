import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Kumuha ng kasalukuyang session o user account
  User? get currentUser => _supabase.auth.currentUser;

  /// ==========================================
  /// 1. ADMINISTRATOR REGISTRATION (Sign Up)
  /// ==========================================
  /// Nagrerehistro ng bagong email/password sa Supabase Auth,
  /// at nag-iiwan ng karagdagang impormasyon sa `profiles` table.
  Future<String?> registerAdmin({
    required String fullName,
    required String adminId,
    required String email,
    required String password,
  }) async {
    try {
      // Isagawa ang sign-up sa Supabase Authentication
      final AuthResponse response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      final User? user = response.user;

      if (user != null) {
        // Matagumpay ang account creation! 
        // Ngayon, i-insert natin ang karagdagang detalye sa public.profiles table.
        await _supabase.from('profiles').insert({
          'id': user.id, // Ikinakabit ang profile gamit ang UUID mula sa Auth
          'full_name': fullName,
          'admin_id': adminId,
          'email': email,
        });
        return null; // Ibig sabihin walang error at tagumpay ang registration!
      } else {
        return 'Registration failed. Please try again.';
      }
    } on AuthException catch (e) {
      // Mga error na galing mismo sa Supabase Authentication (e.g. Email already registered)
      return e.message;
    } on PostgrestException catch (e) {
      // Mga error na galing sa database inserting (e.g. Unique constraint violation sa admin_id)
      if (e.message.contains('unique_profiles_admin_id') || e.message.contains('profiles_admin_id_key')) {
        return 'The Admin ID you selected is already taken. Please choose another one.';
      }
      return 'Database error: ${e.message}';
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }

  /// ==========================================
  /// 2. ADMINISTRATOR SIGN IN (Login)
  /// ==========================================
  Future<String?> loginAdmin({
    required String email,
    required String password,
  }) async {
    try {
      await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return null; // Matagumpay ang login!
    } on AuthException catch (e) {
      // Madalas na dahilan: "Invalid login credentials" o "Email not confirmed"
      return e.message;
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }

  /// ==========================================
  /// 3. PASSWORD RESET REQUEST
  /// ==========================================
  /// Nagpapadala ng reset link sa email ng admin para makapagpalit ng password.
  Future<String?> resetPassword({required String email}) async {
    try {
      await _supabase.auth.resetPasswordForEmail(
        email,
        // redirectTo: 'io.supabase.flutter://reset-callback', // Maaari mong palitan ito base sa iyong deep link configuration
      );
      return null; // Tagumpay na naipadala ang email reset link!
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }

  /// ==========================================
  /// 4. SIGN OUT / LOGOUT
  /// ==========================================
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}