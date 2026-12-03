import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/api_exception.dart';
import 'upload_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  final _service = UploadService();

  File? _preview;
  String? _fotoUrl;
  Uint8List? _fotoBytes;
  double? _progress;

  static const _maxBytes = 2 * 1024 * 1024; // 2 MB

  Future<void> _pilihSumber() async {
    final sumber = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (sumber == null) return;

    final xfile = await _picker.pickImage(
      source: sumber,
    );
    if (xfile == null) return;

    final file = File(xfile.path);
    final ukuran = await file.length();
    if (ukuran > _maxBytes) {
      if (!mounted) return;
      final mb = (ukuran / (1024 * 1024)).toStringAsFixed(1);
      _snack('Ukuran foto $mb MB, maksimal 2 MB', error: true);
      return;
    }

    setState(() => _preview = file);
  }

  Future<void> _uploadImage(File imageFile) async {
    setState(() => _progress = 0);
    try {
      final url = await _service.uploadFoto(
        imageFile,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      final bytes = await imageFile.readAsBytes();
      if (!mounted) return;
      setState(() {
        _fotoUrl = url;
        _fotoBytes = bytes;
        _preview = null;
      });
      _snack('Foto profil berhasil diperbarui');
    } on ApiException catch (e) {
      if (mounted) _snack(e.message, error: true);
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  Widget _avatar() {
    const d = 120.0;
    if (_preview != null) {
      return ClipOval(
        child: Image.file(_preview!, width: d, height: d, fit: BoxFit.cover),
      );
    }
    if (_fotoBytes != null) {
      return ClipOval(
        child: Image.memory(_fotoBytes!, width: d, height: d, fit: BoxFit.cover),
      );
    }
    return CircleAvatar(
      radius: d / 2,
      backgroundImage: _fotoUrl != null ? NetworkImage(_fotoUrl!) : null,
      child: _fotoUrl == null ? const Icon(Icons.person, size: 56) : null,
    );
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sedangUpload = _progress != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Latihan 7.3 - Upload Foto')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              _avatar(),
              const SizedBox(height: 16),
              const Text(
                'Assyifa Renata',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Text(
                'assyifarenata2024-m@ubs.ac.id',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (sedangUpload) ...[
                LinearProgressIndicator(value: _progress),
                const SizedBox(height: 8),
                Text('Mengunggah ${(_progress! * 100).toStringAsFixed(0)}%'),
                const SizedBox(height: 16),
              ],
              if (_preview == null)
                FilledButton.icon(
                  onPressed: sedangUpload ? null : _pilihSumber,
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Ganti Foto'),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: sedangUpload
                            ? null
                            : () => setState(() => _preview = null),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed:
                            sedangUpload ? null : () => _uploadImage(_preview!),
                        child: const Text('Simpan'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}