import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final String userName;
  final VoidCallback onLogout;

  const ProfileScreen({Key? key, required this.userName, required this.onLogout}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PROFILE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CircleAvatar(
                radius: 64,
                backgroundColor: Color(0xFF18181B), // Zinc-900
                child: Icon(Icons.person, size: 64, color: Color(0xFFB3E600)), // Volt Green
              ),
              const SizedBox(height: 24),
              Text(
                userName,
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'PRO MEMBER',
                style: TextStyle(fontSize: 14, color: Color(0xFFA1A1AA), letterSpacing: 2.0, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 64),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color(0xFF27272A), width: 2), // Zinc-800
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text('LOG OUT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                onPressed: onLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
