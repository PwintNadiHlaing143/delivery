import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:water_delivery/model/delivery_model.dart';
import 'package:water_delivery/model/delivery_order.dart';
import 'package:water_delivery/service/secure_storage.dart';
class ApiService {
  static const String baseUrl = "http://192.168.1.5:8000/api";
  final SecureStorageService storage = SecureStorageService();

  Future<Map<String, dynamic>> loginStaff(String phone, String password) async {
    final url = Uri.parse("$baseUrl/delivery-staff/login");

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "staff_phone": phone,
        "staff_password": password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data.containsKey('token')) {
        await storage.saveToken(data['token']); 
        return {
          "success": true,
          "staff": Staff.fromJson(data['staff']),
          "token": data['token'],
        };
      } else {
        return {"success": false, "message": "Token missing"};
      }
    } else {
      return {"success": false, "message": "Login failed"};
    }
  }

  // 🔹 Fetch Assigned Orders
  Future<List<DeliveryOrder>> fetchAssignedOrders() async {
    final token = await storage.getToken();
    if (token == null) throw Exception("Token not found");

    final url = Uri.parse("$baseUrl/delivery-staff/view-orders");

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> ordersJson = data['data'];
        return ordersJson.map((e) => DeliveryOrder.fromJson(e)).toList();
      } else {
        throw Exception("No orders found");
      }
    } else {
      throw Exception("Failed to load orders (${response.statusCode})");
    }
  }
}



