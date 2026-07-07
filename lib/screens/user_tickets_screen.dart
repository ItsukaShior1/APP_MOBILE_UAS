import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/supabase_ticket_service.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';
import 'ticket_detail_screen.dart';
import 'create_ticket_screen.dart';

class UserTicketsScreen extends StatefulWidget {
  final User user;

  const UserTicketsScreen({super.key, required this.user});

  @override
  State<UserTicketsScreen> createState() => _UserTicketsScreenState();
}

class _UserTicketsScreenState extends State<UserTicketsScreen> {
  final _ticketService = SupabaseTicketService();
  TicketStatus? _filter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiket Saya'),
        elevation: 0,
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: kDefaultPadding,
              vertical: 8,
            ),
            child: Row(
              children: [
                _filterChip(null, 'Semua'),
                _filterChip(TicketStatus.open, 'Buka'),
                _filterChip(TicketStatus.assigned, 'Ditugaskan'),
                _filterChip(TicketStatus.inProgress, 'Dikerjakan'),
                _filterChip(TicketStatus.closed, 'Selesai'),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Ticket>>(
              future: _ticketService.getTicketsByUserId(widget.user.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget();
                }
                final allTickets = snapshot.data ?? [];
                final tickets = _filter == null
                    ? allTickets
                    : allTickets.where((t) => t.status == _filter).toList();

                if (tickets.isEmpty) {
                  return EmptyStateWidget(
                    message: _filter == null
                        ? 'Belum ada tiket. Tekan + untuk membuat tiket.'
                        : 'Tidak ada tiket dengan status ${AppUtils.getStatusLabel(_filter!)}',
                    icon: Icons.inbox,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    setState(() {});
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      final ticket = tickets[index];
                      return TicketCard(
                        ticket: ticket,
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => TicketDetailScreen(
                                ticket: ticket,
                                user: widget.user,
                              ),
                            ),
                          );
                          if (mounted) setState(() {});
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
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => CreateTicketScreen(user: widget.user),
            ),
          );
          if (result == true && mounted) {
            setState(() {});
          }
        },
        backgroundColor: kPrimaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _filterChip(TicketStatus? status, String label) {
    final isSelected = _filter == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (val) {
          setState(() {
            _filter = val ? status : null;
          });
        },
        selectedColor: kPrimaryColor,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : kTextDarkColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}