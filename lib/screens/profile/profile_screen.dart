import 'dart:convert';

import 'package:aamir_cafe/screens/Orders/my_order.dart';
import 'package:aamir_cafe/screens/login/login_screen.dart';
import 'package:aamir_cafe/screens/profile/edit_profile_screen.dart';
import 'package:aamir_cafe/screens/settings/settings_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  /// Login ke baad yahan user ki Firestore doc id set hoti hai
  static String? currentUserId;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final CollectionReference<Map<String, dynamic>> _users =
  FirebaseFirestore.instance.collection('users');

  bool _saving = false;

  String? get _userId => ProfileScreen.currentUserId;

  Future<void> _openEditProfile(Map<String, dynamic> data) async {
    final id = _userId;
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load profile')),
      );
      return;
    }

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

    if (result == null || !mounted) return;

    setState(() => _saving = true);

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

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _logout() {
    ProfileScreen.currentUserId = null;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appBar = AppBar(
      backgroundColor: Colors.orange,
      title: const Text('My Profile'),
    );

    final id = _userId;

    // Id na ho to bhi screen khulti hai (khali data ke saath), koi restriction nahi
    if (id == null) {
      return Scaffold(
        appBar: appBar,
        body: _buildContent(<String, dynamic>{}),
      );
    }

    return Scaffold(
      appBar: appBar,
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _users.doc(id).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data?.data() ?? <String, dynamic>{};
          return _buildContent(data);
        },
      ),
    );
  }

  Widget _buildContent(Map<String, dynamic> data) {
    final String firstName = (data['firstName'] ?? '') as String;
    final String lastName = (data['lastName'] ?? '') as String;
    final String fullName = '$firstName $lastName'.trim();
    final String email = (data['email'] ?? '') as String;
    final String phone = (data['phoneNumber'] ?? '') as String;
    final String photoBase64 = (data['photoBase64'] ?? '') as String;

    return SingleChildScrollView(
      child: Column(
        children: [
          if (_saving) const LinearProgressIndicator(),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 30),
            color: Colors.orange,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundImage: photoBase64.isNotEmpty
                      ? MemoryImage(base64Decode(photoBase64))
                      : const AssetImage('assets/images/user.png')
                  as ImageProvider,
                ),
                const SizedBox(height: 10),
                Text(
                  fullName.isEmpty ? 'User' : fullName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  email,
                  style: const TextStyle(color: Colors.white70),
                ),
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    phone,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          _buildTile(
            icon: CupertinoIcons.person,
            title: 'Edit Profile',
            onTap: () => _openEditProfile(data),
          ),

          _buildTile(
            icon: Icons.shopping_bag_outlined,
            title: 'My Orders',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyOrder()),
              );
            },
          ),

          _buildTile(
            icon: Icons.favorite_border,
            title: 'My Favourites',
            onTap: () {},
          ),

          _buildTile(
            icon: Icons.settings,
            title: 'Settings',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),

          const SizedBox(height: 10),

          _buildTile(
            icon: Icons.logout,
            title: 'Logout',
            textColor: Colors.red,
            iconColor: Colors.red,
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    Color? textColor,
    Color? iconColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.orange),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? Colors.black,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}