import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:water_delivery/model/delivery_model.dart';
import 'package:water_delivery/model/delivery_order.dart';
import 'package:water_delivery/service/api_service.dart';
import 'package:water_delivery/service/share_pre.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final loginProvider =
    StateNotifierProvider<LoginNotifier, AsyncValue<Staff?>>((ref) {
  return LoginNotifier(ref.watch(apiServiceProvider));
});

final authCheckProvider = FutureProvider<bool>((ref) async {
  return ref.watch(apiServiceProvider).validateToken();
});

final profileProvider = FutureProvider<Staff?>((ref) async {
  return ref.watch(apiServiceProvider).getProfile();
});

// final ordersProvider = FutureProvider<List<DeliveryOrder>>((ref) async {
//   return ref.watch(apiServiceProvider).fetchAssignedOrders();
// });

class LoginNotifier extends StateNotifier<AsyncValue<Staff?>> {
  final ApiService api;
  LoginNotifier(this.api) : super(const AsyncData(null));

  Future<void> login(String phone, String password) async {
    state = const AsyncLoading();
    try {
      final result = await api.loginStaff(phone, password);
      if (result['success'] == true) {
        state = AsyncData(result['staff']);
      } else {
        state = AsyncError(result['message'], StackTrace.current);
      }
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }
}

// ✅ Replace SecureStorage with SharedPrefs
final authProvider = FutureProvider<bool>((ref) async {
  final storage = SharedPrefsService();
  final token = await storage.getToken();
  return token != null && token.isNotEmpty;
});

final authNotifierProvider = ChangeNotifierProvider<AuthNotifier>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  AuthNotifier() {
    _checkToken();
  }

  Future<void> _checkToken() async {
    final token = await SharedPrefsService().getToken();
    _isLoggedIn = token != null && token.isNotEmpty;
    notifyListeners();
  }

  Future<void> login(String token) async {
    await SharedPrefsService().saveToken(token);
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await SharedPrefsService().deleteToken();
    _isLoggedIn = false;
    notifyListeners();
  }
}
