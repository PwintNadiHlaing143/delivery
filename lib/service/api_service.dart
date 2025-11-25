import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:water_delivery/model/delivery_model.dart';
import 'package:water_delivery/model/delivery_order.dart';
import 'package:water_delivery/service/share_pre.dart';

class ApiService {
  static const String baseUrl = "http://192.168.1.16:8000/api";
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

    final response = await http.get(
      Uri.parse("$baseUrl/delivery-staff/profile"),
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

  /// Fetch assigned orders
  Future<List<DeliveryOrder>> fetchAssignedOrders() async {
    final token = await storage.getToken();
    if (token == null) throw Exception("Token not found");

    final response = await http.get(
      Uri.parse("$baseUrl/delivery-staff/view-orders"),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (jsonResponse['success'] == true) {
        final List<dynamic> routesData = jsonResponse['data'];

        List<DeliveryOrder> allOrders = [];

        // Iterate through each route
        for (var routeJson in routesData) {
          final orders = DeliveryOrder.listFromRoute(routeJson);
          allOrders.addAll(orders);
        }

        return allOrders;
      } else {
        throw Exception(jsonResponse['message'] ?? "Unknown error");
      }
    } else {
      throw Exception("Failed to fetch orders: ${response.statusCode}");
    }
  }

  Future<bool> confirmDelivery({
    required int routeId,
    required int orderId,
    required int deliveredBottles,
    required int emptyCollected,
    required double cashCollected,
    required double changeReturned,
    required int remainingBottle,
  }) async {
    final token = await storage.getToken();
    if (token == null) throw Exception("Token not found");

    final url = Uri.parse(
      "$baseUrl/delivery-staff/update-order-status/$routeId/$orderId",
    );

    final body = {
      "delivery_status": "completed",
      "delivered_bottles": deliveredBottles,
      "cash_collected": cashCollected,
      "empty_collected": emptyCollected,
      "change_returned": changeReturned,
      "remaining_bottles": remainingBottle,
    };

    print("🔹 Sending POST → $url");
    print("🔹 Headers: Bearer $token");
    print("🔹 Body: $body");
    print("change_returned: $changeReturned");
    print("delivered_bottles: $deliveredBottles");
    print("empty_collected: $emptyCollected");
    print("cash_colllected: $cashCollected");
    print("remainingBottles$remainingBottle");
    final response = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    print("🔸 Status: ${response.statusCode}");
    print("🔸 Response: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["success"] == true;
    }
    return false;
  }

  Future<List<DeliveryOrder>> fetchCompletedOrders({int page = 1}) async {
    final token = await storage.getToken();
    if (token == null) throw Exception("Token not found");

    final response = await http.get(
      Uri.parse("$baseUrl/delivery-staff/view-completed-orders?page=$page"),
      headers: {'Authorization': 'Bearer $token'},
    );

    print("🔹 Fetch Completed Orders Status: ${response.statusCode}");
    print("🔹 Response: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['data'] is List) {
        return (data['data'] as List).map((route) {
          final township = route['township'] ?? {};

          return DeliveryOrder(
            routeId: route['route_id'] ?? 0,
            orderId: route['route_id'] ?? 0, // fallback if orderId not present
            userId: 0,
            userName: '', // no user info in response
            phoneNumber: '',
            township: township['township_name'] ?? 'unknown',
            address: '', // no address info
            quantity: 0,
            deliveredQuantity:
                0, // if you have delivered bottles in route, replace here
            remainingQuantity: 0,
            emptyCollected: route['empty_collected'] ?? 0,
            totalAmount:
                double.tryParse(route['total_amount']?.toString() ?? '0') ?? 0,
            cashCollected:
                double.tryParse(route['cash_collected']?.toString() ?? '0') ??
                0,
            changeReturned:
                double.tryParse(route['change_returned']?.toString() ?? '0') ??
                0,
            changeReturn:
                double.tryParse(route['change_return']?.toString() ?? '0') ?? 0,
            productName: '', // no product info
            soldPrice:
                double.tryParse(route['sold_price']?.toString() ?? '0') ?? 0,
            productImage: null,
            productId: null,
            deliveryStatus: route['delivery_status'] ?? 'completed',
            deliveryDate: route['delivery_date'] != null
                ? DateTime.tryParse(route['delivery_date'])
                : null,
            notes: '',
            townshipId: route['township_id'],
          );
        }).toList();
      } else {
        throw Exception("Unexpected API structure");
      }
    } else {
      throw Exception("Failed to fetch completed orders");
    }
  }

  Future<bool> reorder({
    required int userId,
    required int productId,
    required int orderQuantity,
    required String deliveryDate,
    required int townshipId,
    required double soldPrice,
    String? notes,
  }) async {
    final token = await storage.getToken();
    final url = Uri.parse("$baseUrl/delivery-staff/reorder");
    final body = jsonEncode({
      "user_id": userId,
      "product_id": productId,
      "order_quantity": orderQuantity,
      "delivery_date": deliveryDate,
      "township_id": townshipId,
      "notes": notes ?? "",
    });
    print("userId is $userId");
    print("productId is $productId");
    print("Order quantity is $orderQuantity");
    print("township Id is $townshipId");

    try {
      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print("Reorder failed: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Reorder exception: $e");
      return false;
    }
  }
}
