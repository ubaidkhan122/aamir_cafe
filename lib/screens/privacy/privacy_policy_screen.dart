import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text("Privacy Policy"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [

            Text(
              "Privacy Policy",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 12),

            Text(
              "Aamir Cafe Bakers & Restaurant respects your privacy and is committed to protecting your personal information. "
                  "This Privacy Policy explains how we collect, use, and protect your data when you use our mobile application.",
            ),

            SizedBox(height: 12),

            Text(
              "Information We Collect",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "We may collect personal information such as your name, phone number, email address, delivery address, and order history "
                  "to provide and improve our services.",
            ),

            SizedBox(height: 12),

            Text(
              "How We Use Your Information",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "Your information is used to process orders, manage deliveries, improve customer service, and communicate with you "
                  "about your orders and promotions.",
            ),

            SizedBox(height: 12),

            Text(
              "Data Security",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "We take reasonable steps to protect your personal information from unauthorized access, misuse, or disclosure.",
            ),

            SizedBox(height: 12),

            Text(
              "Third-Party Services",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "We may use third-party services such as payment gateways and delivery partners to complete your orders.",
            ),

            SizedBox(height: 12),

            Text(
              "Changes to this Policy",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "We may update this Privacy Policy from time to time. Any changes will be posted inside the application.",
            ),

            SizedBox(height: 12),

            Text(
              "Contact Us",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "If you have any questions about this Privacy Policy, please contact Aamir Cafe Bakers & Restaurant.",
            ),
          ],
        ),
      ),
    );
  }
}
