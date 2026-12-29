import 'package:aamir_cafe/providers/cart_provider.dart';
import 'package:aamir_cafe/screens/shopping%20cart/cart_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class FoodOverviewScreen extends StatefulWidget {

  final String title;
  final String image;
  final String price;

  const FoodOverviewScreen({
    super.key,
    required this.title,
    required this.image,
    required this.price,
  });

  @override
  State<FoodOverviewScreen> createState() => _FoodOverviewScreenState();
}

class _FoodOverviewScreenState extends State<FoodOverviewScreen> {

  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.orange,
      ),

      body: Column(
        children: [

          Image.asset(
            'assets/images/${widget.image}',
            height: 250,
            width: double.infinity,
            fit: BoxFit.cover,
          ),

          const SizedBox(height: 15),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Rs ${widget.price}",
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.orange,
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [

                    IconButton(
                      onPressed: () {
                        if (quantity > 1) {
                          setState(() {
                            quantity--;
                          });
                        }
                      },
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.orange,),
                    ),

                    Text(
                      quantity.toString(),
                      style: const TextStyle(fontSize: 18),
                    ),

                    IconButton(
                      onPressed: () {
                        setState(() {
                          quantity++;
                        });
                      },
                      icon: const Icon(Icons.add_circle_outline, color: Colors.orange,),
                    ),

                  ],
                ),
              ],
            ),
          ),

          const Spacer(),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                ),
                onPressed: () {
                  // Price string ko clean karo (agar range ho jaise "1200 - 2300")
                  final cleanPrice = widget.price
                      .split('-')
                      .first
                      .trim()
                      .replaceAll(RegExp(r'[^0-9.]'), '');
                  final double parsedPrice = double.tryParse(cleanPrice) ?? 0;

                  // Product ko CartProvider ke through cart mein add karo
                  context.read<CartProvider>().addToCart(
                    widget.title,
                    widget.image,
                    parsedPrice,
                    quantity: quantity,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${widget.title} cart mein add ho gaya"),
                      duration: const Duration(seconds: 1),
                    ),
                  );

                  // Ab CartScreen ko bina parameters ke open karo,
                  // wo khud Provider se poori cart list dikhayega
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CartScreen(),
                    ),
                  );
                },
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          )
        ],
      ),
    );
  }
}