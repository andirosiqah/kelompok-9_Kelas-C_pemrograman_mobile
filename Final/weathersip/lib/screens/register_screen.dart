import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/user_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Validasi Gmail.
  bool _isValidGmail(String email) {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@gmail\.com$',
    ).hasMatch(email.trim());
  }

  // Validasi username.
  bool _isValidUsername(String username) {
    return RegExp(
      r'^[a-zA-Z0-9_]{3,20}$',
    ).hasMatch(username.trim());
  }

  // Validasi password.
  bool get _hasMinLength =>
      _passwordController.text.length >= 8;

  bool get _hasUppercase =>
      RegExp(r'[A-Z]').hasMatch(_passwordController.text);

  bool get _hasLowercase =>
      RegExp(r'[a-z]').hasMatch(_passwordController.text);

  bool get _hasNumber =>
      RegExp(r'[0-9]').hasMatch(_passwordController.text);

  bool get _hasSpecialCharacter =>
      RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=]')
          .hasMatch(_passwordController.text);

  bool get _hasNoSpaces =>
      !RegExp(r'\s').hasMatch(_passwordController.text);

  bool get _isPasswordValid =>
      _hasMinLength &&
      _hasUppercase &&
      _hasLowercase &&
      _hasNumber &&
      _hasSpecialCharacter &&
      _hasNoSpaces;

  // Menampilkan indikator persyaratan password.
  Widget _passwordRequirement(String text, bool isValid) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Icon(
            isValid ? Icons.check_circle : Icons.cancel_outlined,
            size: 16,
            color: isValid ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isValid ? Colors.green : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // Membersihkan akun Firebase jika penyimpanan profil gagal.
  Future<void> _cleanupAuthUser(User user) async {
    try {
      await user.delete();
    } catch (_) {
      try {
        await _authService.logout();
      } catch (_) {
        // Tidak melakukan apa pun jika logout juga gagal.
      }
    }
  }

  // Proses registrasi.
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    User? createdUser;

    try {
      final email = _emailController.text.trim().toLowerCase();
      final username = _usernameController.text.trim();

      // Membuat akun Firebase Authentication.
      final credential = await _authService.register(
        email: email,
        password: _passwordController.text,
      );

      createdUser = credential.user;

      if (createdUser == null) {
        throw Exception('Gagal membuat akun pengguna.');
      }

      // Menyimpan profil dan mengklaim username di Firestore.
      try {
        await _userService.createUserProfile(
          uid: createdUser.uid,
          name: _nameController.text.trim(),
          email: email,
          username: username,
        );
      } catch (_) {
        // Jika penyimpanan profil gagal, hapus akun Auth
        // agar tidak meninggalkan akun tanpa profil.
        await _cleanupAuthUser(createdUser);
        rethrow;
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registrasi berhasil!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } on UsernameAlreadyTakenException {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Username sudah digunakan. Silakan pilih username lain.',
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = 'Registrasi gagal. Silakan coba lagi.';

      if (e.code == 'email-already-in-use') {
        message = 'Email sudah terdaftar.';
      } else if (e.code == 'weak-password') {
        message = 'Password terlalu lemah.';
      } else if (e.code == 'invalid-email') {
        message = 'Format email tidak valid.';
      } else if (e.code == 'operation-not-allowed') {
        message = 'Registrasi email/password belum diaktifkan.';
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Lengkapi informasi berikut untuk membuat akun WeatherSip.',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 24),

                // Nama lengkap.
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama lengkap wajib diisi.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Username.
                TextFormField(
                  controller: _usernameController,
                  textCapitalization: TextCapitalization.none,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: 'Contoh: raihan_01',
                    prefixIcon: Icon(Icons.alternate_email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Username wajib diisi.';
                    }

                    if (!_isValidUsername(value)) {
                      return 'Gunakan 3-20 karakter: huruf, angka, atau _.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Email.
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'nama@gmail.com',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email wajib diisi.';
                    }

                    if (!_isValidGmail(value)) {
                      return 'Gunakan alamat email dengan domain @gmail.com.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Password.
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  onChanged: (_) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password wajib diisi.';
                    }

                    if (!_isPasswordValid) {
                      return 'Password belum memenuhi semua ketentuan.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 12),

                const Text(
                  'Ketentuan password:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 8),

                _passwordRequirement(
                  'Minimal 8 karakter',
                  _hasMinLength,
                ),

                _passwordRequirement(
                  'Minimal 1 huruf besar (A-Z)',
                  _hasUppercase,
                ),

                _passwordRequirement(
                  'Minimal 1 huruf kecil (a-z)',
                  _hasLowercase,
                ),

                _passwordRequirement(
                  'Minimal 1 angka (0-9)',
                  _hasNumber,
                ),

                _passwordRequirement(
                  'Minimal 1 karakter khusus (!@#\$% dan lainnya)',
                  _hasSpecialCharacter,
                ),

                _passwordRequirement(
                  'Tidak boleh mengandung spasi',
                  _hasNoSpaces,
                ),

                const SizedBox(height: 16),

                // Konfirmasi password.
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi Password',
                    prefixIcon: const Icon(Icons.lock_reset),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword =
                              !_obscureConfirmPassword;
                        });
                      },
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Konfirmasi password wajib diisi.';
                    }

                    if (value != _passwordController.text) {
                      return 'Konfirmasi password tidak sama.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Tombol register.
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Register'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}