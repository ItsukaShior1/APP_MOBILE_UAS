import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/supabase_ticket_service.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';

class CreateTicketScreen extends StatefulWidget {
  final User user;

  const CreateTicketScreen({
    super.key,
    required this.user,
  });

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();
  final _ticketService = SupabaseTicketService();

  bool _isLoading = false;
  // Simpan bytes langsung (bukan File) -> preview instant, gak ada path invalid
  final List<Uint8List> _selectedImageBytes = [];
  final List<String> _selectedImageNames = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _addImageFromSource(ImageSource source) async {
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (picked == null) return;

      final Uint8List bytes = await picked.readAsBytes();
      setState(() {
        _selectedImageBytes.add(bytes);
        _selectedImageNames.add(picked.name);
      });
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          source == ImageSource.camera
              ? 'Kamera tidak tersedia'
              : 'Gagal memilih gambar',
          isError: true,
        );
        if (source == ImageSource.camera) {
          _addImageFromSource(ImageSource.gallery);
        }
      }
    }
  }

  Future<void> _pickImageFromGallery() async {
    await _addImageFromSource(ImageSource.gallery);
  }

  Future<void> _captureImageFromCamera() async {
    await _addImageFromSource(ImageSource.camera);
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImageBytes.removeAt(index);
      if (index < _selectedImageNames.length) {
        _selectedImageNames.removeAt(index);
      }
    });
  }

  Future<void> _handleCreateTicket() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Kirim sebagai bytes (bukan File) -> tidak ada path sandbox issue
      final attachments = _selectedImageBytes.asMap().entries.map((e) {
        return <String, dynamic>{
          'bytes': e.value,
          'name': _selectedImageNames.length > e.key
              ? _selectedImageNames[e.key]
              : 'image_${e.key + 1}.png',
          'mime': 'image/png',
        };
      }).toList();

      final result = await _ticketService.createTicket(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        createdById: widget.user.id,
        createdByName: widget.user.name,
        attachments: attachments.isNotEmpty ? attachments : null,
      );

      if (mounted) {
        if (result['success']) {
          AppUtils.showSnackBar(context, 'Tiket berhasil dibuat');
          Navigator.of(context).pop(true);
        } else {
          AppUtils.showSnackBar(context, result['message'], isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'Terjadi kesalahan: $e',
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

  Widget _buildImagePreview(int index) {
    try {
      return ClipRRect(
        borderRadius: BorderRadius.circular(kSmallBorderRadius),
        child: Image.memory(
          _selectedImageBytes[index],
          fit: BoxFit.cover,
          errorBuilder: (c, e, s) => Container(
            color: Colors.grey[200],
            child: const Center(
              child: Icon(
                Icons.broken_image,
                color: Colors.grey,
                size: 32,
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      return Container(
        color: Colors.grey[200],
        child: const Center(
          child: Icon(Icons.broken_image, color: Colors.grey, size: 32),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Tiket Baru'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                color: kPrimaryLightColor,
                child: Padding(
                  padding: const EdgeInsets.all(kDefaultPadding),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: kPrimaryColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Setelah dibuat, status tiket otomatis "Buka". '
                          'Admin akan menugaskan tiket ke Helpdesk.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: kLargePadding),
              CustomTextField(
                label: 'Judul Tiket',
                hint: 'Masukkan judul singkat masalah Anda',
                controller: _titleController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Judul tidak boleh kosong';
                  }
                  if (value.length < 5) {
                    return 'Judul minimal 5 karakter';
                  }
                  return null;
                },
              ),
              CustomTextField(
                label: 'Deskripsi Detail',
                hint: 'Jelaskan masalah Anda secara detail',
                controller: _descriptionController,
                maxLines: 6,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Deskripsi tidak boleh kosong';
                  }
                  if (value.length < 10) {
                    return 'Deskripsi minimal 10 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: kLargePadding),
              Text(
                'Lampiran (Opsional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: kSmallPadding),
              Text(
                'Tambahkan gambar atau screenshot untuk membantu proses perbaikan',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: kDefaultPadding),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Ambil Foto'),
                      onPressed: _captureImageFromCamera,
                    ),
                  ),
                  const SizedBox(width: kDefaultPadding),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.image),
                      label: const Text('Pilih Galeri'),
                      onPressed: _pickImageFromGallery,
                    ),
                  ),
                ],
              ),
              if (_selectedImageBytes.isNotEmpty) ...[
                const SizedBox(height: kDefaultPadding),
                Text(
                  'Gambar Terpilih (${_selectedImageBytes.length})',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: kSmallPadding),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: kSmallPadding,
                    mainAxisSpacing: kSmallPadding,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: _selectedImageBytes.length,
                  itemBuilder: (context, index) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        _buildImagePreview(index),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removeImage(index),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(6),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
              const SizedBox(height: kLargePadding),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Simpan Tiket',
                  onPressed: _handleCreateTicket,
                  isLoading: _isLoading,
                ),
              ),
              const SizedBox(height: kDefaultPadding),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Batal',
                  onPressed: () => Navigator.of(context).pop(),
                  isOutlined: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
