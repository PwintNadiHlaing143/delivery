import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:water_delivery/model/delivery_model.dart';
import 'package:water_delivery/model/delivery_order.dart';
import 'package:water_delivery/service/secure_storage.dart';

class ApiService {
  static const String baseUrl = "http://192.168.1.32:8000/api";
  final SharedPrefsService storage = SharedPrefsService();

  Future<Map<String, dynamic>> loginStaff(String phone, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/delivery-staff/login"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"staff_phone": phone, "staff_password": password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['token'] != null) {
        await storage.saveToken(data['token']);
        return {
          "success": true,
          "staff": Staff.fromJson(data['staff']),
          "token": data['token'],
        };
      }
    }
    return {"success": false, "message": "Invalid credentials"};
  }

  Future<bool> validateToken() async {
    final token = await storage.getToken();
    if (token == null) return false;

    final response = await http.get(
      Uri.parse("$baseUrl/delivery-staff/profile"),
      headers: {'Authorization': 'Bearer $token'},
    );
    return response.statusCode == 200;
  }

  
  Future<Staff?> getProfile() async {
    final token = await storage.getToken();
    if (token == null) return null;

    final url = Uri.parse("$baseUrl/delivery-staff/profile");
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Staff.fromJson(data);
    } else {
      await storage.deleteToken();
      return null;
    }
  }

  Future<List<DeliveryOrder>> fetchAssignedOrders() async {
    final token =  await storage.getToken();
    if (token == null) throw Exception("Token not found. Please login.");

    final response = await http.get(
      Uri.parse("$baseUrl/delivery-staff/view-orders"),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['data'] as List)
          .map((e) => DeliveryOrder.fromJson(e))
          .toList();
    } else {
      throw Exception("Failed to fetch orders: ${response.statusCode}");
    }
  }
}


