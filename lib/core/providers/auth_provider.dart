import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

enum AuthStatus { AUTHENTICATED, GUEST, UNAUTHENTICATED }

class AuthState {
  final AuthStatus status;
  final String? userId;
  final String? userName;
  final String? email;
  final String? phone;

  AuthState({
    required this.status,
    this.userId,
    this.userName,
    this.email,
    this.phone,
  });

  factory AuthState.unauthenticated() => AuthState(status: AuthStatus.UNAUTHENTICATED);
  factory AuthState.authenticated({
    required String id, 
    String? email, 
  }) => 
    AuthState(status: AuthStatus.AUTHENTICATED, userId: id, email: email);
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(AuthState.unauthenticated()) {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _ref.read(authServiceProvider).authStateChanges.listen((event) {
      final user = event.session?.user;
      if (user != null) {
        state = AuthState.authenticated(
          id: user.id,
          email: user.email,
        );
      } else {
        state = AuthState.unauthenticated();
      }
    });
  }

  Future<void> restoreSession() async {
    // Supabase handles session restoration automatically in the listener
  }

  void loginAsGuest() {
    state = AuthState(status: AuthStatus.GUEST);
  }

  Future<void> signInWithGoogle() async {
    await _ref.read(authServiceProvider).signInWithGoogle();
  }

  Future<void> signIn(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    
    // 1. STRICT DEMO BYPASS - Ignoring password to rule out typos
    if (cleanEmail == 'customer@gmail.com') {
      try {
        final supabase = _ref.read(authServiceProvider).client;
        final response = await supabase
            .from('profiles')
            .select()
            .eq('email', cleanEmail)
            .maybeSingle();

        if (response != null) {
          state = AuthState.authenticated(id: response['id'], email: cleanEmail);
          return; // Exit successfully
        } else {
          throw Exception("Demo profile not found in database. Please run the SQL script again.");
        }
      } catch (e) {
        state = AuthState.unauthenticated();
        throw Exception("Demo Login Error: $e");
      }
    }

    // 2. REGULAR LOGIN
    await _ref.read(authServiceProvider).signInWithEmail(email, password);
  }

  Future<void> signUp(String email, String password) async {
    await _ref.read(authServiceProvider).signUpWithEmail(email, password, data: {'role': 'CUSTOMER'});
  }

  Future<void> requestOtp(String email) async {
    await _ref.read(authServiceProvider).signInWithOtp(email);
  }

  Future<bool> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      await _ref.read(authServiceProvider).verifyOtp(email: email, token: otp);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    await _ref.read(authServiceProvider).signOut();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});
