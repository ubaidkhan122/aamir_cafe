import 'package:aamir_cafe/screens/order_details/order_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CheckoutScreen extends StatefulWidget {

  final double subtotal;
  final double tax;
  final double total;

  /// Pass your actual cart items here, e.g.
  /// [{"name": "Zinger Burger", "qty": 2, "price": 450}, ...]
  /// so the receipt shows real item names and quantities instead of
  /// a single generic "Delivery order" line.
  final List<Map<String, dynamic>>? cartItems;

  const CheckoutScreen({
    super.key,
    required this.subtotal,
    required this.tax,
    required this.total,
    this.cartItems,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {

  final _formKey = GlobalKey<FormState>();

  final TextEditingController addressController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String selectedBranch = "Main Branch";

  /// PLACE ORDER
  void _placeOrder() async {

    if (_formKey.currentState!.validate()) {

      await FirebaseFirestore.instance.collection("orders").add({
        // --- fields the admin panel reads ---
        "customer": nameController.text.trim(),
        "items": (widget.cartItems != null && widget.cartItems!.isNotEmpty)
            ? widget.cartItems
            : [
          {
            "name": "Delivery order",
            "qty": 1,
            "price": widget.total,
          }
        ],
        "total": widget.total,
        "status": "Pending",
        "branch": selectedBranch,
        "createdAt": FieldValue.serverTimestamp(),

        // --- extra fields used by this app's own order-details screen ---
        "address": addressController.text,
        "phone": phoneController.text,
        "subtotal": widget.subtotal,
        "tax": widget.tax,
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderDetailsScreen(
            customerName: nameController.text.trim(),
            address: addressController.text,
            phone: phoneController.text,
            branch: selectedBranch,
            subtotal: widget.subtotal,
            tax: widget.tax,
            total: widget.total,
          ),
        ),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Order placed successfully")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Checkout"),
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [

              /// Customer Name
              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: "Customer Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? "Enter your name" : null,
              ),

              const SizedBox(height: 16),

              /// Address
              TextFormField(
                controller: addressController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Delivery Address",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? "Enter address" : null,
              ),

              const SizedBox(height: 16),

              /// Phone
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Contact Number",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? "Enter phone number" : null,
              ),

              const SizedBox(height: 16),

              /// Branch
              DropdownButtonFormField<String>(
                initialValue: selectedBranch,
                decoration: const InputDecoration(
                  labelText: "Select Branch",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                      value: "Main Branch",
                      child: Text("Main Branch")),
                  DropdownMenuItem(
                      value: "Cantt Branch",
                      child: Text("Cantt Branch")),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedBranch = value!;
                  });
                },
              ),

              const SizedBox(height: 24),

              /// Order Summary
              const Text(
                "Order Summary",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              _summaryRow("Subtotal", widget.subtotal),
              _summaryRow("Tax", widget.tax),

              const Divider(height: 32),

              _summaryRow(
                "Total",
                widget.total,
                isTotal: true,
              ),

              const SizedBox(height: 32),

              /// Button
              SizedBox(
                height: 50,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _placeOrder,
                  child: const Text("Place Order"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Summary Row
  Widget _summaryRow(String title, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          Text(
            "Rs ${amount.toStringAsFixed(2)}",
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    addressController.dispose();
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}