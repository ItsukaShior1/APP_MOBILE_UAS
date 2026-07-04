import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/ticket_service.dart';
import '../services/auth_service.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';

class TicketDetailScreen extends StatefulWidget {
  final Ticket ticket;
  final User user;

  const TicketDetailScreen({
    Key? key,
    required this.ticket,
    required this.user,
  }) : super(key: key);

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  late Ticket _currentTicket;
  late Future<Ticket?> _ticketFuture;
  final _commentController = TextEditingController();
  bool _isAddingComment = false;

  @override
  void initState() {
    super.initState();
    _currentTicket = widget.ticket;
    _loadTicket();
  }

  void _loadTicket() {
    _ticketFuture = TicketService.getTicketById(_currentTicket.id);
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) {
      AppUtils.showSnackBar(context, 'Komentar tidak boleh kosong',
          isError: true);
      return;
    }

    setState(() {
      _isAddingComment = true;
    });

    try {
      final result = await TicketService.addComment(
        ticketId: _currentTicket.id,
        userId: widget.user.id,
        userName: widget.user.name,
        content: _commentController.text.trim(),
      );

      if (mounted) {
        if (result['success']) {
          _commentController.clear();
          _loadTicket();
          setState(() {});
          AppUtils.showSnackBar(context, 'Komentar berhasil ditambahkan');
        } else {
          AppUtils.showSnackBar(context, result['message'], isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(context, 'Terjadi kesalahan', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isAddingComment = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tiket'),
        elevation: 0,
      ),
      body: FutureBuilder<Ticket?>(
        future: _ticketFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget();
          }

          if (!snapshot.hasData) {
            return const EmptyStateWidget(
              message: 'Tiket tidak ditemukan',
            );
          }

          _currentTicket = snapshot.data!;
          final createdBy =
              AuthService.getUserById(_currentTicket.createdById);
          final assignedTo = _currentTicket.assignedTo != null
              ? AuthService.getUserById(_currentTicket.assignedTo!)
              : null;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card
                Card(
                  margin: const EdgeInsets.all(kDefaultPadding),
                  child: Padding(
                    padding: const EdgeInsets.all(kDefaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _currentTicket.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge,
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
                                color:
                                    AppUtils.getStatusColor(
                                            _currentTicket.status)
                                        .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                    kSmallBorderRadius),
                              ),
                              child: Text(
                                AppUtils.getStatusLabel(
                                    _currentTicket.status),
                                style: TextStyle(
                                  color: AppUtils.getStatusColor(
                                      _currentTicket.status),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Chip(
                              label: Text(
                                AppUtils.getPriorityLabel(
                                    _currentTicket.priority),
                                style: const TextStyle(fontSize: 11),
                              ),
                              backgroundColor:
                                  AppUtils.getPriorityColor(
                                          _currentTicket.priority)
                                      .withOpacity(0.1),
                              labelStyle: TextStyle(
                                color: AppUtils.getPriorityColor(
                                    _currentTicket.priority),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'ID: ${_currentTicket.id}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Dibuat oleh',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall,
                                ),
                                Text(
                                  createdBy?.name ?? '-',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium,
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Tanggal',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall,
                                ),
                                Text(
                                  AppUtils.formatDate(
                                      _currentTicket.createdAt),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Description
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: kDefaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deskripsi',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(kDefaultPadding),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness ==
                                  Brightness.light
                              ? kBackgroundColor
                              : kDarkSurface,
                          borderRadius:
                              BorderRadius.circular(kSmallBorderRadius),
                          border:
                              Border.all(color: kBorderColor),
                        ),
                        child: Text(
                          _currentTicket.description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: kDefaultPadding),

                // Assignment Info
                if (assignedTo != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: kDefaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ditangani oleh',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Padding(
                            padding:
                                const EdgeInsets.all(kDefaultPadding),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: kPrimaryColor,
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        assignedTo!.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                      Text(
                                        assignedTo!.email,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: kDefaultPadding),

                // Attachments Section
                Padding(
                  padding:
                      const EdgeInsets.symmetric(
                          horizontal: kDefaultPadding),
                  child: AttachmentViewer(
                    attachments: widget.ticket.attachments,
                  ),
                ),

                // Comments Section
                Padding(
                  padding:
                      const EdgeInsets.symmetric(
                          horizontal: kDefaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Komentar',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium,
                          ),
                          Text(
                            '${_currentTicket.comments.length}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_currentTicket.comments.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: kDefaultPadding),
                          child: Center(
                            child: Text(
                              'Belum ada komentar',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium,
                            ),
                          ),
                        )
                      else
                        Column(
                          children: _currentTicket.comments
                              .map(
                                (comment) =>
                                    CommentItem(comment: comment),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: kDefaultPadding),

                // Comment Input
                Padding(
                  padding: const EdgeInsets.all(kDefaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tambah Komentar',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _commentController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Tulis komentar Anda...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                kSmallBorderRadius),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: CustomButton(
                          text: 'Kirim Komentar',
                          onPressed: _addComment,
                          isLoading: _isAddingComment,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
