import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/user_profile_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, UserProfileService service, User user, String currentName) async {
    final controller = TextEditingController(text: currentName);

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Profile'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    final newName = controller.text.trim();
    if (ok == true && newName.isNotEmpty) {
      await service.updateName(uid: user.uid, name: newName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // Nếu ai đó vào Profile mà chưa login
    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF1A103C),
        appBar: AppBar(
          title: const Text("Profile"),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(
          child: Text(
            'Bạn chưa đăng nhập',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    final service = UserProfileService();

    return StreamBuilder<Map<String, dynamic>>(
      stream: service.watchProfile(user.uid),
      builder: (context, snap) {
        // Nếu Firestore chưa có doc thì vẫn render bằng email auth
        final data = snap.data ?? <String, dynamic>{};

        final name = (data['name'] ?? user.email?.split('@').first ?? 'User').toString();
        final email = (data['email'] ?? user.email ?? '').toString();

        return Scaffold(
          backgroundColor: const Color(0xFF1A103C),
          appBar: AppBar(
            title: const Text(
              "Profile",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Settings: chưa làm')),
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),

                // 1) AVATAR + NAME + EMAIL
                const Center(
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.deepPurple,
                    child: Icon(Icons.person, size: 60, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  email,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 30),

                // 2) STATS (demo) - nếu muốn, bạn có thể tính thật từ Firestore sau
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem("Movies", "—"),
                    _buildStatItem("Reviews", "—"),
                    _buildStatItem("Hours", "—"),
                  ],
                ),
                const SizedBox(height: 30),

                // 3) MENU
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildMenuItem(
                        Icons.person_outline,
                        "Edit Profile",
                        () => _editName(context, service, user, name),
                      ),
                      _buildMenuItem(
                        Icons.notifications_outlined,
                        "Notifications",
                        () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Notifications: chưa làm')),
                          );
                        },
                      ),
                      _buildMenuItem(
                        Icons.language,
                        "Language",
                        () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Language: chưa làm')),
                          );
                        },
                      ),
                      _buildMenuItem(
                        Icons.verified_user_outlined,
                        "Privacy & Policy",
                        () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Privacy & Policy: chưa làm')),
                          );
                        },
                      ),
                      const Divider(color: Colors.white24),

                      // LOG OUT THẬT
                      _buildMenuItem(
                        Icons.logout,
                        "Log Out",
                        () async {
                          await FirebaseAuth.instance.signOut();
                        },
                        isDestructive: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String count) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      ],
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDestructive
              ? Colors.red.withOpacity(0.1)
              : Colors.deepPurple.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isDestructive ? Colors.red : Colors.deepPurpleAccent,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),
    );
  }
}