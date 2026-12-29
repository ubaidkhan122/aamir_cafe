import 'package:aamir_cafe/providers/favourite_manager.dart';
import 'package:aamir_cafe/screens/login/login_screen.dart';
import 'package:aamir_cafe/screens/profile/edit_profile_screen.dart';
import 'package:aamir_cafe/screens/profile/profile_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Edit Profile, Logout aur Delete Account ka shared code.
class AccountService {
  static CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('users');

  static void _showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
    );
  }

  /// Edit Profile screen kholta hai aur badlaav Firestore mein save karta hai
  static Future<void> editProfile(BuildContext context) async {
    final id = ProfileScreen.currentUserId;

    if (id == null) {
      _showMessage(context, 'Profile load nahi hua, dobara login karein');
      return;
    }

    Map<String, dynamic> data;
    try {
      final doc = await _users.doc(id).get();
      data = doc.data() ?? <String, dynamic>{};
    } catch (e) {
      if (!context.mounted) return;
      _showMessage(context, 'Profile load nahi ho saka: $e');
      return;
    }

    if (!context.mounted) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          firstName: (data['firstName'] ?? '') as String,
          lastName: (data['lastName'] ?? '') as String,
          email: (data['email'] ?? '') as String,
          phone: (data['phoneNumber'] ?? '') as String,
          imageBase64: (data['photoBase64'] ?? '') as String,
        ),
      ),
    );

    if (result == null || !context.mounted) return;

    try {
      final update = <String, dynamic>{
        'firstName': result['firstName'],
        'lastName': result['lastName'],
        'phoneNumber': result['phone'],
      };

      final String? newImage = result['imageBase64'];
      if (newImage != null) {
        update['photoBase64'] = newImage;
      } else if (result['removeImage'] == true) {
        update['photoBase64'] = '';
      }

      await _users.doc(id).set(update, SetOptions(merge: true));

      if (!context.mounted) return;
      _showMessage(context, 'Profile updated successfully');
    } catch (e) {
      if (!context.mounted) return;
      _showMessage(context, 'Update failed: $e');
    }
  }

  /// Logout: id aur favourites saaf karke Login screen par bhejta hai
  static void logout(BuildContext context) {
    ProfileScreen.currentUserId = null;
    FavouriteManager.favourites.value = [];

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  /// Delete Account: user ki doc Firestore se hata kar Login screen par bhejta hai
  static Future<void> deleteAccount(BuildContext context) async {
    final id = ProfileScreen.currentUserId;

    if (id == null) {
      _showMessage(context, 'Account delete nahi ho saka, dobara login karein');
      return;
    }

    try {
      await _users.doc(id).delete();
    } catch (e) {
      if (!context.mounted) return;
      _showMessage(context, 'Delete failed: $e');
      return;
    }

    ProfileScreen.currentUserId = null;
    FavouriteManager.favourites.value = [];

    if (!context.mounted) return;
    _showMessage(context, 'Account deleted successfully');

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }
}