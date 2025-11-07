import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
// import 'package:latlong2/latlong.dart';
import 'package:water_delivery/model/delivery_order.dart';
import 'package:water_delivery/provider/order_provider.dart';
import 'package:water_delivery/service/api_service.dart';
//import 'package:latlong2/latlong.dart';

class RoutePage extends ConsumerWidget {
  const RoutePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Delivery Routes')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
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
                  children: const [
                    Icon(
                      Icons.navigation_rounded,
                      color: Colors.green,
                      size: 40,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Live Route Navigation',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '3 locations pending.',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(radius: 4, backgroundColor: Colors.red),
                        SizedBox(width: 5),
                        CircleAvatar(radius: 4, backgroundColor: Colors.red),
                        SizedBox(width: 5),
                        CircleAvatar(radius: 4, backgroundColor: Colors.red),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Remaining Deliveries',
              style: TextStyle(
                fontSize: 22,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 15),
            ordersAsync.when(
              data: (orders) {
                if (orders.isEmpty) {
                  return const Center(
                    child: Text(
                      'No orders assigned yet',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: orders
                      .map(
                        (order) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: DeliveryCard(order: order),
                        ),
                      )
                      .toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text(
                  '❌ Error: $err',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DeliveryMapScreen extends StatefulWidget {
  const DeliveryMapScreen({super.key});

  @override
  State<DeliveryMapScreen> createState() => _DeliveryMapScreenState();
}

class _DeliveryMapScreenState extends State<DeliveryMapScreen> {
  LatLng? staffLocation;
  List<DeliveryOrder> assignedOrders = [];
  Map<int, LatLng> orderLocations = {};
  List<LatLng> routePoints = [];
  bool isLoading = true;

  final MapController _mapController = MapController();
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      await _fetchOrders();
      await _determineStaffLocation();
      await _geocodeOrders();
      await _buildRoute();

      setState(() => isLoading = false);

      // Move map to staff location or first order
      final center = staffLocation ?? orderLocations.values.firstOrNull;
      if (center != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _mapController.move(center, 14.0);
        });
      }
    } catch (e) {
      _showSnack("Error initializing map: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchOrders() async {
    try {
      assignedOrders = await apiService.fetchAssignedOrders();
    } catch (e) {
      debugPrint("Fetch orders error: $e");
      _showSnack("Failed to fetch orders");
    }
  }

  Future<void> _determineStaffLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnack("Enable location services");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    staffLocation = LatLng(pos.latitude, pos.longitude);

    // Live updates
    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((Position pos) {
      setState(() {
        staffLocation = LatLng(pos.latitude, pos.longitude);
        _buildRoute(); // update route live
      });
    });
  }

  Future<void> _geocodeOrders() async {
    for (var order in assignedOrders) {
      final address = "${order.address}, ${order.township}, Yangon, Myanmar";
      final latLng = await _getLatLngFromAddress(address);
      if (latLng != null) {
        order.latLng = latLng;
        orderLocations[order.orderId] = latLng;
      }
    }

    assignedOrders = assignedOrders
        .where((o) => orderLocations.containsKey(o.orderId))
        .toList();
  }

  Future<LatLng?> _getLatLngFromAddress(String address) async {
    final uri = Uri.parse(
      "https://nominatim.openstreetmap.org/search?q=$address&format=json&limit=1",
    );
    try {
      final res = await http.get(uri, headers: {'User-Agent': 'FlutterApp'});
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data.isNotEmpty) {
          return LatLng(
            double.parse(data[0]['lat']),
            double.parse(data[0]['lon']),
          );
        }
      }
    } catch (e) {
      debugPrint("Geocode error: $e");
    }
    return null;
  }

  Future<void> _buildRoute() async {
    if (staffLocation == null || assignedOrders.isEmpty) return;
    List<LatLng> points = [];
    LatLng last = staffLocation!;

    for (var order in assignedOrders) {
      final dest = order.latLng!;
      final segment = await _fetchRoutePoints(last, dest);
      points.addAll(segment);
      last = dest;
    }

    setState(() => routePoints = points);
  }

  Future<List<LatLng>> _fetchRoutePoints(LatLng start, LatLng end) async {
    final uri = Uri.parse(
      "https://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=geojson",
    );
    try {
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

  void _showSnack(String msg) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Delivery Map")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: staffLocation ?? LatLng(16.8409, 96.1735),
                initialZoom: 14,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.delivery_app',
                ),
                // Route polyline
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
                  markers: assignedOrders
                      .map((order) {
                        final latLng = order.latLng;
                        if (latLng == null) return null;
                        return Marker(
                          point: latLng,
                          width: 80,
                          height: 80,
                          child: GestureDetector(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                builder: (_) => Container(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "🏠 ${order.address}",
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text("📞 ${order.phoneNumber}"),
                                      Text("📍 ${order.township}"),
                                      Text("📦 Quantity: ${order.quantity}"),
                                      Text(
                                        "💰 ${order.totalAmount.toStringAsFixed(2)} Ks",
                                      ),
                                    ],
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
                      })
                      .whereType<Marker>()
                      .toList(),
                ),
              ],
            ),
    );
  }
}

/// Extension for safe firstOrNull
extension IterableExtensions<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}

class DeliveryCard extends StatelessWidget {
  final DeliveryOrder order;

  const DeliveryCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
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
                _showDialog(context);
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

  void _showDialog(BuildContext context) {
    final TextEditingController cashController = TextEditingController();
    final TextEditingController changeController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        int bottles = 0; // Local value for stepper

        void _increment() {
          if (bottles < 100) bottles++;
        }

        void _decrement() {
          if (bottles > 0) bottles--;
        }

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E2C),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: const Text(
                "Finalize Delivery: Order O1001",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.greenAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Return Bottles Collected",
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 5),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C2C3C),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        
                        children: [
                          // Number display
                          Container(
                            width: double.infinity,
                            alignment: Alignment.center,
                            child: Center(
                              child: Text(
                                bottles.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 100),

                          // Column for + and - buttons
                          Column(
                           
                            children: [
                              // Increment button
                              InkWell(
                                onTap: () => setState(_increment),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  child: const Icon(
                                    Icons.add,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              // Decrement button
                              InkWell(
                                onTap: () => setState(_decrement),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  child: const Icon(
                                    Icons.remove,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),
                    const Text(
                      "Cash Collect (MMK)",
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 5),

                    // Cash collect field
                    TextField(
                      controller: cashController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: "0.00",
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: const Color(0xFF2C2C3C),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: const TextStyle(color: Colors.white),
                    ),

                    const SizedBox(height: 15),
                    const Text(
                      "Change Returned Amount (MMK)",
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 5),

                    // Change returned field
                    TextField(
                      controller: changeController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: "0.00",
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: const Color(0xFF2C2C3C),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: const TextStyle(color: Colors.white),
                    ),

                    const SizedBox(height: 12),
                    const Text(
                      "Please ensure all required fields are accurate before submission.",
                      style: TextStyle(color: Colors.redAccent, fontSize: 12),
                    ),
                  ],
                ),
              ),
              actionsPadding: const EdgeInsets.only(right: 12, bottom: 8),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color(0xFF2C2C3C),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    String cash = cashController.text;
                    String change = changeController.text;

                    debugPrint(
                      "Bottles: $bottles, Cash: $cash, Change: $change",
                    );

                    // TODO: Add confirm delivery logic here
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: const Text("Confirm Delivery"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
