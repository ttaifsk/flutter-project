import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'add_reading_screen.dart';
import 'history_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> logout(BuildContext context) async {
    await SupabaseService.instance.logout();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Health Overview',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            shadows: [
              Shadow(
                blurRadius: 6,
                offset: Offset(0, 2),
                color: Colors.black26,
              ),
            ],
          ),
        ),
        centerTitle: true,
        elevation: 4, // شادو خفيف للـ AppBar
        actions: [
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              const Icon(
                Icons.analytics,
                size: 70, // كبّرنا الأيقونة شوي
                color: Color.fromARGB(255, 180, 159, 216),
              ),

              const SizedBox(height: 16),

              const Text(
                "Welcome Back",
                style: TextStyle(
                  fontSize: 26, // أكبر
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      blurRadius: 6,
                      offset: Offset(0, 2),
                      color: Colors.black26,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55, // 🔥 زر أكبر
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add, size: 22),
                  label: const Text(
                    'Add Reading',
                    style: TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    elevation: 6, // شادو
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddReadingScreen(),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 55, // 🔥 زر أكبر
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.history, size: 22),
                  label: const Text(
                    'View History',
                    style: TextStyle(fontSize: 16),
                  ),
                  style: OutlinedButton.styleFrom(
                    elevation: 4, // شادو خفيف
                    shadowColor: Colors.black26,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HistoryScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}