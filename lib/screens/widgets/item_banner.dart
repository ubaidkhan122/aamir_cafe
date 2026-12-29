import 'package:flutter/material.dart';


class ItemBanner extends StatelessWidget {
  final String image;
  const ItemBanner({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return  Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 190,
      width: double.infinity,
      decoration:  BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        image: DecorationImage(
          image: AssetImage("assets/images/banner 1.jpg"),
          fit: BoxFit.cover,
        ),
      ),
    );



  }
}
