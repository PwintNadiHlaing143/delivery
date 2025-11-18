


// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:latlong2/latlong.dart' hide LatLng;

// class DeliveryOrder {
//   final int routeId;
//   final int orderId;
//   final int userId;
//   final String userName;
//   final String address;
//   final String township;
//   final String phoneNumber;
//   final int quantity;
//   final int emptyCollected;
//   final double totalAmount;
//   final double soldPrice;
//   final String productName;
//   final String productImage;
//   final String deliveryStatus;
//   final DateTime? deliveryDate;
//   final String? notes;
//   final double changeReturned;
//   LatLng? latLng;

//   DeliveryOrder({
//     required this.routeId,
//     required this.orderId,
//     required this.userId,
//     required this.userName,
//     required this.address,
//     required this.township,
//     required this.phoneNumber,
//     required this.quantity,
//     required this.emptyCollected,
//     required this.totalAmount,
//     required this.changeReturned,
//     required this.soldPrice,
//     required this.productName,
//     required this.productImage,
//     required this.deliveryStatus,
//     this.deliveryDate,
//     this.notes,
//     this.latLng,
//   });

//   factory DeliveryOrder.fromJson(Map<String, dynamic> json) {
//     final order = json['order'] ?? {};
//     final user = order['user'] ?? {};
//     final product = order['product'] ?? {};
//     final townshipData = json['township'] ?? {};

//     return DeliveryOrder(
//       routeId: json['route_id'] ?? 0,
//       orderId: order['order_id'] ?? 0,
//       userId: user['user_id'] ?? 0,
//       userName: user['user_name'] ?? 'Unknown Customer',
//       address: user['user_address'] ?? 'Unknown Address',
//       township: townshipData['township_name'] ?? 'Unknown Township',
//       phoneNumber: user['phone_number'] ?? 'N/A',
//       quantity: order['order_quantity'] ?? 0,
//       emptyCollected: order['empty_collected'] ?? 0,
//       totalAmount:
//           double.tryParse(order['total_amount']?.toString() ?? '0') ?? 0,
//       changeReturned:
//           double.tryParse(order['change_returned']?.toString() ?? '0') ?? 0,
//       soldPrice: double.tryParse(order['sold_price']?.toString() ?? '0') ?? 0,
//       productName: product['product_name'] ?? 'Unknown Product',
//       productImage: product['image_url'] ?? '',
//       deliveryStatus: json['delivery_status'] ?? 'pending',
//       deliveryDate: json['delivery_date'] != null
//           ? DateTime.tryParse(json['delivery_date'])
//           : null,
//       notes: order['notes'] ?? '',
//     );
//   }
// }


// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:latlong2/latlong.dart' hide LatLng;

// class DeliveryOrder {
//   final int routeId;
//   final int orderId;
//   final int userId;
//   final String userName;
//   final String phoneNumber;
//   final String township;
//   final String address;
//   final int quantity;
//   final int deliveredQuantity;
//   final int remainingQuantity;
//   final int emptyCollected;
//   final double totalAmount;
//   final double cashCollected;
//   final double changeReturned;
//   final String productName;
//   final double soldPrice;
//   final String? productImage; // ✅ added optional image
//   final String deliveryStatus;
//   final DateTime? deliveryDate;
//   final String? notes;
//   LatLng? latLng;

//   DeliveryOrder({
//     required this.routeId,
//     required this.orderId,
//     required this.userId,
//     required this.userName,
//     required this.phoneNumber,
//     required this.township,
//     required this.address,
//     required this.quantity,
//     required this.deliveredQuantity,
//     required this.remainingQuantity,
//     required this.emptyCollected,
//     required this.totalAmount,
//     required this.cashCollected,
//     required this.changeReturned,
//     required this.productName,
//     required this.soldPrice,
//     required this.deliveryStatus,
//     this.deliveryDate,
//     this.notes,
//     this.productImage,
//     this.latLng,
//   });

//   factory DeliveryOrder.fromJson(Map<String, dynamic> json) {
//     final order = json['order_info'] ?? {};
//     final customer = json['customer_info'] ?? {};
//     final product = json['product_info'] ?? {};

//     return DeliveryOrder(
//       routeId: json['route_id'] ?? 0,
//       orderId: order['order_id'] ?? 0,
//       userId: customer['user_id'] ?? 0,
//       userName: customer['user_name'] ?? 'Unknown Customer',
//       phoneNumber: customer['phone_number'] ?? 'N/A',
//       township: json['township_name'] ?? 'Unknown Township',
//       address: customer['address'] ?? 'No Address',
//       quantity: order['order_quantity'] ?? 0,
//       deliveredQuantity: order['delivered_quantity'] ?? 0,
//       remainingQuantity: order['remaining_quantity'] ?? 0,
//       emptyCollected: order['empty_collected'] ?? 0,
//       totalAmount:
//           double.tryParse(order['total_amount']?.toString() ?? '0') ?? 0,
//       cashCollected:
//           double.tryParse(order['cash_collected']?.toString() ?? '0') ?? 0,
//       changeReturned:
//           double.tryParse(order['change_returned']?.toString() ?? '0') ?? 0,
//       productName: product['product_name'] ?? 'Unknown Product',
//       soldPrice:
//           double.tryParse(product['unit_price']?.toString() ?? '0') ?? 0,
//       productImage: product['product_image'] ?? product['image_url'] ?? '',
//       deliveryStatus: json['delivery_status'] ?? 'pending',
//       deliveryDate: json['delivery_date'] != null
//           ? DateTime.tryParse(json['delivery_date'])
//           : null,
//       notes: order['notes'] ?? '',
//     );
//   }
// }


import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latlong2/latlong.dart' hide LatLng;

class DeliveryOrder {
  final int routeId;
  final int orderId;
  final int userId;
  final String userName;
  final String phoneNumber;
  final String township;
  final String address;
  final int quantity;
  final int deliveredQuantity;
  final int remainingQuantity;
  final int emptyCollected;
  final double totalAmount;
  final double cashCollected;
  final double changeReturned;
  final double changeReturn;
  final String productName;
  final double soldPrice;
  final String? productImage;
  final String deliveryStatus;
  final DateTime? deliveryDate;
  final String? notes;
  final int? productId;
  final int? townshipId;
  LatLng? latLng;

  DeliveryOrder({
    required this.routeId,
    required this.orderId,
    required this.userId,
    required this.userName,
    required this.phoneNumber,
    required this.townshipId,
    required this.township,
    required this.address,
    required this.quantity,
    required this.deliveredQuantity,
    required this.remainingQuantity,
    required this.emptyCollected,
    required this.totalAmount,
    required this.cashCollected,
    required this.changeReturned,
    required this.changeReturn,
    required this.productName,
    required this.soldPrice,
    required this.deliveryStatus,
    this.deliveryDate,
    this.notes,
    this.productImage,
    this.productId,
    this.latLng,
  });

  factory DeliveryOrder.fromJson(Map<String, dynamic> json) {
    // Check API structure type
    final bool isHistory = json.containsKey('order_info');

    // ====== NEW API STRUCTURE (view-completed-orders) ======
    if (isHistory) {
      final order = json['order_info'] ?? {};
      final customer = json['customer_info'] ?? {};
      final product = json['product_info'] ?? {};

      return DeliveryOrder(
        routeId: json['route_id'] ?? 0,
        orderId: order['order_id'] ?? 0,
        userId: customer['user_id'] ?? 0,
        townshipId: customer['township_id'] ?? 0,
        userName: customer['user_name'] ?? 'Unknown Customer',
         changeReturned:
          double.tryParse(customer['change_return']?.toString() ?? '0') ?? 0,
        phoneNumber: customer['phone_number'] ?? 'N/A',
        township: json['township_name'] ?? 'Unknown Township',
        address: customer['address'] ?? 'No Address',
        quantity: order['order_quantity'] ?? 0,
        deliveredQuantity: order['delivered_bottles'] ?? 0,
        remainingQuantity: order['remaining_bottles'] ?? 0,
        emptyCollected: order['empty_collected'] ?? 0,
        totalAmount:
            double.tryParse(order['total_amount']?.toString() ?? '0') ?? 0,
        cashCollected:
            double.tryParse(order['cash_collected']?.toString() ?? '0') ?? 0,
        changeReturn:
            double.tryParse(order['change_returned']?.toString() ?? '0') ?? 0, // for one product
        productName: product['product_name'] ?? 'Unknown Product',
        soldPrice:
            double.tryParse(product['unit_price']?.toString() ?? '0') ?? 0,
        productImage: product['image_url'] ?? '',
        productId: product["product_id"] ?? 0,
        deliveryStatus: json['delivery_status'] ?? 'pending',
        deliveryDate: json['delivery_date'] != null
            ? DateTime.tryParse(json['delivery_date'])
            : null,
        notes: order['notes'] ?? '',
      );
    }

    // ====== OLD API STRUCTURE (view-orders) ======
    final order = json['order'] ?? {};
    final user = order['user'] ?? {};
    final product = order['product'] ?? {};
    final townshipData = json['township'] ?? {};

    return DeliveryOrder(
      routeId: json['route_id'] ?? 0,
      orderId: order['order_id'] ?? 0,
      userId: user['user_id'] ?? 0,
      townshipId: user['township_id'] ?? 0,
      userName: user['user_name'] ?? 'Unknown Customer',
      phoneNumber: user['phone_number'] ?? 'N/A',
      township: townshipData['township_name'] ?? 'Unknown Township',
      address: user['user_address'] ?? 'No Address',
      changeReturned:
          double.tryParse(user['change_return']?.toString() ?? '0') ?? 0,
      quantity: order['order_quantity'] ?? 0,
      deliveredQuantity: order['delivered_bottles'] ?? 0,
      remainingQuantity: order['remaining_bottles'] ?? 0,
      emptyCollected: order['empty_collected'] ?? 0,
      totalAmount:
          double.tryParse(order['total_amount']?.toString() ?? '0') ?? 0,
      cashCollected:
          double.tryParse(order['cash_collected']?.toString() ?? '0') ?? 0,
      changeReturn:
            double.tryParse(order['change_returned']?.toString() ?? '0') ?? 0, // for one product
      productName: product['product_name'] ?? 'Unknown Product',
      soldPrice: double.tryParse(order['sold_price']?.toString() ?? '0') ?? 0,
      productImage: product['image_url'] ?? '',
      productId: product["product_id"] ?? 0,
      deliveryStatus: json['delivery_status'] ?? 'pending',
      deliveryDate: json['delivery_date'] != null
          ? DateTime.tryParse(json['delivery_date'])
          : null,
      notes: order['notes'] ?? '',
    );
  }
}








