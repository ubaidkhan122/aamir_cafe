import 'package:flutter/material.dart';

class MyOrder extends StatelessWidget {
  const MyOrder({super.key});

  @override
  Widget build(BuildContext context) {

    final orders = [
      {
        "orderId": "#ORD-1001",
        "date": "12 Feb 2026",
        "total": "Rs 1500",
        "status": "Delivered",
        "items": "2 Items",
      },
      {
        "orderId": "#ORD-1002",
        "date": "10 Feb 2026",
        "total": "Rs 850",
        "status": "Pending",
        "items": "1 Item",
      },
      {
        "orderId": "#ORD-1003",
        "date": "08 Feb 2026",
        "total": "Rs 2300",
        "status": "Cancelled",
        "items": "4 Items",
      },
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text("My Orders"),
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: orders.length,
        itemBuilder: (context, index) {

          final order = orders[index];

          Color statusColor;
          switch (order["status"]) {
            case "Delivered":
              statusColor = Colors.green;
              break;
            case "Pending":
              statusColor = Colors.orange;
              break;
            default:
              statusColor = Colors.red;
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(
                order["orderId"]!,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Date : ${order["date"]}"),
                    Text("Items : ${order["items"]}"),
                    Text("Total : ${order["total"]}"),
                  ],
                ),
              ),
              trailing: Text(
                order["status"]!,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MyOrder(),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}


