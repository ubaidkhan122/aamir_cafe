import 'package:aamir_cafe/screens/sign_up/sign_up_screen.dart';
import 'package:flutter/material.dart';

import 'dart:async';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});


  @override
  State<SplashScreen> createState() => _HomeState();
}

class _HomeState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    Timer(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => SignUpScreen()),
      );
    });
  }

  @override


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange,
      body: Center(
        child: Container(
          color: Colors.brown,
          child: Image.asset('assets/images/logo.jpg'),


        ),
      ),
    );
  }
}

