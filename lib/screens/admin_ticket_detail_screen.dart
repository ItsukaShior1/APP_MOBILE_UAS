import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/supabase_ticket_service.dart';
import '../services/supabase_auth_service.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';

class AdminTicketDetailScreen extends StatefulWidget {
  final Ticket ticket;
  final User user;

  const AdminTicketDetailScreen({
    super.key,
    required this.ticket,
    required this.user,
  });

  @override
  State<AdminTicketDetailScreen> createState() =>
      _AdminTicketDetailScreenState();
}

class _AdminTicketDetailScreenState extends State<AdminTicketDetailScreen> {
  late Ticket _currentTicket;
  final _commentController = TextEditingController();
  final _ticketService = SupabaseTicketService();
  final _authService = SupabaseAuthService();
  bool _isAddingComment = false;
  bool _isLoading = false;
  List<TicketComment> _comments = [];
  List<User> _helpdeskUsers = [];
  String? _selectedHelpdeskId;

  @override
  void initState() {
    super.initState();
    _currentTicket = widget.ticket;
    _selectedHelpdeskId = _currentTicket.assignedTo;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final ticket = await _ticketService.getTicketById(_currentTicket.id);
    final comments = await _ticketService.getComments(_currentTicket.id);
    final helpdesks = await _authService.getHelpdeskUsers();
    if (mounted) {
      setState(() {
        if (ticket != null) _currentTicket = ticket;
        _comments = comments;
        _helpdeskUsers = helpdesks;
        _isLoading = false;
      });
    }
  }

  Future<void> _assignToHelpdesk() async {
    if (_selectedHelpdeskId == null) {
      AppUtils.showSnackBar(context, 'Pilih helpdesk terlebih dahulu',
          isError: true);
      return;
    }

    final helpdesk = _helpdeskUsers.firstWhere(
      (h) => h.id == _selectedHelpdeskId,
      orElse: () => User(
        id: '',
        name: 'Unknown',
        email: '',
        username: '',
        createdAt: DateTime.now(),
      ),
    );

    final result = await _ticketService.assignTicket(
      ticketId: _currentTicket.id,
      helpdeskId: _selectedHelpdeskId!,
      helpdeskName: helpdesk.name,
      actorId: widget.user.id,
      actorName: widget.user.name,
    );

    if (mounted) {
      if (result['success']) {
        AppUtils.showSnackBar(context, result['message']);
        Navigator.of(context).pop();
      } else {
        AppUtils.showSnackBar(context, result['message'], isError: true);
      }
    }
  }

  Future<void> _startWorking() async {
    final result = await _ticketService.startWorking(
      ticketId: _currentTicket.id,
      actorId: widget.user.id,
      actorName: widget.user.name,
    );

    if (mounted) {
      if (result['success']) {
        AppUtils.showSnackBar(context, 'Status diubah menjadi Dikerjakan');
        Navigator.of(context).pop();
      } else {
        AppUtils.showSnackBar(context, result['message'], isError: true);
      }
    }
  }

  Future<void> _finishTicket() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selesaikan Tiket'),
        content: const Text(
            'Tandai tiket ini sebagai selesai? Status akan berubah menjadi Selesai/Closed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Selesaikan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result = await _ticketService.finishTicket(
      ticketId: _currentTicket.id,
      actorId: widget.user.id,
      actorName: widget.user.name,
    );

    if (mounted) {
      if (result['success']) {
        AppUtils.showSnackBar(context, 'Tiket berhasil diselesaikan');
        Navigator.of(context).pop();
      } else {
        AppUtils.showSnackBar(context, result['message'], isError: true);
      }
    }
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) {
      AppUtils.showSnackBar(context, 'Komentar tidak boleh kosong',
          isError: true);
      return;
    }

    setState(() => _isAddingComment = true);

    try {
      final result = await _ticketService.addComment(
        ticketId: _currentTicket.id,
        userId: widget.user.id,
        userName: widget.user.name,
        content: _commentController.text.trim(),
      );

      if (mounted) {
        if (result['success']) {
          _commentController.clear();
          await _ticketService.notifyCommentAdded(
            ticketId: _currentTicket.id,
            commentUserId: widget.user.id,
            commentUserName: widget.user.name,
          );
          _loadData();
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
        setState(() => _isAddingComment = false);
      }
    }
  }

  void _showAssignDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tugaskan ke Helpdesk'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih helpdesk yang akan menangani tiket ini. Status akan otomatis berubah menjadi "Ditugaskan".',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedHelpdeskId,
                decoration: InputDecoration(
                  labelText: 'Pilih Helpdesk',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('-- Pilih --'),
                  ),
                  ..._helpdeskUsers.map((h) => DropdownMenuItem(
                        value: h.id,
                        child: Text('${h.name} (${h.department ?? '-'})'),
                      )),
                ],
                onChanged: (value) {
                  setDialogState(() {
                    _selectedHelpdeskId = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _assignToHelpdesk();
              },
              child: const Text('Tugaskan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Widget _buildActionButtons() {
    // Admin: only Assign (when status is open)
    if (widget.user.userRole == UserRole.admin) {
      if (_currentTicket.status == TicketStatus.open) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showAssignDialog,
              icon: const Icon(Icons.assignment_ind),
              label: const Text('Tugaskan ke Helpdesk'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    }

    // Helpdesk: action buttons based on status
    if (widget.user.userRole == UserRole.helpdesk) {
      if (_currentTicket.status == TicketStatus.assigned) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _startWorking,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Mulai Kerjakan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        );
      }
      if (_currentTicket.status == TicketStatus.inProgress) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _finishTicket,
              icon: const Icon(Icons.check_circle),
              label: const Text('Selesaikan Tiket'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tiket'),
        elevation: 0,
      ),
      body: _isLoading
          ? const LoadingWidget()
          : SingleChildScrollView(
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  _currentTicket.title,
                                  style:
                                      Theme.of(context).textTheme.titleLarge,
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
                                  color: AppUtils.getStatusColor(
                                          _currentTicket.status)
                                      .withValues(alpha: 0.1),
                                  borderRadius:
                                      BorderRadius.circular(kSmallBorderRadius),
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
                              Text(
                                'ID: ${_currentTicket.id.substring(0, 8)}',
                                style:
                                    Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Dibuat',
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                                  Text(
                                    AppUtils.formatDate(
                                        _currentTicket.createdAt),
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Update',
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                                  Text(
                                    _currentTicket.updatedAt != null
                                        ? AppUtils.formatDate(
                                            _currentTicket.updatedAt!)
                                        : '-',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Workflow Action Buttons
                  _buildActionButtons(),
                  const SizedBox(height: kDefaultPadding),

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
                            border: Border.all(color: kBorderColor),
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
                  AttachmentViewer(attachments: _currentTicket.attachments),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: kDefaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Helpdesk yang Menangani',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(kDefaultPadding),
                            child: _currentTicket.assignedTo != null
                                ? FutureBuilder<User?>(
                                    future: _authService.getUserById(
                                        _currentTicket.assignedTo!),
                                    builder: (context, snapshot) {
                                      final hd = snapshot.data;
                                      return Row(
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: kPrimaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Icon(Icons.person,
                                                color: Colors.white),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  hd?.name ?? 'Memuat...',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium,
                                                ),
                                                Text(
                                                  hd?.email ?? '',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  )
                                : Center(
                                    child: Text(
                                      'Belum ditugaskan',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // History timeline
                  if (_currentTicket.history.isNotEmpty) ...[
                    const SizedBox(height: kDefaultPadding),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: kDefaultPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Riwayat Tiket',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          ..._currentTicket.history.map((h) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      margin: const EdgeInsets.only(top: 6),
                                      decoration: BoxDecoration(
                                        color: AppUtils.getStatusColor(
                                            TicketStatusX.fromString(h.status)),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            AppUtils.getStatusLabel(
                                                TicketStatusX.fromString(
                                                    h.status)),
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall,
                                          ),
                                          if (h.note != null)
                                            Text(
                                              h.note!,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          Text(
                                            AppUtils.formatDateTime(h.createdAt),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    ),
                  ],

                  // Comments
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: kDefaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Komentar',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${_comments.length}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_comments.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(kDefaultPadding),
                              child: Text(
                                'Belum ada komentar',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          )
                        else
                          ..._comments.map((c) => _CommentBubble(comment: c)),
                      ],
                    ),
                  ),
                  const SizedBox(height: kDefaultPadding),

                  // Comment input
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
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Tulis komentar Anda...',
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(kSmallBorderRadius),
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
            ),
    );
  }
}

class _CommentBubble extends StatelessWidget {
  final TicketComment comment;

  const _CommentBubble({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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