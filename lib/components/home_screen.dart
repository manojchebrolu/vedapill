import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vedapill1/components/predict_page.dart';
import 'package:vedapill1/services/auth_service.dart';
import 'package:vedapill1/services/medicine_service.dart';
import '../provider/auth_provider.dart';
import '../utils/shared_prefs.dart';
import 'login_screen.dart';
import 'addMedicine_screen.dart';
import 'medicine_list_screen.dart';
import 'reminder_screen.dart';
import 'profile_screen.dart';
import 'dart:convert';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MedicineService medicineService=MedicineService();
  int _currentIndex = 0;
  Map<String, int> stats = {
    'pending': 1,
    'taken': 2,
    'ignored': 0,
    'total': 5
  };
  bool _loadingStats = false;

  @override
  void initState() {
    super.initState();

  }

  Future<void> _loadStats() async {
    setState(() => _loadingStats = true);
    final bool res =  medicineService.getTodayDetails();
    if (res) {
      final data = jsonDecode({
        'pending': 1,
        'taken': 2,
        'ignored': 3,
        'total': 6
      } as String);
      stats = {
        'pending': data['pending'] ?? 0,
        'taken': data['taken'] ?? 0,
        'ignored': data['ignored'] ?? 0,
        'total': data['total'] ?? 0,
      };
    }
    setState(() => _loadingStats = false);
  }

  void _logout() async {
    await Prefs.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  // ---------- HOME DASHBOARD ----------
  Widget _homeTab() {
    return RefreshIndicator(
      onRefresh: _loadStats,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Today's Overview",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          if (_loadingStats)
            const Center(child: CircularProgressIndicator())
          else
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _statCard("Total", stats['total']!, Icons.medical_services),
                _statCard("Pending", stats['pending']!, Icons.hourglass_bottom),
                _statCard("Taken", stats['taken']!, Icons.check_circle),
                _statCard("Ignored", stats['ignored']!, Icons.cancel),
              ],
            ),

          const SizedBox(height: 24),
          Card(
            elevation: 3,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: _logout,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, int value, IconData icon) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(
              "$value",
              style:
              const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  List<Widget> get _tabs => [
    _homeTab(),
    const PredictionScreen(),
    const ReminderScreen(),
    const MedicineListScreen(),
    const PredictMedicinePage(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    print(user?.name);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Medicine Reminder"),
        centerTitle: true,
      ),
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).primaryColor,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline), label: 'Add'),
          BottomNavigationBarItem(
              icon: Icon(Icons.alarm), label: 'Reminders'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Medicines'),
          BottomNavigationBarItem(
              icon: Icon(Icons.medical_information), label: 'Disease'),
          BottomNavigationBarItem(
              icon: Icon(Icons.people_rounded), label: 'Profile'),
        ],
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
