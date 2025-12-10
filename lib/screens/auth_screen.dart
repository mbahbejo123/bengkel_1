// lib/screens/auth_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

enum AuthMode { login, register }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthMode _authMode = AuthMode.login;
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  void _switchAuthMode() {
    setState(() {
      if (_authMode == AuthMode.login) {
        _authMode = AuthMode.register;
      } else {
        _authMode = AuthMode.login;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isLoading = true;
    });

    final provider = Provider.of<AppProvider>(context, listen: false);
    bool success = false;
    String message = '';

    try {
      if (_authMode == AuthMode.login) {
        success = await provider.login(_emailController.text, _passwordController.text);
        message = success ? 'Login Berhasil!' : 'Login Gagal. Cek kredensial Anda.';
      } else {
        success = await provider.register(_emailController.text, _passwordController.text);
        message = success ? 'Registrasi Berhasil & Langsung Login!' : 'Registrasi Gagal.';
      }
    } catch (error) {
      message = 'Terjadi Kesalahan: $error';
    }

    setState(() {
      _isLoading = false;
    });

    // Tampilkan notifikasi jika login gagal atau registrasi gagal
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_authMode == AuthMode.login ? 'Login Bengkel App' : 'Daftar Akun Baru'),
        backgroundColor: Colors.indigo,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25.0),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Email Field
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: 'Email/Username', prefixIcon: Icon(Icons.person)),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) => value!.isEmpty ? 'Masukkan email/username' : null,
                    ),
                    const SizedBox(height: 10),

                    // Password Field
                    TextFormField(
                      controller: _passwordController,
                      decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock)),
                      obscureText: true,
                      validator: (value) {
                        if (value!.isEmpty || value.length < 3) {
                          return 'Password minimal 3 karakter';
                        }
                        return null;
                      },
                    ),

                    // Confirm Password Field (Hanya untuk Register)
                    if (_authMode == AuthMode.register)
                      TextFormField(
                        controller: _confirmPasswordController,
                        decoration: const InputDecoration(labelText: 'Konfirmasi Password', prefixIcon: Icon(Icons.lock_reset)),
                        obscureText: true,
                        validator: _authMode == AuthMode.register
                            ? (value) {
                                if (value != _passwordController.text) {
                                  return 'Password tidak cocok!';
                                }
                                return null;
                              }
                            : null,
                      ),
                    const SizedBox(height: 30),

                    _isLoading
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.indigo,
                              minimumSize: const Size(double.infinity, 50),
                            ),
                            child: Text(
                              _authMode == AuthMode.login ? 'LOGIN' : 'DAFTAR',
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                    const SizedBox(height: 15),

                    TextButton(
                      onPressed: _switchAuthMode,
                      child: Text(
                        _authMode == AuthMode.login ? 'Belum punya akun? Daftar Sekarang' : 'Sudah punya akun? Login',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}