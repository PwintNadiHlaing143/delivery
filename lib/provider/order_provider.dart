// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_riverpod/legacy.dart';
// import 'package:water_delivery/model/delivery_order.dart';
// import 'package:water_delivery/service/api_service.dart';

// class OrdersNotifier extends StateNotifier<AsyncValue<List<DeliveryOrder>>> {
//   final ApiService api;
//   OrdersNotifier(this.api) : super(const AsyncValue.loading()) {
//     loadOrders();
//   }

//   Future<void> loadOrders() async {
//     try {
//       final orders = await api.fetchAssignedOrders();
//       state = AsyncValue.data(orders);
//     } catch (e, st) {
//       state = AsyncValue.error(e, st);
//     }
//   }
// }


// final ordersProvider =
//     StateNotifierProvider<OrdersNotifier, AsyncValue<List<DeliveryOrder>>>(
//   (ref) => OrdersNotifier(ApiService()),
// );

// final completedOrdersProvider = FutureProvider<List<DeliveryOrder>>((ref) async {
//   final api = ApiService();
//   final orders = await api.fetchCompletedOrders();
//   orders.sort((a, b) => a.deliveryDate!.compareTo(b.deliveryDate!)); // sort by delivery date
//   return orders;
// });

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:water_delivery/model/delivery_order.dart';
import 'package:water_delivery/service/api_service.dart';

/// 🚀 Orders Notifier
class OrdersNotifier extends StateNotifier<AsyncValue<List<DeliveryOrder>>> {
  final ApiService api;
  OrdersNotifier(this.api) : super(const AsyncValue.loading()) {
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      final orders = await api.fetchAssignedOrders();
      if (mounted) state = AsyncValue.data(orders);
    } catch (e, st) {
      if (mounted) state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async => loadOrders();
}

/// 🚀 Provider for Orders
final ordersProvider =
    StateNotifierProvider<OrdersNotifier, AsyncValue<List<DeliveryOrder>>>(
  (ref) => OrdersNotifier(ApiService()),
);

 final completedOrdersProvider = FutureProvider<List<DeliveryOrder>>((ref) async {
  final api = ApiService();
  final orders = await api.fetchCompletedOrders();
  orders.sort((a, b) => a.deliveryDate!.compareTo(b.deliveryDate!)); // sort by delivery date
  return orders;
});




