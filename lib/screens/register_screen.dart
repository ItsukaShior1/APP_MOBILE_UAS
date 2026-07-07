import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../widgets/custom_widgets.dart';
import '../services/supabase_auth_service.dart';
import '../utils/app_utils.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _departmentController = TextEditingController();
  final _authService = SupabaseAuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      AppUtils.showSnackBar(
        context,
        'Password tidak cocok',
        isError: true,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _authService.signUp(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        phoneNumber: _phoneController.text.trim(),
        department: _departmentController.text.trim(),
      );

      if (mounted) {
        if (result['success']) {
          AppUtils.showSnackBar(context, 'Registrasi berhasil. Silakan login.');
          Navigator.of(context).pop();
        } else {
          AppUtils.showSnackBar(
            context,
            result['message'],
            isError: true,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'Terjadi kesalahan',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Akun'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kDefaultPadding),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                CustomTextField(
                  label: 'Nama Lengkap',
                  hint: 'Masukkan nama lengkap',
                  controller: _nameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                CustomTextField(
                  label: 'Email',
                  hint: 'Masukkan email',
                  controller: _emailController,
                  inputType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email tidak boleh kosong';
                    }
                    if (!AppUtils.isValidEmail(value)) {
                      return 'Format email tidak valid';
                    }
                    return null;
                  },
                ),
                CustomTextField(
                  label: 'Username',
                  hint: 'Masukkan username (3-20 karakter)',
                  controller: _usernameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Username tidak boleh kosong';
                    }
                    if (!AppUtils.isValidUsername(value)) {
                      return 'Username harus 3-20 karakter';
                    }
                    return null;
                  },
                ),
                CustomTextField(
                  label: 'Password',
                  hint: 'Masukkan password (minimum 6 karakter)',
                  controller: _passwordController,
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password tidak boleh kosong';
                    }
                    if (!AppUtils.isValidPassword(value)) {
                      return 'Password minimal 6 karakter';
                    }
                    return null;
                  },
                ),
                CustomTextField(
                  label: 'Konfirmasi Password',
                  hint: 'Masukkan password lagi',
                  controller: _confirmPasswordController,
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Konfirmasi password tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                CustomTextField(
                  label: 'Nomor Telepon',
                  hint: 'Masukkan nomor telepon',
                  controller: _phoneController,
                  inputType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nomor telepon tidak boleh kosong';
                    }
                    if (!AppUtils.isValidPhoneNumber(value)) {
                      return 'Nomor telepon tidak valid (10-13 digit)';
                    }
                    return null;
                  },
                ),
                CustomTextField(
                  label: 'Departemen (Opsional)',
                  hint: 'Masukkan departemen',
                  controller: _departmentController,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: CustomButton(
                    text: 'Daftar',
                    onPressed: _handleRegister,
                    isLoading: _isLoading,
                  ),
                ),
                const SizedBox(height: kDefaultPadding),
                Container(
                  padding: const EdgeInsets.all(kSmallPadding),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.amber.shade800, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pengguna baru otomatis terdaftar sebagai User. Hubungi admin untuk perubahan role.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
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