import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:latlong2/latlong.dart';
import 'package:marquee/marquee.dart';
import 'package:water_delivery/delivery_confirmation_dialog.dart' show DeliveryConfirmationDialog, DeliveryConfirmationScreen;
// import 'package:latlong2/latlong.dart';
import 'package:water_delivery/model/delivery_order.dart';
import 'package:water_delivery/provider/order_provider.dart';
import 'package:water_delivery/service/api_service.dart';
//import 'package:latlong2/latlong.dart';

class RoutePage extends ConsumerStatefulWidget {
  const RoutePage({super.key});

  @override
  ConsumerState<RoutePage> createState() => _RoutePageState();
}

class _RoutePageState extends ConsumerState<RoutePage> {
  int? collapsedUserId;

  @override
  void initState() {
    super.initState();

    
    /// ✅ Use post-frame callback (safe after widget is mounted)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(ordersProvider.notifier).refresh();
      }
    });

  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: ordersAsync.when(
          data: (orders) {
            if (orders.isEmpty) {
              return const Center(
                child: Text(
                  "No active delivery routes found.",
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            // ✅ Group orders by user_id
            final groupedOrders = <int, List<DeliveryOrder>>{};
            for (var order in orders) {
              groupedOrders.putIfAbsent(order.userId, () => []).add(order);
            }

            final totalPending = groupedOrders.length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current Routes',
                  style: TextStyle(
                    fontSize: 22,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),

                // ✅ Manual Refresh Button (optional)
                // Align(
                //   alignment: Alignment.centerRight,
                //   child: IconButton(
                //     icon: const Icon(Icons.refresh, color: Colors.white),
                //     onPressed: () {
                //       ref.refresh(ordersProvider.notifier).loadOrders();
                //     },
                //   ),
                // ),

                // ✅ Navigation Container
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DeliveryMapScreen(),
                      ),
                    );
                  },
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.navigation_rounded,
                            color: Colors.green, size: 40),
                        const SizedBox(height: 10),
                        const Text(
                          'Live Route Navigation',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '$totalPending location${totalPending > 1 ? 's' : ''} pending..',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ✅ Grouped Orders
                ...groupedOrders.entries.map((entry) {
                  final userId = entry.key;
                  final userOrders = entry.value;
                  final firstOrder = userOrders.first;
                  final userAddress = firstOrder.address;
                  final township = firstOrder.township;
                  final totalOrders = userOrders.length;
                  final isCollapsed = collapsedUserId == userId;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Marquee text
                      SizedBox(
                        height: 30,
                        width: double.infinity,
                        child: Marquee(
                          text:
                              "$userAddress, $township has $totalOrders order${totalOrders > 1 ? 's' : ''}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Remaining Deliveries',
                            style: TextStyle(
                              fontSize: 22,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                collapsedUserId =
                                    isCollapsed ? null : userId;
                              });
                            },
                            child: Icon(
                              isCollapsed
                                  ? Icons.keyboard_arrow_down
                                  : Icons.keyboard_arrow_up,
                              size: 35,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),
                      Column(
                        children: (isCollapsed
                                ? [userOrders.first]
                                : userOrders)
                            .map(
                              (order) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: DeliveryCard(order: order),
                              ),
                            )
                            .toList(),
                      ),
                      const Divider(color: Colors.grey),
                    ],
                  );
                }),
              ],
            );
          },
          loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white)),
          error: (err, _) => Center(
            child: Text(
              '❌ Error: $err',
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ),
      ),
    );
  }
}



class DeliveryMapScreen extends ConsumerStatefulWidget {
  const DeliveryMapScreen({super.key});

  @override
  ConsumerState<DeliveryMapScreen> createState() => _DeliveryMapScreenState();
}

class _DeliveryMapScreenState extends ConsumerState<DeliveryMapScreen> {
  LatLng? staffLocation;
  Map<int, LatLng> orderLocations = {};
  List<LatLng> routePoints = [];
  bool isLoading = true;

  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionStreamSub;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void dispose() {
    _positionStreamSub?.cancel();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    setState(() => isLoading = true);

    try {
      await _determineStaffLocation();
      await _loadOrders();
      await _buildRoute();
      if (!mounted) return;

      setState(() => isLoading = false);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitAllMarkers();
      });
    } catch (e) {
      _showSnack("Error initializing map: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _determineStaffLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnack("❌ Please enable location services.");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnack("⚠️ Location permission denied.");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showSnack("🚫 Location permission permanently denied.");
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() => staffLocation = LatLng(pos.latitude, pos.longitude));

      // Live location updates
      _positionStreamSub =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 10,
            ),
          ).listen((pos) {
            if (!mounted) return;
            setState(() => staffLocation = LatLng(pos.latitude, pos.longitude));
          });
    } catch (e) {
      debugPrint("❌ Error determining location: $e");
    }
  }

  // Load orders from API
  Future<void> _loadOrders() async {
    final ordersState = ref.read(ordersProvider);

    // Trigger fetch
    await ref.read(ordersProvider.notifier).loadOrders();

    final orders = ref
        .read(ordersProvider)
        .maybeWhen(data: (orders) => orders, orElse: () => []);

    // Geocode each order (convert address to LatLng)
    Map<int, LatLng> tempMap = {};
    for (var order in orders) {
      LatLng? latLng = await _getLatLngFromAddress(order.address);
      if (latLng != null) tempMap[order.orderId] = latLng;
    }

    if (!mounted) return;
    setState(() => orderLocations = tempMap);
  }

  // Use OpenStreetMap Nominatim API
  Future<LatLng?> _getLatLngFromAddress(String address) async {
    try {
      final uri = Uri.https("nominatim.openstreetmap.org", "/search", {
        "q": address,
        "format": "json",
        "limit": "1",
      });

      final res = await http.get(
        uri,
        headers: {'User-Agent': 'FlutterDeliveryApp/1.0'},
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data.isNotEmpty) {
          final lat = double.tryParse(data[0]['lat']);
          final lon = double.tryParse(data[0]['lon']);
          if (lat != null && lon != null) return LatLng(lat, lon);
        }
      }
    } catch (e) {
      debugPrint("Geocode error: $e");
    }
    return null;
  }

  // Build route from staff location -> each order
  Future<void> _buildRoute() async {
    if (staffLocation == null || orderLocations.isEmpty) return;

    List<LatLng> points = [];
    LatLng last = staffLocation!;

    for (var dest in orderLocations.values) {
      final segment = await _fetchRoutePoints(last, dest);
      points.addAll(segment);
      last = dest;
    }

    if (!mounted) return;
    setState(() => routePoints = points);
  }

  // Fetch polyline points from OSRM
  Future<List<LatLng>> _fetchRoutePoints(LatLng start, LatLng end) async {
    try {
      final uri = Uri.parse(
        "https://router.project-osrm.org/route/v1/driving/"
        "${start.longitude},${start.latitude};${end.longitude},${end.latitude}"
        "?overview=full&geometries=geojson",
      );

      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final coords = data['routes'][0]['geometry']['coordinates'] as List;
        return coords
            .map<LatLng>((p) => LatLng(p[1].toDouble(), p[0].toDouble()))
            .toList();
      }
    } catch (e) {
      debugPrint("Route error: $e");
    }
    return [];
  }

  void _fitAllMarkers() {
    if (orderLocations.isEmpty && staffLocation == null) return;

    final points = <LatLng>[];
    if (staffLocation != null) points.add(staffLocation!);
    points.addAll(orderLocations.values);

    final minLat = points
        .map((p) => p.latitude)
        .reduce((a, b) => a < b ? a : b);
    final maxLat = points
        .map((p) => p.latitude)
        .reduce((a, b) => a > b ? a : b);
    final minLng = points
        .map((p) => p.longitude)
        .reduce((a, b) => a < b ? a : b);
    final maxLng = points
        .map((p) => p.longitude)
        .reduce((a, b) => a > b ? a : b);

    final bounds = LatLngBounds(LatLng(minLat, minLng), LatLng(maxLat, maxLng));
    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)),
    );
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Delivery Map"),
        backgroundColor: Colors.teal,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _initializeMap,
        backgroundColor: Colors.teal,
        child: const Icon(Icons.refresh),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: staffLocation ?? LatLng(16.8409, 96.1735),
                initialZoom: 13.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.delivery_app',
                ),
                // Route
                if (routePoints.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: routePoints,
                        color: Colors.blue,
                        strokeWidth: 5,
                      ),
                    ],
                  ),
                // Staff marker
                if (staffLocation != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: staffLocation!,
                        width: 60,
                        height: 60,
                        child: const Icon(
                          Icons.local_shipping,
                          color: Colors.green,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
                // Order markers
                MarkerLayer(
                  markers: orderLocations.entries.map((entry) {
                    final id = entry.key;
                    final latLng = entry.value;
                    final order = ordersState.maybeWhen(
                      data: (orders) =>
                          orders.firstWhere((o) => o.orderId == id),
                      orElse: () => null,
                    );

                    return Marker(
                      point: latLng,
                      width: 80,
                      height: 80,
                      child: GestureDetector(
                        onTap: () {
                          if (order == null) return;
                          showModalBottomSheet(
                            context: context,
                            builder: (_) => Container(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                "Order ID: ${order.orderId}\n"
                                "Address: ${order.address}\n"
                                "Quantity: ${order.quantity}\n"
                                "Total: ${order.totalAmount} MMK",
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          );
                        },
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.redAccent,
                          size: 40,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
    );
  }
}

// OrdersNotifier
class OrdersNotifier extends StateNotifier<AsyncValue<List<DeliveryOrder>>> {
  final ApiService api;
  OrdersNotifier(this.api) : super(const AsyncValue.loading()) {
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      final orders = await api.fetchAssignedOrders();
      state = AsyncValue.data(orders);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

class DeliveryCard extends ConsumerWidget {
  final DeliveryOrder order;

  const DeliveryCard({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order No: ${order.orderId}',
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.yellow[800],
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: Text(
                  'Pending', // or you can use order status
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Address: ${order.address}',
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            'Township: ${order.township}',
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          Text(
            'Phone: ${order.phoneNumber}',
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'Product name: ${order.productName}',
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'Quantity: ${order.quantity}',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          Text(
            'Total Amount: ${order.totalAmount} Ks',
            style: const TextStyle(
              color: Colors.lightGreenAccent,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => DeliveryConfirmationScreen(order: order),
    ),
  );
},

              child: const Text(
                'Submit as Delivered',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

 
}