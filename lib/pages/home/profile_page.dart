import 'package:alignme/pages/login_page.dart';
import 'package:alignme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  bool notificationsOn = true;

  // ===== Get username =====
  Future<String> _getUsername() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'User';

    if (user.displayName != null && user.displayName!.isNotEmpty) {
      return user.displayName!;
    }

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    return doc.data()?['username'] ??
        user.email?.split('@').first ??
        'User';
  }

  // ===== Logout =====
  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ===== Header =====
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundColor: const Color(0xFF6F9F97),
                  child: const Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 12),
                FutureBuilder<String>(
                  future: _getUsername(),
                  builder: (context, snapshot) {
                    return Text(
                      snapshot.data ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // ===== Preferences =====
          _sectionTitle('Preferences'),

          _cardTile(
            icon: Icons.notifications,
            title: 'Notifications',
            trailing: Switch(
              value: notificationsOn,
              onChanged: (v) => setState(() => notificationsOn = v),
              activeColor: const Color(0xFF6F9F97),
            ),
          ),

          _cardTile(
            icon: Icons.dark_mode,
            title: 'Dark Mode',
            trailing: Switch(
              value: isDark,
              onChanged: (_) => themeProvider.toggleTheme(!isDark),
              activeColor: const Color(0xFF6F9F97),
            ),
          ),

          const SizedBox(height: 20),

          // ===== Reports =====
          _sectionTitle('Reports'),

          _cardTile(
            icon: Icons.download,
            title: 'Download Sitting Report',
            onTap: () {
              // TODO: generate PDF / CSV
            },
          ),

          const SizedBox(height: 20),

          // ===== Account =====
          _sectionTitle('Account'),

          _cardTile(
            icon: Icons.info_outline,
            title: 'About AlignMe',
            onTap: () {},
          ),

          _cardTile(
            icon: Icons.logout,
            title: 'Logout',
            titleColor: Colors.red,
            iconColor: Colors.red,
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }

  // ===== Helpers =====

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _cardTile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    Widget? trailing,
    Color? titleColor,
    Color? iconColor,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Icon(icon, color: iconColor ?? const Color(0xFF6F9F97)),
        title: Text(
          title,
          style: TextStyle(color: titleColor),
        ),
        trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
