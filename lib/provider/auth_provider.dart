import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:water_delivery/model/delivery_model.dart';
import 'package:water_delivery/model/delivery_order.dart';
import 'package:water_delivery/service/api_service.dart';
import 'package:water_delivery/service/secure_storage.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final loginProvider =
    StateNotifierProvider<LoginNotifier, AsyncValue<Staff?>>((ref) {
  final api = ref.watch(apiServiceProvider);
  return LoginNotifier(api);
});

final authProvider = FutureProvider<bool>((ref) async {
  final storage = SecureStorageService();
  final token = await storage.getToken();
  return token != null && token.isNotEmpty;
});

class LoginNotifier extends StateNotifier<AsyncValue<Staff?>> {
  final ApiService apiService;
  LoginNotifier(this.apiService) : super(const AsyncData(null));

  Future<void> login(String phone, String password) async {
    state = const AsyncLoading();
    try {
      final result = await apiService.loginStaff(phone, password);
      if (result['success'] == true) {
        state = AsyncData(result['staff']);
      } else {
        state = AsyncError(result['message'], StackTrace.current);
      }
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }
 
// Orders Provider
final ordersProvider = FutureProvider<List<DeliveryOrder>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  return api.fetchAssignedOrders();
});

}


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
    final token = await SecureStorageService().getToken();
    _isLoggedIn = token != null && token.isNotEmpty;
    notifyListeners();
  }

  Future<void> login(String token) async {
    await SecureStorageService().saveToken(token);
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await SecureStorageService().deleteToken();
    _isLoggedIn = false;
    notifyListeners();
  }
}

