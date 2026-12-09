import 'package:flutter/material.dart';

import '../../core/carepet_design.dart';
import '../state/auth_controller.dart';
import 'main_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.sessionExpired = false});
  final bool sessionExpired;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _state = AuthController();
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
    if (widget.sessionExpired) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _message('Sesi Anda telah berakhir. Silakan masuk kembali.');
        }
      });
    }
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    final success = await _state.login(
      email: _email.text.trim(),
      password: _password.text,
    );
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (_) => false,
      );
    } else if (_state.error != null) {
      _message(_state.error!);
    }
  }

  void _message(String value) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) => Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: CarePetStyle.card(color: CarePetColors.alabaster),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 32),
                      Container(
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.pets,
                          size: 48,
                          color: CarePetColors.dusk,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'CarePet',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Perawatan Hewan Lebih Terencana',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          letterSpacing: .2,
                          color: CarePetColors.dusk,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Cek kuota grooming & penitipan. Ajukan booking tanpa menunggu chat.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: CarePetColors.dusk),
                      ),
                      const SizedBox(height: 30),
                      const Text('Email'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'nama@email.com',
                        ),
                        validator: (v) => v == null || !v.contains('@')
                            ? 'Masukkan email yang valid.'
                            : null,
                      ),
                      const SizedBox(height: 22),
                      const Text('Kata sandi'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _password,
                        obscureText: !_passwordVisible,
                        decoration: InputDecoration(
                          hintText: 'Kata sandi',
                          suffixIcon: IconButton(
                            tooltip: _passwordVisible
                                ? 'Sembunyikan kata sandi'
                                : 'Tampilkan kata sandi',
                            onPressed: () => setState(
                              () => _passwordVisible = !_passwordVisible,
                            ),
                            icon: Icon(
                              _passwordVisible
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                        validator: (v) => v == null || v.isEmpty
                            ? 'Kata sandi wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 26),
                      FilledButton(
                        onPressed: _state.isLoading ? null : _login,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          backgroundColor: CarePetColors.dusk,
                        ),
                        child: _state.isLoading
                            ? const CircularProgressIndicator(
                                color: CarePetColors.alabaster,
                              )
                            : const Text('Masuk ke CarePet'),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: _state.isLoading
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterScreen(),
                                ),
                              ),
                        child: const Text('Belum memiliki akun? Daftar akun'),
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
}
