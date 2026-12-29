import 'package:flutter/material.dart';

class OrderDetailsScreen extends StatelessWidget {

  final String customerName;
  final String address;
  final String phone;
  final String branch;
  final double subtotal;
  final double tax;
  final double total;

  const OrderDetailsScreen({
    super.key,
    required this.customerName,
    required this.address,
    required this.phone,
    required this.branch,
    required this.subtotal,
    required this.tax,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Details"),
        backgroundColor: Colors.orange,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          /// Order Status
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.orange),
                SizedBox(width: 10),
                Text(
                  "Order Confirmed",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          _item("Name", customerName),
          _item("Delivery Address", address),
          _item("Phone", phone),
          _item("Branch", branch),

          const Divider(height: 30),

          _item("Subtotal", "Rs ${subtotal.toStringAsFixed(2)}"),
          _item("Tax", "Rs ${tax.toStringAsFixed(2)}"),
          _item(
            "Total",
            "Rs ${total.toStringAsFixed(2)}",
            isBold: true,
          ),
        ],
      ),
    );
  }

  static Widget _item(String title, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}