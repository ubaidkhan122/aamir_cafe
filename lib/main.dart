import 'package:aamir_cafe/admin%20panel/admin/admin_screen.dart';
import 'package:aamir_cafe/providers/cart_provider.dart';
import 'package:aamir_cafe/providers/theme_manager.dart';
import 'package:aamir_cafe/screens/Home/home_screen.dart';
import 'package:aamir_cafe/screens/checkout/checkout_screen.dart';
import 'package:aamir_cafe/screens/splash/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Settings ka Dark Mode switch ThemeManager ko badalta hai,
    // aur yahan poori app ka theme us ke mutabiq badal jata hai.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeManager.themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Aamir Bakers and Restaurant App',
          themeMode: mode,

          // Light theme (pehle jaisa)
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: const AppBarTheme(backgroundColor: Colors.white),
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.light,
            ),
          ),

          // Dark theme
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121212),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1E1E1E),
            ),
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.dark,
            ),
          ),

          home:HomeScreen(), // first screen
        );
      },
    );
  }
}