import 'package:flutter/material.dart';
import 'package:water_delivery/model/delivery_order.dart';

class DeliveryDetailScreen extends StatelessWidget {
  final DeliveryOrder order;

  const DeliveryDetailScreen({super.key, required this.order});

  Widget _buildRow(
    String label,
    String value, {
    Color color = Colors.white,
    bool wrapValue = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: wrapValue
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(fontSize: 15, color: Colors.white70),
            ),
          ),

          // Value Area
          Expanded(
            
            child: Text(
              value,
              textAlign:  TextAlign.right,
              softWrap: wrapValue,
              overflow: wrapValue
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.lightBlueAccent,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget cardWrapper({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final deliveryDate = order.deliveryDate != null
        ? order.deliveryDate!.toLocal().toString().split(' ')[0]
        : "N/A";

    final totalAmount = order.soldPrice * order.deliveredQuantity;
    //final balance = totalAmount - order.cashCollected;
    //final balance = order.cashCollected - totalAmount;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back),
        ),
        title: const Text(
          "Order Details",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Title Card like screenshot
            cardWrapper(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (order.productImage != null &&
                      order.productImage!.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        order.productImage!,
                        height: 100,
                        width: 100,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_drink,
                        color: Colors.white54,
                      ),
                    ),

                  const SizedBox(width: 15),

                  // --- Product Text Details ---
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.productName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        _buildRow("Unit Price", "${order.soldPrice} Ks"),
                        _buildRow("Order ID", "ORD-${order.orderId.toString()}"),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Ordered / Delivered / Remaining — 3 boxes row
            Row(
              children: [
                Expanded(
                  child: cardWrapper(
                    child: Column(
                      children: [
                        Text(
                          "Ordered",
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${order.quantity}",
                          style: const TextStyle(
                            fontSize: 22,
                            color: Colors.blueAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          "Bottles",
                          style: TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: cardWrapper(
                    child: Column(
                      children: [
                        Text(
                          "Delivered",
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${order.deliveredQuantity}",
                          style: const TextStyle(
                            fontSize: 22,
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          "Bottles",
                          style: TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: cardWrapper(
                    child: Column(
                      children: [
                        Text(
                          "Remaining",
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${order.remainingQuantity}",
                          style: const TextStyle(
                            fontSize: 22,
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          "Bottles",
                          style: TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Payment Breakdown section
            cardWrapper(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildSectionTitle("Payment "),
                  const Divider(color: Colors.white10),

                  _buildRow(
                    "Total Amount",
                    "${totalAmount.toStringAsFixed(2)} Ks",
                    color: Colors.white,
                  ),

                  _buildRow(
                    "Payment ",
                    "${order.cashCollected.toStringAsFixed(2)} Ks",
                    color: Colors.greenAccent,
                  ),

                  // _buildRow("Balance Due",
                  //     "${balance.toStringAsFixed(2)} Ks",
                  //     color: Colors.redAccent),
                  _buildRow(
                    "RePayment",
                    "${order.changeReturn.toStringAsFixed(2)} Ks",
                    color: Colors.greenAccent,
                  ),
                ],
              ),
            ),

            // Delivery Info section
            cardWrapper(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildSectionTitle("Customer Information"),
                  const Divider(color: Colors.white10),

                  _buildRow("Customer Name", order.userName),
                  _buildRow("Phone Number", order.phoneNumber),
                  _buildRow("Township", order.township),
                  _buildRow("Address", order.address, wrapValue: true),

                  _buildRow("Delivery Date", deliveryDate),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
