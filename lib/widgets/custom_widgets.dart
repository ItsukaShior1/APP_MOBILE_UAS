import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../utils/constants.dart';
import '../models/models.dart';
import '../utils/app_utils.dart';
import '../main.dart';

// Heuristic: detect attachment format
//   - 'filename:base64data'  => base64 inline (legacy)
//   - 'http://' or 'https://' or contains supabase.co => public URL
enum _AttachmentKind { network, base64, unknown }

_AttachmentKind _detectKind(String raw) {
  final s = raw.trim();
  if (s.startsWith('http://') || s.startsWith('https://')) {
    return _AttachmentKind.network;
  }
  // Format "filename:base64data" (tanpa pemisah spasi)
  if (s.contains(':') && !s.startsWith('/')) {
    final parts = s.split(':');
    if (parts.length == 2 && parts[1].length > 50) {
      return _AttachmentKind.base64;
    }
  }
  return _AttachmentKind.unknown;
}

String _safeBase64Decode(String input) {
  return input.replaceAll(' ', '+');
}

Uint8List? _tryDecodeBase64(String s) {
  try {
    return base64Decode(_safeBase64Decode(s));
  } catch (_) {
    return null;
  }
}

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isOutlined;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isOutlined) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: kDefaultPadding,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kDefaultBorderRadius),
          ),
          side: const BorderSide(color: kPrimaryColor),
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(kPrimaryColor),
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  color: kPrimaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(Colors.white),
              ),
            )
          : Text(text),
    );
  }
}

class CustomTextField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType inputType;
  final bool isPassword;
  final String? Function(String?)? validator;
  final int maxLines;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.inputType = TextInputType.text,
    this.isPassword = false,
    this.validator,
    this.maxLines = 1,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: kSmallPadding),
        TextFormField(
          controller: widget.controller,
          keyboardType: widget.inputType,
          obscureText: _obscureText,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          validator: widget.validator,
          decoration: InputDecoration(
            hintText: widget.hint,
            suffixIcon: widget.isPassword
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                    child: Icon(
                      _obscureText ? Icons.visibility : Icons.visibility_off,
                      color: kTextLightColor,
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(height: kDefaultPadding),
      ],
    );
  }
}

class TicketCard extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback onTap;
  final String? createdByName;
  final String? assignedToName;

  const TicketCard({
    super.key,
    required this.ticket,
    required this.onTap,
    this.createdByName,
    this.assignedToName,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: kDefaultPadding, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(kDefaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      ticket.title,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppUtils.getStatusColor(ticket.status)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(kSmallBorderRadius),
                    ),
                    child: Text(
                      AppUtils.getStatusLabel(ticket.status),
                      style: TextStyle(
                        color: AppUtils.getStatusColor(ticket.status),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ticket.description,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppUtils.formatDate(ticket.createdAt),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatisticCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  const StatisticCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value.toString(),
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class CommentItem extends StatelessWidget {
  final TicketComment comment;

  const CommentItem({
    super.key,
    required this.comment,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                comment.userName,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                AppUtils.formatDate(comment.createdAt),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(kSmallPadding),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? kPrimaryLightColor
                  : kPrimaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(kSmallBorderRadius),
            ),
            child: Text(
              comment.content,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class LoadingWidget extends StatelessWidget {
  final String message;

  const LoadingWidget({
    super.key,
    this.message = 'Loading...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message),
        ],
      ),
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  final String message;
  final IconData icon;
  final VoidCallback? onRetry;

  const EmptyStateWidget({
    super.key,
    required this.message,
    this.icon = Icons.inbox,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: kTextLightColor,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 24),
            CustomButton(
              text: 'Coba Lagi',
              onPressed: onRetry!,
            ),
          ],
        ],
      ),
    );
  }
}

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, themeMode, _) {
        final isDarkMode = themeMode == ThemeMode.dark;
        return IconButton(
          icon: Icon(
            isDarkMode ? Icons.light_mode : Icons.dark_mode,
          ),
          onPressed: () {
            themeNotifier.value = isDarkMode
                ? ThemeMode.light
                : ThemeMode.dark;
          },
          tooltip: isDarkMode ? 'Mode Terang' : 'Mode Gelap',
        );
      },
    );
  }
}

class AttachmentViewer extends StatelessWidget {
  final List<String>? attachments;

  const AttachmentViewer({
    super.key,
    this.attachments,
  });

  @override
  Widget build(BuildContext context) {
    if (attachments == null || attachments!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: kLargePadding),
        Text(
          'Lampiran (${attachments!.length})',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: kDefaultPadding),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: kSmallPadding,
            mainAxisSpacing: kSmallPadding,
          ),
          itemCount: attachments!.length,
          itemBuilder: (context, index) {
            final attachment = attachments![index];
            final kind = _detectKind(attachment);

            if (kind == _AttachmentKind.network) {
              final url = attachment;
              return GestureDetector(
                onTap: () => _showNetworkPreview(context, url),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(kSmallBorderRadius),
                  child: Image.network(
                    url,
                    fit: BoxFit.cover,
                    loadingBuilder: (c, child, p) => p == null
                        ? child
                        : Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          ),
                    errorBuilder: (c, e, s) => Container(
                      color: Colors.grey[200],
                      child: const Center(
                        child: Icon(Icons.broken_image,
                            color: Colors.grey, size: 24),
                      ),
                    ),
                  ),
                ),
              );
            }

            if (kind == _AttachmentKind.base64) {
              final parts = attachment.split(':');
              if (parts.length == 2) {
                final fileName = parts[0];
                final bytes = _tryDecodeBase64(parts[1]);
                if (bytes != null) {
                  return GestureDetector(
                    onTap: () => _showBytesPreview(context, bytes, fileName),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(kSmallBorderRadius),
                      child: Image.memory(
                        bytes,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: Icon(Icons.broken_image,
                                color: Colors.grey, size: 24),
                          ),
                        ),
                      ),
                    ),
                  );
                }
              }
            }

            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(kSmallBorderRadius),
                color: kPrimaryLightColor,
                border: Border.all(color: kBorderColor, width: 1),
              ),
              child: const Center(
                child: Icon(Icons.image_not_supported, color: kPrimaryColor),
              ),
            );
          },
        ),
      ],
    );
  }

  void _showBytesPreview(
    BuildContext context,
    Uint8List imageBytes,
    String fileName,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(fileName),
              automaticallyImplyLeading: true,
            ),
            InteractiveViewer(
              child: Image.memory(imageBytes, fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }

  void _showNetworkPreview(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: const Text('Lampiran'),
              automaticallyImplyLeading: true,
            ),
            InteractiveViewer(
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => Container(
                  padding: const EdgeInsets.all(32),
                  child: const Text('Gagal memuat gambar'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
