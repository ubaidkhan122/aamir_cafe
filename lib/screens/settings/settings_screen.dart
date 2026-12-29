import 'package:aamir_cafe/providers/theme_manager.dart';
import 'package:aamir_cafe/screens/privacy/privacy_policy_screen.dart';
import 'package:aamir_cafe/screens/profile/change_password_screen.dart';
import 'package:aamir_cafe/screens/terms%20and%20conditions/terms_condition_screen.dart';
import 'package:aamir_cafe/services/account_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notification = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text("Settings"),
      ),

      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [

          /// Account
          const Text(
            "Account",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [

                ListTile(
                  leading: const Icon(CupertinoIcons.person),
                  title: const Text("Edit Profile"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    AccountService.editProfile(context);
                  },
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text("Change Password"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          /// App Settings
          const Text(
            "App Settings",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [

                /// Notifications Switch
                SwitchListTile(
                  value: notification,
                  onChanged: (value) {
                    setState(() {
                      notification = value;
                    });
                  },
                  secondary: const Icon(Icons.notifications_none),
                  title: const Text("Notifications"),
                ),

                const Divider(height: 1),

                /// Dark Mode Switch (poori app ka theme badalta hai)
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: ThemeManager.themeMode,
                  builder: (context, mode, _) {
                    return SwitchListTile(
                      value: mode == ThemeMode.dark,
                      onChanged: (value) {
                        ThemeManager.setDark(value);
                      },
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text("Dark Mode"),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          /// Legal
          const Text(
            "Legal",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [

                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text("Privacy Policy"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PrivacyPolicyScreen(),
                      ),
                    );
                  },
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.policy_outlined),
                  title: const Text("Terms & Conditions"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TermsConditionsScreen(),
                      ),
                    );
                  },
                ),

              ],
            ),
          ),

          const SizedBox(height: 16),

          /// Danger Zone
          const Text(
            "Account",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),

          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [

                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text(
                    "Delete Account",
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    _showDeleteDialog();
                  },
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text("Logout"),
                  onTap: () {
                    _showLogoutDialog();
                  },
                ),

              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Logout confirmation dialog
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              AccountService.logout(context);
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  /// Delete account confirmation dialog
  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Delete Account"),
        content: const Text(
          "Are you sure you want to delete your account? This action cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              AccountService.deleteAccount(context);
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}