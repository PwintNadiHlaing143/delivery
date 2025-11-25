import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import 'package:water_delivery/history_detail_screen.dart';
import 'package:water_delivery/model/delivery_order.dart';
import 'package:water_delivery/service/api_service.dart';

// ✅ Provider for completed orders (with pagination)
final completedOrdersNotifier =
    StateNotifierProvider<
      CompletedOrdersNotifier,
      AsyncValue<List<DeliveryOrder>>
    >((ref) => CompletedOrdersNotifier(ApiService()));

class CompletedOrdersNotifier
    extends StateNotifier<AsyncValue<List<DeliveryOrder>>> {
  final ApiService api;
  int currentPage = 1;
  int lastPage = 1;
  bool isLoadingMore = false;
  List<DeliveryOrder> allOrders = [];

  CompletedOrdersNotifier(this.api) : super(const AsyncValue.loading()) {
    loadOrders();
  }

  /// ✅ Load orders (supports pagination)
  Future<void> loadOrders({bool loadMore = false}) async {
    if (isLoadingMore) return;
    if (loadMore && currentPage >= lastPage) return;

    try {
      if (loadMore) {
        isLoadingMore = true;
        currentPage++;
      } else {
        // First load or refresh
        state = const AsyncValue.loading();
        currentPage = 1;
        allOrders.clear();
      }

      final response = await api.fetchCompletedOrders(page: currentPage);

      // ✅ Pagination control (parse from API or set manually)
      lastPage = 2; // Example, ideally parse from response

      allOrders.addAll(response);
      state = AsyncValue.data([...allOrders]);
      isLoadingMore = false;
    } catch (e, st) {
      isLoadingMore = false;
      state = AsyncValue.error(e, st);
    }
  }

  /// ✅ Force refresh (called when user revisits the screen)
  Future<void> refresh() async {
    await loadOrders(loadMore: false);
  }
}

// ✅ Delivery History Screen (Auto-refresh)
class DeliveryHistoryScreen extends ConsumerStatefulWidget {
  const DeliveryHistoryScreen({super.key});

  @override
  ConsumerState<DeliveryHistoryScreen> createState() =>
      _DeliveryHistoryScreenState();
}

class _DeliveryHistoryScreenState extends ConsumerState<DeliveryHistoryScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Auto refresh when first opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(completedOrdersNotifier.notifier).refresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Auto refresh when coming back from background
    if (state == AppLifecycleState.resumed) {
      ref.read(completedOrdersNotifier.notifier).refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(completedOrdersNotifier);

    return DefaultTabController(
      length: 1,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text('Delivery History'),
        ),
        body: ordersAsync.when(
          data: (orders) {
            final deliveredOrders = orders
                .where(
                  (o) => o.deliveryStatus.trim().toLowerCase() == 'completed',
                )
                .toList();

            return TabBarView(
              children: [
                _PaginatedOrderList(
                  orders: deliveredOrders,
                  statusLabel: "Delivered",
                ),
              ],
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: Color(0xFF18A06A)),
          ),
          error: (error, _) => Center(
            child: Text(
              "❌ Error: $error",
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ),
      ),
    );
  }
}

// ✅ Paginated order list
class _PaginatedOrderList extends ConsumerStatefulWidget {
  final List<DeliveryOrder> orders;
  final String statusLabel;

  const _PaginatedOrderList({required this.orders, required this.statusLabel});

  @override
  ConsumerState<_PaginatedOrderList> createState() =>
      _PaginatedOrderListState();
}

class _PaginatedOrderListState extends ConsumerState<_PaginatedOrderList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final notifier = ref.read(completedOrdersNotifier.notifier);
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      notifier.loadOrders(loadMore: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.orders.isEmpty) {
      return Center(
        child: Text(
          'No ${widget.statusLabel} orders found',
          style: const TextStyle(color: Colors.white70),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16.0),
      itemCount: widget.orders.length + 1,
      itemBuilder: (context, index) {
        final notifier = ref.read(completedOrdersNotifier.notifier);

        if (index == widget.orders.length) {
          return notifier.isLoadingMore
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF18A06A)),
                  ),
                )
              : const SizedBox.shrink();
        }

        final order = widget.orders[index];
        final deliveryDate = order.deliveryDate != null
            ? "${order.deliveryDate!.toLocal()}".split(' ')[0]
            : "N/A";

        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DeliveryDetailScreen(order: order),
              ),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color.fromARGB(255, 195, 194, 194),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Order No: ${order.orderId}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              order.deliveryStatus.trim().toLowerCase() ==
                                  'completed'
                              ? const Color(0xFF18A06A)
                              : Colors.orangeAccent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          order.deliveryStatus.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    order.address,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const Divider(height: 20, color: Colors.white10),
                  _buildRow("Delivered Date: ", deliveryDate),
                  _buildRow("Empty Bottles: ", "${order.emptyCollected}"),
                  _buildRow(
                    "Change Returned: ",
                    "${order.changeReturn.toString()} MMK",
                  ),
                  _buildRow(
                    "Total Amount: ",
                    "${(order.soldPrice * order.deliveredQuantity).toStringAsFixed(2)} MMK",
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(color: Color(0xFF18A06A))),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
