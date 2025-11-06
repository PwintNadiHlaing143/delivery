import 'package:flutter/material.dart';

class DeliveryHistoryScreen extends StatelessWidget {
  const DeliveryHistoryScreen({super.key});

  final List<Map<String, String>> orders = const [
    {
      'orderNo': '01001',
      'address': '45 Bo Gyoke Road, Yangon',
      'time': '08:15 PM on 11/4/2025',
      'bottles': '0',
      'change': '0.00 MMK',
      'status': 'COMPLETE',
    },
    {
      'orderNo': '01002',
      'address': '12 Inya Street, Yangon',
      'time': '03:45 PM on 11/3/2025',
      'bottles': '2',
      'change': '1000.00 MMK',
      'status': 'COMPLETE',
    },
    {
      'orderNo': '01003',
      'address': '67 University Ave, Yangon',
      'time': '10:30 AM on 11/2/2025',
      'bottles': '1',
      'change': '0.00 MMK',
      'status': 'COMPLETE',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Delivery History',
              style: TextStyle(
                      color: Color(0xFF18A06A),
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
            ),
           
            const SizedBox(height: 20),

            // List of Order Cards
            Expanded(
              child: ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF121212),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color.fromARGB(255, 195, 194, 194)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Order No: ${order['orderNo']}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(255, 47, 176, 136),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  order['status']!,
                                  style: const TextStyle(color: Colors.white, fontSize: 13),
                                ),
                              ),
                              ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            order['address']!,
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const Divider(height: 20, color: Colors.white10),

                          // Delivered Time
                          Row(
                            children: [
                              const Text('Delivered Time: ',
                                  style: TextStyle(color: Colors.white70)),
                              Text(order['time']!,
                                  style: const TextStyle(color: Color(0xFF18A06A))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          // Empty Bottles
                          Row(
                            children: [
                              const Text('Empty Bottles: ',
                                  style: TextStyle(color: Colors.white70)),
                              Text('${order['bottles']}',
                                  style: const TextStyle(color: Color(0xFF18A06A))),
                            ],
                          ),
                          const SizedBox(height: 6),

                          // Change Returned
                          Row(
                            children: [
                              const Text('Change Returned: ',
                                  style: TextStyle(color: Colors.white70)),
                              Text(order['change']!,
                                  style: const TextStyle(color: Color(0xFF18A06A))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

    );
  }
}