// class DeliveryOrder {
//   final int orderId;
//   final String address;
//   final String township;
//   final String phoneNumber;
//   final int quantity;
//   final double totalAmount;

//   DeliveryOrder({
//     required this.orderId,
//     required this.address,
//     required this.township,
//     required this.phoneNumber,
//     required this.quantity,
//     required this.totalAmount,
//   });

//   factory DeliveryOrder.fromJson(Map<String, dynamic> json) {
//     final order = json['order'];
//     final user = order['user'];
//     final township = json['township'];

//     return DeliveryOrder(
//       orderId: order['order_id'] ?? 0,
//       address: user['user_address'] ?? 'Unknown Address',
//       township: township['township_name'] ?? 'Unknown Township',
//       phoneNumber: user['phone_number'] ?? 'N/A',
//       quantity: order['order_quantity'] ?? 0,
//       totalAmount: double.tryParse(order['total_amount'].toString()) ?? 0.0,
//     );
//   }
// }
import 'package:latlong2/latlong.dart';

class DeliveryOrder {
  final int orderId;
  final String address;
  final String township;
  final String phoneNumber;
  final int quantity;
  final double totalAmount;
  LatLng? latLng;

  DeliveryOrder({
    required this.orderId,
    required this.address,
    required this.township,
    required this.phoneNumber,
    required this.quantity,
    required this.totalAmount,
    this.latLng,
  });

  factory DeliveryOrder.fromJson(Map<String, dynamic> json) {
    final order = json['order'] ?? json;
    final user = order['user'] ?? {};
    final township = json['township'] ?? {};

    return DeliveryOrder(
      orderId: order['order_id'] ?? 0,
      address: user['user_address'] ?? 'Unknown Address',
      township: township['township_name'] ?? 'Unknown Township',
      phoneNumber: user['phone_number'] ?? 'N/A',
      quantity: order['order_quantity'] ?? 0,
      totalAmount: double.tryParse(order['total_amount']?.toString() ?? "0") ?? 0.0,
    );
  }
}
