import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/prefs_service.dart';

const _slides = [
  (
    Icons.save_rounded,
    'Data Tersimpan',
    'Preferensi dan sesi Anda tetap ada walau aplikasi ditutup.',
  ),
  (
    Icons.cloud_off_rounded,
    'Bisa Offline',
    'Aplikasi tetap berguna saat tidak ada koneksi internet.',
  ),
  (
    Icons.lock_rounded,
    'Aman',
    'Data sensitif disimpan terenkripsi di perangkat.',
  ),
];

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  bool get _terakhir => _index == _slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _selesai() async {
    await PrefsService.setOnboardingDone(); // simpan flag
    if (!mounted) return;
    context.go('/login');
  }

  void _lanjut() {
    _controller.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _selesai,
                child: const Text('Lewati'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final (ikon, judul, teks) = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(ikon, size: 120, color: scheme.primary),
                        const SizedBox(height: 32),
                        Text(
                          judul,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 12),
                        Text(teks, textAlign: TextAlign.center),
                      ],
                    ),
                  );
                },
              ),
            ),
            // indikator titik
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(4),
                    width: i == _index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index
                          ? scheme.primary
                          : scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _terakhir ? _selesai : _lanjut,
                  child: Text(_terakhir ? 'Mulai' : 'Lanjut'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}