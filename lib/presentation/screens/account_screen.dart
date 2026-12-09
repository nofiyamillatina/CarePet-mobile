import 'package:flutter/material.dart';

import '../../core/carepet_design.dart';
import '../../core/session/session_events.dart';
import '../../domain/models/pet_owner_profile.dart';
import '../state/account_controller.dart';
import '../widgets/carepet_header.dart';
import 'login_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    required this.selectedTab,
    required this.onSelectTab,
  });

  final int selectedTab;
  final ValueChanged<int> onSelectTab;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _state = AccountController();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _whatsapp = TextEditingController();
  final _address = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    await _state.load();
    if (!mounted) return;
    _name.text = _state.profile.name;
    _email.text = _state.profile.email;
    _whatsapp.text = _state.profile.whatsappNumber;
    _address.text = _state.profile.address;
  }

  @override
  void dispose() {
    _state.dispose();
    _name.dispose();
    _email.dispose();
    _whatsapp.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await _state.save(
      PetOwnerProfile(
        name: _name.text.trim(),
        email: _email.text.trim(),
        whatsappNumber: _whatsapp.text.trim(),
        address: _address.text.trim(),
      ),
    );
    if (mounted && success) _showMessage(_state.message ?? 'Profil tersimpan.');
  }

  Future<void> _showChangePassword() async {
    await showDialog<void>(
      context: context,
      builder: (_) => _ChangePasswordDialog(controller: _state),
    );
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
    if (confirmed != true || !mounted) return;
    await _state.logout();
    if (!mounted) return;
    if (SessionEvents.instance.isExpired) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) => Column(
      children: [
        CarePetHeader(
          title: 'Akun',
          subtitle: 'Kelola profil Anda',
          selectedTab: widget.selectedTab,
          onSelectTab: widget.onSelectTab,
        ),
        Expanded(
          child: _state.isLoading
              ? const Center(child: CircularProgressIndicator(strokeWidth: 2.2))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: CarePetStyle.card(),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Profil pet owner',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: CarePetColors.ink,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _field(
                              'Nama lengkap',
                              _name,
                              validator: (value) =>
                                  _required(value, 'Nama lengkap'),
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
                            const SizedBox(height: 4),
                            FilledButton(
                              onPressed: _state.isSaving ? null : _save,
                              child: _state.isSaving
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: CarePetColors.white,
                                      ),
                                    )
                                  : const Text('Simpan perubahan'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _showChangePassword,
                      child: const Text('Ubah kata sandi'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _state.isLoggingOut ? null : _confirmLogout,
                      icon: const Icon(Icons.logout, size: 18),
                      label: _state.isLoggingOut
                          ? const Text('Sedang keluar…')
                          : const Text('Keluar dari akun'),
                    ),
                  ],
                ),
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
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: CarePetColors.ink,
          ),
        ),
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
  const _ChangePasswordDialog({required this.controller});
  final AccountController controller;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmation = TextEditingController();
  final _visible = <bool>[false, false, false];

  @override
  void dispose() {
    _current.dispose();
    _newPassword.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await widget.controller.changePassword(
      currentPassword: _current.text,
      newPassword: _newPassword.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.controller.message ??
              (success
                  ? 'Kata sandi berhasil diubah.'
                  : 'Kata sandi gagal diubah.'),
        ),
      ),
    );
    if (success) Navigator.pop(context);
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
            _passwordField('Kata sandi lama', _current, index: 0),
            _passwordField(
              'Kata sandi baru',
              _newPassword,
              index: 1,
              validator: (value) => value == null || value.length < 8
                  ? 'Kata sandi baru minimal 8 karakter.'
                  : null,
            ),
            _passwordField(
              'Konfirmasi kata sandi baru',
              _confirmation,
              index: 2,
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
      FilledButton(onPressed: _submit, child: const Text('Simpan')),
    ],
  );

  Widget _passwordField(
    String label,
    TextEditingController controller, {
    required int index,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      obscureText: !_visible[index],
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          tooltip: _visible[index]
              ? 'Sembunyikan kata sandi'
              : 'Tampilkan kata sandi',
          onPressed: () => setState(() => _visible[index] = !_visible[index]),
          icon: Icon(
            _visible[index]
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: CarePetColors.denim,
          ),
        ),
      ),
      validator:
          validator ??
          (value) =>
              value == null || value.isEmpty ? '$label wajib diisi.' : null,
    ),
  );
}
