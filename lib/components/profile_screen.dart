import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';
import '../utils/shared_prefs.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().user;
    print(user);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// Profile Avatar
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: const Icon(
                    Icons.person,
                    size: 60,
                  ),
                ),
                CircleAvatar(
                  radius: 18,
                  backgroundColor: theme.colorScheme.primary,
                  child: const Icon(
                    Icons.edit,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            /// Name
            Text(
              "${user?.name}",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            /// Email
            Text(
              "${user?.email}",
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 25),

            /// Info Card
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _ProfileTile(
                    icon: Icons.phone,
                    title: "Phone",
                    value: "${user?.phone}",
                  ),
                  const Divider(height: 1),
                  _ProfileTile(
                    icon: Icons.cake,
                    title: "Age",
                    value: "${user?.age}",
                  ),
                  const Divider(height: 1),
                  _ProfileTile(
                    icon: Icons.bloodtype,
                    title: "Blood Group",
                    value: "${user?.bloodGroup}",
                  ),
                  const Divider(height: 1,),
                   _ProfileTile(
                    icon: Icons.email,
                    title: " Care Taker Email",
                    value: "${user?.careTakerEmail}",
                  )
                ],
              ),
            ),

            const SizedBox(height: 30),

            /// Edit Profile Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Navigate to Edit Profile Screen
                },
                icon: const Icon(Icons.edit),
                label: const Text("Edit Profile"),
              ),
            ),

            const SizedBox(height: 12),

            /// Logout Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () async {
                  context.read<AuthProvider>().logout();
                  await Prefs.logout();

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                },
                icon: const Icon(Icons.logout),
                label: const Text("Logout"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable Profile Tile
class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(value),
    );
  }
}
