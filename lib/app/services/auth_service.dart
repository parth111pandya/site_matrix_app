import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/company_model.dart';
import '../routes/app_routes.dart';

/// Wraps Supabase auth. Exposes current user and role reactively.
///
/// In debug builds a dev-bypass is available via [devSignInAs] — it sets
/// in-memory mock credentials without touching Supabase, so the entire app
/// can be explored without a live backend.
class AuthService extends GetxService {
  final _supabase = Supabase.instance.client;

  final Rx<User?> currentUser = Rx<User?>(null);
  final Rx<UserRole> userRole = Rx<UserRole>(UserRole.fieldRep);

  // ── Dev-bypass state (debug only) ─────────────────────────────────────────
  bool _devLoggedIn = false;
  String? _devUserId;

  Future<AuthService> init() async {
    currentUser.value = _supabase.auth.currentUser;
    if (currentUser.value != null) await _loadRole();

    _supabase.auth.onAuthStateChange.listen((data) async {
      currentUser.value = data.session?.user;
      if (currentUser.value != null) {
        await _loadRole();
      } else {
        userRole.value = UserRole.fieldRep;
      }
    });
    return this;
  }

  // ── Computed getters — dev state takes precedence in debug builds ─────────

  String? get userId => _devLoggedIn ? _devUserId : currentUser.value?.id;
  bool get isLoggedIn => _devLoggedIn || currentUser.value != null;
  bool get isAdmin => userRole.value == UserRole.admin;

  // ── Supabase auth ─────────────────────────────────────────────────────────

  Future<void> signIn({required String email, required String password}) async {
    await _supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    if (_devLoggedIn) {
      _devLoggedIn = false;
      _devUserId = null;
      userRole.value = UserRole.fieldRep;
      currentUser.value = null;
      Get.offAllNamed(AppRoutes.login);
      return;
    }
    await _supabase.auth.signOut();
  }

  // ── Dev bypass (kDebugMode only) ──────────────────────────────────────────

  /// Signs in with a mock identity — no network call, no Supabase required.
  /// Only callable when [kDebugMode] is true (stripped from release builds).
  void devSignInAs(UserRole role) {
    assert(kDebugMode, 'devSignInAs must only be called in debug mode');
    _devLoggedIn = true;
    _devUserId = role == UserRole.admin ? 'dev-admin-001' : 'dev-rep-001';
    userRole.value = role;
    currentUser.value = null; // stays null — we use _devUserId instead
    Get.offAllNamed(AppRoutes.home);
  }

  // ── Private ───────────────────────────────────────────────────────────────

  Future<void> _loadRole() async {
    try {
      final row = await _supabase
          .from('user_profiles')
          .select('role')
          .eq('id', userId!)
          .single();
      userRole.value = UserRole.values.byName(row['role'] as String? ?? 'fieldRep');
    } catch (_) {
      userRole.value = UserRole.fieldRep;
    }
  }
}
