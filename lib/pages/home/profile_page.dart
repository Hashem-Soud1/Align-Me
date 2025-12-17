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
  String language = 'English';

  // ===== Get username from Firebase =====
  Future<String> _getUsername() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'User';

    // 1) displayName
    if (user.displayName != null && user.displayName!.isNotEmpty) {
      return user.displayName!;
    }

    // 2) Firestore
    final doc =
    await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final name = doc.data()?['username'];
    if (name != null) return name;

    return user.email?.split('@').first ?? 'User';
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

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // ===== Avatar =====
            Container(
              width: 90,
              height: 90,
              decoration: const BoxDecoration(
                color: Color(0xFFF2C6D2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, size: 50, color: Colors.white),
            ),

            const SizedBox(height: 12),

            // ===== Username =====
            FutureBuilder<String>(
              future: _getUsername(),
              builder: (context, snapshot) {
                return Text(
                  snapshot.data ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            // ===== Notification =====
            _switchRow(
              title: 'Notification',
              value: notificationsOn,
              onChanged: (v) => setState(() => notificationsOn = v),
            ),

            const SizedBox(height: 20),

            // ===== Theme (REAL) =====
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Theme'),
                const SizedBox(height: 6),

                Row(
                  children: [
                    Radio<bool>(
                      value: false,
                      groupValue: themeProvider.isDark,
                      onChanged: (_) {
                        themeProvider.toggleTheme(false);
                      },
                    ),
                    const Text('Light'),
                  ],
                ),

                Row(
                  children: [
                    Radio<bool>(
                      value: true,
                      groupValue: themeProvider.isDark,
                      onChanged: (_) {
                        themeProvider.toggleTheme(true);
                      },
                    ),
                    const Text('Dark'),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ===== Language =====
            _radioGroup(
              title: 'Language',
              values: const ['Arabic', 'English'],
              groupValue: language,
              onChanged: (v) => setState(() => language = v),
            ),

            const SizedBox(height: 24),

            // ===== PDF =====
            _simpleRow(
              title: 'PDF',
              icon: Icons.download,
              onTap: () {},
            ),

            const SizedBox(height: 18),

            // ===== About =====
            _simpleRow(
              title: 'About',
              icon: Icons.info_outline,
              onTap: () {},
            ),

            const SizedBox(height: 28),

            // ===== Logout =====
            GestureDetector(
              onTap: () => _logout(context),
              child: Row(
                children: const [
                  Icon(Icons.logout, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Log out',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== Widgets =====

  Widget _switchRow({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title),
        Switch(
          value: value,
          activeColor: const Color(0xFF6F9F97),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _radioGroup({
    required String title,
    required List<String> values,
    required String groupValue,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        const SizedBox(height: 6),
        ...values.map(
              (v) => Row(
            children: [
              Radio<String>(
                value: v,
                groupValue: groupValue,
                onChanged: (val) => onChanged(val!),
              ),
              Text(v),
            ],
          ),
        ),
      ],
    );
  }

  Widget _simpleRow({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(title),
        ],
      ),
    );
  }
}
