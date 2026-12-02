
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../widgets/weathersip_logo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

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

  static const Color primaryColor = Color(0xFF287F9B);
  static const Color darkColor = Color(0xFF244653);
  static const Color backgroundColor = Color(0xFFEAF8FC);
  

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
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
  Future<void> _register() async {
  // Validasi nama.
  if (_nameController.text.trim().isEmpty) {
    _showError('Nama lengkap wajib diisi.');
    return;
  }
  

  // Validasi username.
  if (!_isValidUsername(_usernameController.text)) {
    _showError(
      'Username harus terdiri dari 3-20 karakter '
      'berupa huruf, angka, atau underscore.',
    );
    return;
  }

  // Validasi Gmail.
  if (!_isValidGmail(_emailController.text)) {
    _showError('Gunakan alamat email dengan domain @gmail.com.');
    return;
  }

  // Validasi password.
  if (!_isPasswordValid) {
    _showError('Password belum memenuhi semua ketentuan.');
    return;
  }

  // Validasi konfirmasi password.
  if (_confirmPasswordController.text != _passwordController.text) {
    _showError('Konfirmasi password tidak sama.');
    return;
  }

  setState(() {
    _isLoading = true;
  });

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

  Widget _buildInputField({
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onChanged: onChanged,
      style: const TextStyle(
        color: darkColor,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Color(0xFF9BAEB6),
          fontSize: 14,
        ),
        prefixIcon: Icon(
          icon,
          color: primaryColor,
          size: 21,
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(
            color: Color(0xFFD9EAF0),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(
            color: primaryColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: darkColor,
      ),
    );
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
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // BACKGROUND DECORATION
          Positioned.fill(
            child: CustomPaint(
              painter: _RegisterBackgroundPainter(),
            ),
          ),

          // MAIN CONTENT
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 20,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 40,
                      maxWidth: 430,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 10),

                        // BACK BUTTON
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: darkColor,
                              size: 26,
                            ),
                          ),
                        ),

                        const SizedBox(height: 5),

                        // WEATHER SIP LOGO
                        const Center(
                          child: WeatherSipLogo(size: 125),
                        ),

                        const SizedBox(height: 10),

                        // APP NAME
                        RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 31,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                            children: [
                              TextSpan(
                                text: 'Weather',
                                style: TextStyle(
                                  color: darkColor,
                                ),
                              ),
                              TextSpan(
                                text: 'Sip',
                                style: TextStyle(
                                  color: Color(0xFF2AA8D6),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // TITLE
                        const Text(
                          'Create Your Account',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: darkColor,
                          ),
                        ),

                        const SizedBox(height: 9),

                        const Text(
                          'Start your journey to healthier hydration habits!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF6E929F),
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 28),

                        // NAME
                        _buildLabel('Full Name'),

                        const SizedBox(height: 9),

                        _buildInputField(
                          hint: 'Enter your name',
                          controller: _nameController,
                          icon: Icons.person_outline_rounded,
                        ),

                        const SizedBox(height: 18),

                        // EMAIL
                        _buildLabel('Email Address'),

                        const SizedBox(height: 9),

                        _buildInputField(
                          hint: 'Enter your email',
                          controller: _emailController,
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 18),

                        // USERNAME
                        _buildLabel('Username'),

                        const SizedBox(height: 9),

                        _buildInputField(
                          hint: 'Create a username (3-20 characters)',
                          controller: _usernameController,
                          icon: Icons.alternate_email_rounded,
                        ),

                        const SizedBox(height: 18),

                        // PASSWORD
                        _buildLabel('Password'),

                        const SizedBox(height: 9),

                        _buildInputField(
                          hint: 'Create a password',
                          controller: _passwordController,
                          icon: Icons.lock_outline_rounded,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: const Color(0xFF8CA4AE),
                            ),
                          ),
                          onChanged: (_) {
                            setState(() {});
                          },
                                                ),

                        const SizedBox(height: 12),

                        // PASSWORD REQUIREMENTS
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
                          'Minimal 1 karakter khusus',
                          _hasSpecialCharacter,
                        ),
                        _passwordRequirement(
                          'Tidak boleh mengandung spasi',
                          _hasNoSpaces,
                        ),

                        const SizedBox(height: 18),

                        // CONFIRM PASSWORD
                        _buildLabel('Confirm Password'),

                        const SizedBox(height: 9),

                        _buildInputField(
                          hint: 'Confirm your password',
                          controller: _confirmPasswordController,
                          icon: Icons.lock_outline_rounded,
                          obscureText: _obscureConfirmPassword,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword =
                                    !_obscureConfirmPassword;
                              });
                            },
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: const Color(0xFF8CA4AE),
                            ),
                          ),
                          onChanged: (_) {
                            setState(() {});
                          },
                        ),

                        const SizedBox(height: 28),

                        // REGISTER BUTTON

                        // REGISTER BUTTON
                        SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 3,
                              shadowColor:
                                  primaryColor.withValues(alpha: 0.25),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 23,
                                    height: 23,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Text(
                                    'Create Account',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        // LOGIN NAVIGATION
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Already have an account? ',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF6E929F),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: const Text(
                                'Login',
                                style: TextStyle(
                                  color: Color(0xFF168DBE),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 45),

                        // FOOTER
                        const Text(
                          'WEATHERSIP  •  STAY HYDRATED',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6DABBF),
                          ),
                        ),

                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// BACKGROUND WAVES
class _RegisterBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final wave1 = Path()
      ..moveTo(0, size.height * 0.87)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.81,
        size.width * 0.55,
        size.height * 0.94,
        size.width,
        size.height * 0.84,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      wave1,
      Paint()..color = const Color(0xFFB9EAF8),
    );

    final wave2 = Path()
      ..moveTo(0, size.height * 0.93)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.85,
        size.width * 0.70,
        size.height * 0.98,
        size.width,
        size.height * 0.90,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      wave2,
      Paint()..color = const Color(0xFF91D8EF),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
