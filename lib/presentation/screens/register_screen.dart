import 'package:flutter/material.dart';

import '../../core/carepet_design.dart';
import '../state/auth_controller.dart';
import 'main_shell.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _whatsapp = TextEditingController(),
      _password = TextEditingController(),
      _confirmation = TextEditingController();
  final _state = AuthController();
  bool _passwordVisible = false;
  bool _confirmationVisible = false;
  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    final success = await _state.register(
      name: _name.text.trim(),
      email: _email.text.trim(),
      whatsappNumber: _whatsapp.text.trim(),
      password: _password.text,
      passwordConfirmation: _confirmation.text,
    );
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (_) => false,
      );
    } else if (_state.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_state.error!)));
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _whatsapp, _password, _confirmation]) {
      c.dispose();
    }
    _state.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label wajib diisi.' : null;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) => Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: CarePetStyle.card(),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: CarePetColors.softCallout,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.pets,
                            size: 30,
                            color: CarePetColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'CarePet',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: CarePetColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Daftar Akun',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: CarePetColors.dusk,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Buat akun untuk booking grooming dan penitipan hewan Anda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: CarePetColors.denim,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _field(
                        'Nama lengkap',
                        _name,
                        hint: 'Masukkan nama lengkap',
                        validator: (v) => _required(v, 'Nama'),
                      ),
                      _field(
                        'Email',
                        _email,
                        hint: 'nama@email.com',
                        type: TextInputType.emailAddress,
                        validator: (v) => v == null || !v.contains('@')
                            ? 'Masukkan email yang valid.'
                            : null,
                      ),
                      _field(
                        'Nomor WhatsApp',
                        _whatsapp,
                        hint: 'Contoh: 081234567890',
                        type: TextInputType.phone,
                        validator: (v) => _required(v, 'Nomor WhatsApp'),
                      ),
                      _field(
                        'Kata sandi',
                        _password,
                        hint: 'Buat kata sandi',
                        secret: true,
                        visible: _passwordVisible,
                        onToggleVisibility: () => setState(
                          () => _passwordVisible = !_passwordVisible,
                        ),
                        helper: 'Gunakan minimal 8 karakter.',
                        validator: (v) => v == null || v.length < 8
                            ? 'Kata sandi minimal 8 karakter.'
                            : null,
                      ),
                      _field(
                        'Konfirmasi kata sandi',
                        _confirmation,
                        hint: 'Ulangi kata sandi',
                        secret: true,
                        visible: _confirmationVisible,
                        onToggleVisibility: () => setState(
                          () => _confirmationVisible = !_confirmationVisible,
                        ),
                        validator: (v) => v != _password.text
                            ? 'Konfirmasi kata sandi tidak sama.'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: _state.isLoading ? null : _register,
                        child: _state.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: CarePetColors.white,
                                ),
                              )
                            : const Text('Daftar akun'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _state.isLoading
                            ? null
                            : () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                              ),
                        child: const Text('Sudah memiliki akun? Masuk'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    String? helper,
    bool secret = false,
    bool visible = false,
    VoidCallback? onToggleVisibility,
    TextInputType? type,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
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
          obscureText: secret && !visible,
          keyboardType: type,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: secret
                ? IconButton(
                    tooltip: visible
                        ? 'Sembunyikan kata sandi'
                        : 'Tampilkan kata sandi',
                    onPressed: onToggleVisibility,
                    icon: Icon(
                      visible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: CarePetColors.denim,
                    ),
                  )
                : null,
          ),
          validator: validator,
        ),
        if (helper != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              helper,
              style: const TextStyle(fontSize: 12, color: CarePetColors.denim),
            ),
          ),
      ],
    ),
  );
}
