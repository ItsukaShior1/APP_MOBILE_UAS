import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/ticket_service.dart';
import '../services/auth_service.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';

class AdminTicketsScreen extends StatefulWidget {
  final User user;

  const AdminTicketsScreen({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  State<AdminTicketsScreen> createState() => _AdminTicketsScreenState();
}

class _AdminTicketsScreenState extends State<AdminTicketsScreen> {
  late Future<List<Ticket>> _ticketsFuture;
  TicketStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _refreshTickets();
  }

  void _refreshTickets() {
    _ticketsFuture = TicketService.getAllTickets();
  }

  List<Ticket> _filterTickets(List<Ticket> tickets) {
    if (_selectedStatus == null) {
      return tickets;
    }
    return tickets.where((t) => t.status == _selectedStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Tiket'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter options
          Padding(
            padding: const EdgeInsets.all(kDefaultPadding),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Semua'),
                    selected: _selectedStatus == null,
                    onSelected: (selected) {
                      setState(() {
                        _selectedStatus = null;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Buka'),
                    selected: _selectedStatus == TicketStatus.open,
                    onSelected: (selected) {
                      setState(() {
                        _selectedStatus =
                            selected ? TicketStatus.open : null;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Diproses'),
                    selected: _selectedStatus == TicketStatus.inProgress,
                    onSelected: (selected) {
                      setState(() {
                        _selectedStatus = selected
                            ? TicketStatus.inProgress
                            : null;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Selesai'),
                    selected: _selectedStatus == TicketStatus.resolved,
                    onSelected: (selected) {
                      setState(() {
                        _selectedStatus = selected
                            ? TicketStatus.resolved
                            : null;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Ticket>>(
              future: _ticketsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget();
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const EmptyStateWidget(
                    message: 'Tidak ada tiket',
                    icon: Icons.inbox,
                  );
                }

                final tickets = _filterTickets(snapshot.data!);

                if (tickets.isEmpty) {
                  return const EmptyStateWidget(
                    message: 'Tidak ada tiket dengan filter ini',
                    icon: Icons.filter_list,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    _refreshTickets();
                    setState(() {});
                  },
                  child: ListView.builder(
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      final ticket = tickets[index];
                      final createdBy =
                          AuthService.getUserById(ticket.createdById);
                      final assignedTo = ticket.assignedTo != null
                          ? AuthService.getUserById(ticket.assignedTo!)
                          : null;

                      return TicketCard(
                        ticket: ticket,
                        createdByName: createdBy?.name,
                        assignedToName: assignedTo?.name,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            '/admin-ticket-detail',
                            arguments: {
                              'ticket': ticket,
                              'user': widget.user,
                            },
                          );
                        },
                      );
                    },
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
