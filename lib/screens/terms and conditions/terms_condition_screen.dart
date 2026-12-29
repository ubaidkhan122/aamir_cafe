import 'package:flutter/material.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text("Terms & Conditions"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [

            Text(
              "Terms & Conditions",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 12),

            Text(
              "By using the Aamir Cafe Bakers & Restaurant mobile application, you agree to the following terms and conditions.",
            ),

            SizedBox(height: 12),

            Text(
              "Use of Application",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "This application is intended for placing food orders, browsing products, and managing your account.",
            ),

            SizedBox(height: 12),

            Text(
              "Orders and Payments",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "All orders placed through the application are subject to availability and confirmation. Prices and menu items may change without notice.",
            ),

            SizedBox(height: 12),

            Text(
              "Delivery",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "Delivery time is estimated and may vary depending on location and order volume.",
            ),

            SizedBox(height: 12),

            Text(
              "User Responsibilities",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "You are responsible for maintaining the confidentiality of your account and providing accurate information.",
            ),

            SizedBox(height: 12),

            Text(
              "Limitation of Liability",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "Aamir Cafe Bakers & Restaurant shall not be liable for any indirect or incidental damages arising from the use of this application.",
            ),

            SizedBox(height: 12),

            Text(
              "Changes to Terms",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              "We reserve the right to update these terms and conditions at any time without prior notice.",
            ),
          ],
        ),
      ),
    );
  }
}
