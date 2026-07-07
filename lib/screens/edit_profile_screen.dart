import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'dart:typed_data';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/supabase_auth_service.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = SupabaseAuthService();
  final _picker = ImagePicker();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _savingText = false;
  bool _savingAvatar = false;

  late User _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _nameController.text = _currentUser.name;
    _phoneController.text = _currentUser.phoneNumber ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar(ImageSource src) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: src,
        imageQuality: 80,
        maxWidth: 1024,
      );
      if (file == null) return;
      final Uint8List bytes = await file.readAsBytes();
      final mime = file.mimeType ?? 'image/png';

      setState(() => _savingAvatar = true);
      final result = await _authService.uploadAvatar(
        userId: _currentUser.id,
        bytes: bytes,
        mime: mime,
      );
      if (!mounted) return;
      if (result['success'] == true) {
        setState(() {
          _currentUser = (result['user'] as User?) ?? _currentUser;
        });
        AppUtils.showSnackBar(context, 'Foto profil diperbarui');
      } else {
        AppUtils.showSnackBar(
          context,
          result['message']?.toString() ?? 'Gagal upload',
          isError: true,
        );
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(context, 'Error: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _savingAvatar = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final newName = _nameController.text.trim();
    final newPhone = _phoneController.text.trim();
    if (newName == _currentUser.name &&
        (newPhone.isEmpty ? null : newPhone) == _currentUser.phoneNumber) {
      AppUtils.showSnackBar(context, 'Tidak ada perubahan');
      return;
    }

    setState(() => _savingText = true);
    final result = await _authService.updateProfile(
      userId: _currentUser.id,
      name: newName,
      phoneNumber: newPhone.isEmpty ? null : newPhone,
    );
    if (!mounted) return;
    setState(() => _savingText = false);

    if (result['success'] == true) {
      final updated = (result['user'] as User?) ?? _currentUser;
      setState(() => _currentUser = updated);
      AppUtils.showSnackBar(context, 'Profil berhasil diperbarui');
      Navigator.of(context).pop(_currentUser);
    } else {
      AppUtils.showSnackBar(
        context,
        result['message']?.toString() ?? 'Gagal update',
        isError: true,
      );
    }
  }

  Future<void> _confirmRemoveAvatar() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus foto profil?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _savingAvatar = true);
    try {
      final res = await _authService.updateProfile(
        userId: _currentUser.id,
      );
      // langsung null-kan via update manual karena updateProfile tidak support
      // set null pada optional field tanpa value:
      await supabase.Supabase.instance.client
          .from('profiles')
          .update({'avatar_url': null})
          .eq('id', _currentUser.id);
      if (!mounted) return;
      setState(() {
        _currentUser = _currentUser.copyWithClearAvatar();
      });
      AppUtils.showSnackBar(context, 'Foto profil dihapus');
      res;
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(context, 'Gagal: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _savingAvatar = false);
    }
  }

  Widget _buildAvatar() {
    final url = _currentUser.avatarUrl;
    final placeholder = Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        color: kPrimaryLightColor,
        borderRadius: BorderRadius.circular(55),
      ),
      child: Center(
        child: Text(
          _currentUser.name.isNotEmpty
              ? _currentUser.name[0].toUpperCase()
              : '?',
          style: const TextStyle(
            color: kPrimaryColor,
            fontSize: 40,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
    if (url == null || url.isEmpty) return placeholder;
    return ClipOval(
      child: Image.network(
        url,
        width: 110,
        height: 110,
        fit: BoxFit.cover,
        loadingBuilder: (c, child, p) =>
            p == null ? child : placeholder,
        errorBuilder: (c, e, s) => placeholder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                children: [
                  _buildAvatar(),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: _savingAvatar
                          ? null
                          : () => _showAvatarSheet(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: kPrimaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: _savingAvatar
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(
                                      Colors.white),
                                ),
                              )
                            : const Icon(Icons.camera_alt,
                                color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_currentUser.avatarUrl != null &&
                  _currentUser.avatarUrl!.isNotEmpty)
                TextButton.icon(
                  onPressed: _savingAvatar ? null : _confirmRemoveAvatar,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Hapus foto'),
                ),
              const SizedBox(height: kLargePadding),

              CustomTextField(
                label: 'Nama Lengkap',
                hint: 'Masukkan nama lengkap',
                controller: _nameController,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
              CustomTextField(
                label: 'Nomor Telepon',
                hint: 'Masukkan nomor telepon',
                controller: _phoneController,
                inputType: TextInputType.phone,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return null; // telepon boleh kosong
                  }
                  if (!AppUtils.isValidPhoneNumber(v.trim())) {
                    return 'No. telepon tidak valid (10-13 digit)';
                  }
                  return null;
                },
              ),

              Card(
                color: Colors.grey.shade100,
                child: ListTile(
                  leading: const Icon(Icons.lock_outline, size: 20),
                  title: const Text(
                    'Email & Username tidak dapat diubah',
                    style: TextStyle(fontSize: 13),
                  ),
                  subtitle: Text(
                    'Untuk mengubah, hubungi admin.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              const SizedBox(height: kLargePadding),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Simpan',
                  onPressed: _save,
                  isLoading: _savingText,
                ),
              ),
              const SizedBox(height: kDefaultPadding),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Batal',
                  isOutlined: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAvatarSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(context);
                _pickAvatar(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.pop(context);
                _pickAvatar(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }
}
