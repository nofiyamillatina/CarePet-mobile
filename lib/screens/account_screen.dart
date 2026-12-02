import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/token_storage.dart';
import 'login_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storage = TokenStorage();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _whatsapp = TextEditingController();
  final _address = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await _storage.readProfile();
      _name.text = profile['name']?.toString() ?? '';
      _email.text = profile['email']?.toString() ?? '';
      _whatsapp.text = profile['whatsapp_number']?.toString() ?? '';
      _address.text = profile['address']?.toString() ?? '';
    } catch (_) {
      if (mounted) _showMessage('Profil lokal tidak dapat dibaca.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _storage.saveProfile({
        ...await _storage.readProfile(),
        'name': _name.text.trim(),
        'email': _email.text.trim(),
        'whatsapp_number': _whatsapp.text.trim(),
        'address': _address.text.trim(),
      });
      if (mounted) {
        _showMessage(
          'Profil tersimpan di perangkat. Backend belum menyediakan API pembaruan profil.',
        );
      }
    } catch (_) {
      if (mounted) _showMessage('Profil gagal disimpan di perangkat.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Sesi akun ini akan diakhiri pada perangkat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _logout();
  }

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    try {
      await AuthService(storage: _storage).logout();
    } catch (error) {
      // AuthService menghapus token lokal pada blok finally meski request gagal.
      if (mounted) _showMessage(error.toString());
    } finally {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      }
    }
  }

  Future<void> _showPasswordDialog() async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
  }

  String? _required(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label wajib diisi.' : null;

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email wajib diisi.';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())) {
      return 'Masukkan alamat email yang valid.';
    }
    return null;
  }

  String? _validateWhatsapp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor WhatsApp wajib diisi.';
    }
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8 || digits.length > 15) {
      return 'Nomor WhatsApp harus berisi 8–15 angka.';
    }
    return null;
  }

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _whatsapp.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Akun')),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Kelola profil Anda',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 6),
              const Text(
                'API pembaruan profil belum tersedia; perubahan profil disimpan di perangkat ini.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 20),
              const Text(
                'Profil pet owner',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _field(
                      'Nama lengkap',
                      _name,
                      validator: (value) => _required(value, 'Nama lengkap'),
                    ),
                    _field(
                      'Email',
                      _email,
                      keyboard: TextInputType.emailAddress,
                      validator: _validateEmail,
                    ),
                    _field(
                      'Nomor WhatsApp',
                      _whatsapp,
                      keyboard: TextInputType.phone,
                      validator: _validateWhatsapp,
                    ),
                    _field(
                      'Alamat',
                      _address,
                      lines: 2,
                      validator: (value) => _required(value, 'Alamat'),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xff2d2d2d),
                        ),
                        child: _saving
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('Simpan perubahan'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _showPasswordDialog,
                child: const Text('Ubah kata sandi'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _loggingOut ? null : _confirmLogout,
                icon: const Icon(Icons.logout),
                label: _loggingOut
                    ? const Text('Sedang keluar…')
                    : const Text('Keluar dari akun'),
              ),
            ],
          ),
  );

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType? keyboard,
    int lines = 1,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          maxLines: lines,
          decoration: InputDecoration(hintText: label),
          validator: validator,
        ),
      ],
    ),
  );
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();
  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _newPassword.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Ubah kata sandi'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _passwordField('Kata sandi lama', _current),
            _passwordField(
              'Kata sandi baru (minimal 8 karakter)',
              _newPassword,
              validator: (value) => value == null || value.length < 8
                  ? 'Kata sandi baru minimal 8 karakter.'
                  : null,
            ),
            _passwordField(
              'Konfirmasi kata sandi baru',
              _confirmation,
              validator: (value) => value != _newPassword.text
                  ? 'Konfirmasi kata sandi tidak sama.'
                  : null,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Tutup'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Kata sandi belum diubah. Backend belum menyediakan endpoint ganti kata sandi.',
              ),
            ),
          );
        },
        child: const Text('Simpan'),
      ),
    ],
  );

  Widget _passwordField(
    String label,
    TextEditingController controller, {
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      obscureText: true,
      decoration: InputDecoration(labelText: label),
      validator:
          validator ??
          (value) =>
              value == null || value.isEmpty ? '$label wajib diisi.' : null,
    ),
  );
}
