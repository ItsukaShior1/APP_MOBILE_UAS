import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/ticket_service.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';

class UserTicketsScreen extends StatefulWidget {
  final User user;

  const UserTicketsScreen({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  State<UserTicketsScreen> createState() => _UserTicketsScreenState();
}

class _UserTicketsScreenState extends State<UserTicketsScreen> {
  late Future<List<Ticket>> _ticketsFuture;

  @override
  void initState() {
    super.initState();
    _refreshTickets();
  }

  void _refreshTickets() {
    _ticketsFuture = TicketService.getTicketsByUserId(widget.user.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiket Saya'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(kDefaultPadding),
            child: SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Buat Tiket Baru',
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    '/create-ticket',
                    arguments: widget.user,
                  );
                },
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

                final tickets = snapshot.data!;
                return RefreshIndicator(
                  onRefresh: () async {
                    _refreshTickets();
                    setState(() {});
                  },
                  child: ListView.builder(
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      final ticket = tickets[index];
                      return TicketCard(
                        ticket: ticket,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            '/ticket-detail',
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
