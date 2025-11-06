import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_delivery/model/delivery_order.dart';
import 'package:water_delivery/service/api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

// Orders Provider
final ordersProvider = FutureProvider<List<DeliveryOrder>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  return api.fetchAssignedOrders();
});
