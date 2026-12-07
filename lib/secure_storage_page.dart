import 'package:flutter/material.dart';

import 'token_store.dart';

/// Demo: simpan, baca, dan hapus token di secure storage.
///
/// Tutup app lalu buka lagi: token tetap ada karena tersimpan di
/// Keystore (Android) / Keychain (iOS), bukan di memori.
class SecureStoragePage extends StatefulWidget {
  const SecureStoragePage({super.key, this.store});

  /// Bisa diganti saat testing.
  final TokenStore? store;

  @override
  State<SecureStoragePage> createState() => _SecureStoragePageState();
}

class _SecureStoragePageState extends State<SecureStoragePage> {
  late final TokenStore _store = widget.store ?? TokenStore();
  final _controller = TextEditingController();

  String? _savedToken;
  bool _reveal = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final token = await _guard(_store.read);
    if (!mounted) return;
    setState(() {
      _savedToken = token;
      _loading = false;
    });
  }

  /// Menjalankan operasi storage dan menampilkan error jika gagal.
  Future<T?> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      if (mounted) _toast('Gagal: $e');
      return null;
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    final token = _controller.text.trim();
    if (token.isEmpty) {
      _toast('Token tidak boleh kosong');
      return;
    }
    await _guard(() => _store.save(token));
    _controller.clear();
    await _refresh();
    if (mounted) _toast('Token disimpan');
  }

  Future<void> _delete() async {
    await _guard(_store.delete);
    await _refresh();
    if (mounted) _toast('Token dihapus');
  }

  String _display(String token) =>
      _reveal ? token : '•' * token.length.clamp(8, 24);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final saved = _savedToken;

    return Scaffold(
      appBar: AppBar(title: const Text('Secure Storage')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Token (mis. JWT / API key)',
              prefixIcon: Icon(Icons.key),
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.lock),
                  label: const Text('Simpan'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: saved == null ? null : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              saved == null ? Icons.lock_open : Icons.lock,
                              color: saved == null
                                  ? theme.colorScheme.outline
                                  : theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              saved == null ? 'Kosong' : 'Tersimpan',
                              style: theme.textTheme.titleMedium,
                            ),
                            const Spacer(),
                            if (saved != null)
                              IconButton(
                                tooltip: _reveal ? 'Sembunyikan' : 'Tampilkan',
                                icon: Icon(
                                  _reveal
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: () =>
                                    setState(() => _reveal = !_reveal),
                              ),
                          ],
                        ),
                        if (saved != null) ...[
                          const SizedBox(height: 8),
                          SelectableText(
                            _display(saved),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tutup app lalu buka lagi. Token tetap ada karena disimpan '
            'terenkripsi di Keystore (Android) / Keychain (iOS).',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
