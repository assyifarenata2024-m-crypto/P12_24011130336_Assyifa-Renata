import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../main.dart';
import '../services/prefs_service.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _logout(BuildContext context) async {
    await PrefsService.clearSession();
    if (!context.mounted) return;
    context.go('/login');
  }

  Future<void> _reset(BuildContext context) async {
    await PrefsService.resetAll();
    themeNotifier.value = ThemeMode.light;
    if (!context.mounted) return;
    context.go('/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final nama = PrefsService.getUsername() ?? '-';
    final loginAt = PrefsService.getLoginAt();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              child: Text(
                nama[0].toUpperCase(),
                style: const TextStyle(fontSize: 32),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Halo, $nama!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (loginAt != null)
              Text('Login sejak ${loginAt.toLocal()}'.split('.').first),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SwitchListTile(
                title: const Text('Mode Gelap'),
                subtitle: const Text('Simpan preferensi tema aplikasi'),
                secondary: const Icon(Icons.dark_mode),
                value: themeNotifier.value == ThemeMode.dark,
                onChanged: (val) async {
                  await PrefsService.setDarkMode(val);
                  themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                },
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => _reset(context),
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset semua data (uji ulang)'),
            ),
          ],
        ),
      ),
    );
  }
}