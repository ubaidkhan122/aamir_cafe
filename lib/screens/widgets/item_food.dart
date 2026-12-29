import 'package:flutter/material.dart';

class ItemFood extends StatelessWidget {

  final String title;
  final String image;
  final String price;
  final VoidCallback onTap;

  const ItemFood({
    super.key,
    required this.title,
    required this.image,
    required this.price,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                child: Image.asset(
                  'assets/images/$image',
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),


            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),

            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Text("Rs $price"),
            ),
          ],
        ),
      ),
    );
  }
}
