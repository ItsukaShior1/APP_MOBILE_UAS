import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/ticket_service.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';

class CreateTicketScreen extends StatefulWidget {
  final User user;

  const CreateTicketScreen({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();
  
  bool _isLoading = false;
  List<File> _selectedImages = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      
      if (pickedFile != null) {
        setState(() {
          _selectedImages.add(File(pickedFile.path));
        });
      }
    } catch (e) {
      AppUtils.showSnackBar(
        context,
        'Gagal memilih gambar',
        isError: true,
      );
    }
  }

  Future<void> _captureImageFromCamera() async {
    try {
      // Try to capture from camera
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      
      if (pickedFile != null) {
        setState(() {
          _selectedImages.add(File(pickedFile.path));
        });
        if (mounted) {
          AppUtils.showSnackBar(
            context,
            'Foto berhasil diambil',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        // If camera access fails, try gallery as fallback
        AppUtils.showSnackBar(
          context,
          'Kamera tidak tersedia. Menggunakan galeri...',
        );
        // Automatically open gallery
        await _pickImageFromGallery();
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Widget _buildImageWidget(int index) {
    try {
      if (kIsWeb) {
        // For web, we need to use a different approach
        // Since File.readAsBytes() works on web with dart:html
        return FutureBuilder<Uint8List>(
          future: _selectedImages[index].readAsBytes(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasData) {
                return Image.memory(
                  snapshot.data!,
                  fit: BoxFit.cover,
                );
              } else {
                return _buildErrorWidget();
              }
            }
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          },
        );
      } else {
        // For native (Android, iOS)
        return Image.file(
          _selectedImages[index],
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildErrorWidget();
          },
        );
      }
    } catch (e) {
      return _buildErrorWidget();
    }
  }

  Widget _buildErrorWidget() {
    return Container(
      color: Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.broken_image,
              color: Colors.grey,
              size: 32,
            ),
            const SizedBox(height: 4),
            Text(
              'Error',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleCreateTicket() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await TicketService.createTicket(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: TicketPriority.medium,
        createdById: widget.user.id,
        attachments: _selectedImages,
      );

      if (mounted) {
        if (result['success']) {
          AppUtils.showSnackBar(context, 'Tiket berhasil dibuat');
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
                      const Icon(
                        Icons.info_outline,
                        color: kPrimaryColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Jelaskan masalah Anda secara detail agar dapat diselesaikan dengan cepat',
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
              if (_selectedImages.isNotEmpty) ...[
                const SizedBox(height: kDefaultPadding),
                Text(
                  'Gambar Terpilih (${_selectedImages.length})',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: kSmallPadding),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: kSmallPadding,
                    mainAxisSpacing: kSmallPadding,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: _selectedImages.length,
                  itemBuilder: (context, index) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(kSmallBorderRadius),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(
                            color: Colors.grey[300],
                            child: _buildImageWidget(index),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => _removeImage(index),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 4,
                                    ),
                                  ],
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
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: kLargePadding),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Buat Tiket',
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
