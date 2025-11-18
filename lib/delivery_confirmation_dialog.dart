import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_delivery/model/delivery_order.dart';
import 'package:water_delivery/service/api_service.dart';
import 'package:water_delivery/provider/order_provider.dart';
import 'package:water_delivery/history_screen.dart'
    hide completedOrdersProvider;

class DeliveryConfirmationScreen extends ConsumerStatefulWidget {
  final DeliveryOrder order;

  const DeliveryConfirmationScreen({Key? key, required this.order})
    : super(key: key);

  @override
  ConsumerState<DeliveryConfirmationScreen> createState() =>
      _DeliveryConfirmationScreenState();
}

class _DeliveryConfirmationScreenState
    extends ConsumerState<DeliveryConfirmationScreen> {
  late TextEditingController deliveryController;
  late TextEditingController cashController;
  late TextEditingController paymentController;
  late TextEditingController refundController;
  late TextEditingController bottleController;
  late TextEditingController changeController;
  late int remainingQuantity = 0;
  late bool isReturnBottleEnabled;

  @override
  void initState() {
    super.initState();
    final order = widget.order;
    //final remainingQuantity = order.quantity - (order.deliveredQuantity ?? 0);
    isReturnBottleEnabled = order.productName.toString().contains("20");
    deliveryController = TextEditingController(text: order.quantity.toString());
    cashController = TextEditingController(
      text: (order.totalAmount - order.changeReturned).toString(),
    );

    paymentController = TextEditingController(
      text: (order.totalAmount - order.changeReturned).toString(),
    );
    refundController = TextEditingController(
      text: order.changeReturned.toString(),
    );
    bottleController = TextEditingController(text: "0");
    changeController = TextEditingController(text: "0");

    // Add listener for updates
    deliveryController.addListener(() {
      _updateTotal();
      _updateRemaining();
    });
    paymentController.addListener(_updateChange);
  }

  //paymentController.addListener(_updateChange);
  // }
  void _updateRemaining() {
    final deliveryQty = int.tryParse(deliveryController.text.trim()) ?? 0;
    setState(() {
      remainingQuantity = widget.order.quantity - deliveryQty;
      if (remainingQuantity < 0) remainingQuantity = 0; // prevent negative
    });
  }

  @override
  void dispose() {
    deliveryController.dispose();
    cashController.dispose();
    paymentController.dispose();
    refundController.dispose();
    bottleController.dispose();
    changeController.dispose();
    super.dispose();
  }

  double get soldPrice => widget.order.soldPrice;

  void _updateTotal() {
    final order = widget.order;
    final deliveryQty = int.tryParse(deliveryController.text.trim()) ?? 0;
    final total = (soldPrice * deliveryQty) - order.changeReturned;
    cashController.text = total.toStringAsFixed(2);
    paymentController.text = total.toStringAsFixed(2);
    _updateChange();
  }

  void _updateChange() {
    final total = double.tryParse(cashController.text.trim()) ?? 0.0;
    final payment = double.tryParse(paymentController.text.trim()) ?? 0.0;
    final change = payment > total ? payment - total : 0.0;
    changeController.text = change.toStringAsFixed(2);
  }

  Future<void> _confirmDelivery() async {
    final order = widget.order;

    final deliveredBottles = int.tryParse(deliveryController.text.trim()) ?? 0;
    final emptyBottles = int.tryParse(bottleController.text.trim()) ?? 0;
    final cashCollected = double.tryParse(paymentController.text.trim()) ?? 0.0;
    final changeReturned = double.tryParse(changeController.text.trim()) ?? 0.0;

    // 🚫 Validate: delivered quantity must not exceed total order
    if (deliveredBottles > order.quantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "⚠️ Delivered quantity cannot exceed order quantity (${order.quantity}).",
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("⏳ Submitting delivery...")));

    final api = ApiService();
    final success = await api.confirmDelivery(
      routeId: order.routeId,
      orderId: order.orderId,
      deliveredBottles: deliveredBottles,
      emptyCollected: emptyBottles,
      cashCollected: cashCollected,
      changeReturned: changeReturned,
      remainingBottle: remainingQuantity,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? "✅ Delivery confirmed successfully!"
              : "❌ Failed to confirm delivery. Please try again.",
        ),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );

    if (success) {
      ref.read(ordersProvider.notifier).loadOrders();
      ref.refresh(completedOrdersProvider);

      Navigator.pop(context);
    }
  }

  Future<void> reorder() async {
    final order = widget.order;
    final api = ApiService();

    final success = await api.reorder(
      userId: order.userId,
      productId: order.productId ?? 0,
      orderQuantity:
          order.quantity - (int.tryParse(deliveryController.text) ?? 0),
      deliveryDate: DateTime.now()
          .add(const Duration(days: 1))
          .toString()
          .split(" ")[0],
      townshipId: order.townshipId ?? 0,
      soldPrice: order.soldPrice,
      notes: "Reordered from remaining delivery",
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? "✅ Reorder placed successfully!"
              : "❌ Failed to place reorder",
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );

    if (success) {
      ref.read(ordersProvider.notifier).loadOrders();
      ref.refresh(completedOrdersProvider);

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    //final remainingQuantity = order.quantity - int.tryParse(deliveryController.text);

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),
      appBar: AppBar(
        title: const Text("Finalize Delivery"),
        backgroundColor: const Color(0xFF2C2C3C),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Bottle status and delivery", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C3C),
                borderRadius: BorderRadius.circular(8),
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Order Total: ${order.quantity} bottles",
                    style: TextStyle(fontSize: 15, color: Colors.white38),
                  ),
                  Text(
                    "$remainingQuantity Remaining",
                    style: TextStyle(fontSize: 19, color: Colors.amber),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            _label("Return Bottles Collected"),
            _numberInputWithStepper(
              bottleController,
              enabled: isReturnBottleEnabled,
            ),
            const SizedBox(height: 15),

            _label("Delivery Quantity "),
            _numberInputWithStepper(deliveryController),
            const SizedBox(height: 15),
            Divider(thickness: 3),
            Text("Transaction Details (MMK)", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 15),
            _label("Total Cost (MMK)"),
            _readonlyField(cashController, text: "MMK", color: Colors.green),
            const SizedBox(height: 15),
            _label("User Payment (MMK)"),
            _editableField(
              paymentController,
              text: "MMK",
              color: Colors.orangeAccent, // MMK text color
              fillColor: const Color(0xFF3B3B4D), // custom background color
            ),

            const SizedBox(height: 15),

            _label("Refund (MMK)"),
            _readonlyField(
              changeController,
              text: "MMK",
              color: Colors.blueAccent,
            ),
            const SizedBox(height: 15),

            _label("Remaining Refund (MMK)"),
            _readonlyField(refundController, color: Colors.redAccent),
            const SizedBox(height: 20),
            Divider(thickness: 3),
            // const Text(
            //   "Please ensure all required fields are accurate before submission.",
            //   style: TextStyle(color: Colors.redAccent, fontSize: 12),
            // ),
            GestureDetector(
              onTap: () {
                if (remainingQuantity > 0) {
                  showDialog(
                    context: context,
                    barrierColor: Colors.black.withOpacity(0.8),
                    builder: (context) => AlertDialog(
                      backgroundColor: const Color.fromARGB(202, 87, 87, 94),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      title: Column(
                        children: [
                          const Icon(
                            Icons.local_drink,
                            color: Colors.cyanAccent,
                            size: 40,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "Remaining Bottles",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "$remainingQuantity Bottle${remainingQuantity > 1 ? 's' : ''} Left",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Divider(color: Colors.white24, thickness: 1),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              // 🔁 Reorder Button
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    _confirmDelivery();
                                    Navigator.pop(context);
                                    reorder();
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 18,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF00BCD4),
                                          Color(0xFF2196F3),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.blueAccent.withOpacity(
                                            0.4,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.refresh_rounded,
                                          color: Colors.white,
                                          size: 30,
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          "Reorder",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // ❌ Cancel Button
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pop(context);
                                    _confirmDelivery();
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 18,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFFF5252),
                                          Color(0xFFE91E63),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.redAccent.withOpacity(
                                            0.4,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.cancel_outlined,
                                          color: Colors.white,
                                          size: 30,
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          "Cancel",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  );
                } else {
                  _confirmDelivery();
                }
              },

              child: Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.greenAccent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Text(
                    "Confirm Delivery",
                    style: TextStyle(fontSize: 17, color: Colors.black),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Text(text, style: const TextStyle(color: Colors.white70)),
  );

  //   Widget _readonlyField(TextEditingController controller) => TextField(

  //   controller: controller,
  //   readOnly: true,
  //   decoration: _inputDecoration("0.00"),
  //   style: const TextStyle(color: Colors.white, fontSize: 14),
  // );

  Widget _editableField(
    TextEditingController controller, {
    String? text, // suffix text (e.g., MMK)
    Color? color,
    Color? fillColor,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration:
          _inputDecoration(
            "0.00",
            suffixText: text,
            suffixColor: color ?? Colors.yellowAccent,
            fillColor: fillColor ?? const Color(0xFF36454F),
          ).copyWith(
            // Add clear (X) icon
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white70,
                      size: 18,
                    ),
                    onPressed: () {
                      controller.clear();
                    },
                  )
                : null,
          ),
      style: const TextStyle(color: Colors.white, fontSize: 15),
      onChanged: (_) {
        setState(() {});
      },
    );
  }

  Widget _readonlyField(
    TextEditingController controller, {
    String? text, // 👈 optional icon parameter
    Color? color,
  }) => TextField(
    controller: controller,
    readOnly: true,
    decoration: _inputDecoration(
      "0.00",
      suffixText: text,
      suffixColor: color ?? Colors.white70,
      fillColor: const Color(0xFF2C2C3C),
    ),
    style: TextStyle(color: color ?? Colors.white, fontSize: 15),
  );

  InputDecoration _inputDecoration(
    String hint, {
    String? suffixText,
    Color? suffixColor,
    Color? fillColor,
  }) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
    filled: true,
    fillColor: fillColor ?? const Color(0xFF2C2C3C),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide.none,
    ),
    suffixText: suffixText,
    suffixStyle: TextStyle(
      color: suffixColor ?? Colors.amber,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
  );

  Widget _numberInputWithStepper(
    TextEditingController controller, {
    bool enabled = true,
  }) {
    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: enabled ? const Color(0xFF2C2C3C) : Colors.grey.shade800,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled, // ✅ disable typing
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: "0",
                hintStyle: TextStyle(color: Colors.white38),
              ),
              style: TextStyle(color: enabled ? Colors.white : Colors.white38),
            ),
          ),
          Column(
            children: [
              InkWell(
                onTap: enabled
                    ? () {
                        int value = int.tryParse(controller.text) ?? 0;
                        value++;
                        setState(() => controller.text = value.toString());
                      }
                    : null, // ✅ disable increment
                child: Icon(
                  Icons.keyboard_arrow_up,
                  color: enabled ? Colors.white : Colors.white38,
                  size: 20,
                ),
              ),
              InkWell(
                onTap: enabled
                    ? () {
                        int value = int.tryParse(controller.text) ?? 0;
                        if (value > 0) value--;
                        setState(() => controller.text = value.toString());
                      }
                    : null, // ✅ disable decrement
                child: Icon(
                  Icons.keyboard_arrow_down,
                  color: enabled ? Colors.white : Colors.white38,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
