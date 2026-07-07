import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/supabase_ticket_service.dart';
import '../widgets/custom_widgets.dart';
import '../widgets/notification_bell.dart';
import '../utils/app_utils.dart';
import 'admin_ticket_detail_screen.dart';
import 'profile_tab_screen.dart';

class HelpdeskHomeScreen extends StatefulWidget {
  final User user;

  const HelpdeskHomeScreen({
    super.key,
    required this.user,
  });

  @override
  State<HelpdeskHomeScreen> createState() => _HelpdeskHomeScreenState();
}

class _HelpdeskHomeScreenState extends State<HelpdeskHomeScreen> {
  int _currentIndex = 0;
  final _ticketService = SupabaseTicketService();
  final GlobalKey<NotificationBellState> _bellKey =
      GlobalKey<NotificationBellState>();

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HelpdeskDashboardTab(
        user: widget.user,
        ticketService: _ticketService,
        bellKey: _bellKey,
      ),
      _AssignedTicketsTab(
        user: widget.user,
        ticketService: _ticketService,
        bellKey: _bellKey,
      ),
      ProfileTabScreen(user: widget.user, bellKey: _bellKey),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: kPrimaryColor,
        unselectedItemColor: kTextLightColor,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment),
            label: 'Tiket Ditugaskan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _HelpdeskDashboardTab extends StatelessWidget {
  final User user;
  final SupabaseTicketService ticketService;
  final GlobalKey<NotificationBellState> bellKey;

  const _HelpdeskDashboardTab({
    required this.user,
    required this.ticketService,
    required this.bellKey,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Helpdesk'),
        elevation: 0,
        actions: [
          const ThemeToggleButton(),
          NotificationBell(key: bellKey, userId: user.id),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          (context as Element).markNeedsBuild();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kDefaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                color: kPrimaryColor,
                child: Padding(
                  padding: const EdgeInsets.all(kDefaultPadding),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, ${user.name}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tangani tiket yang ditugaskan',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.white.withValues(alpha: 0.8)),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.support_agent,
                          color: Colors.white, size: 40),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: kDefaultPadding),
              Text(
                'Statistik Tiket Ditugaskan',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              FutureBuilder<Map<String, dynamic>>(
                future: ticketService.getTicketStats(helpdeskId: user.id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      height: 200,
                      child: LoadingWidget(),
                    );
                  }
                  final stats = snapshot.data ?? {};
                  return GridView.count(
                    crossAxisCount: 2,
                    childAspectRatio: 1.2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    children: [
                      StatisticCard(
                        label: 'Total',
                        value: stats['total'] ?? 0,
                        color: Colors.blue,
                        icon: Icons.assignment,
                      ),
                      StatisticCard(
                        label: 'Ditugaskan',
                        value: stats['assigned'] ?? 0,
                        color: Colors.deepPurple,
                        icon: Icons.assignment_ind,
                      ),
                      StatisticCard(
                        label: 'Dikerjakan',
                        value: stats['inProgress'] ?? 0,
                        color: Colors.orange,
                        icon: Icons.build,
                      ),
                      StatisticCard(
                        label: 'Selesai',
                        value: stats['closed'] ?? 0,
                        color: Colors.green,
                        icon: Icons.check_circle,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: kLargePadding),
              Card(
                color: Colors.deepPurple.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(kDefaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.work_outline,
                              color: Colors.deepPurple.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Cara Kerja',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _StepItem(
                        number: '1',
                        text: 'Buka tiket yang ditugaskan oleh admin',
                      ),
                      _StepItem(
                        number: '2',
                        text: 'Tekan "Mulai Kerjakan" untuk ubah status ke Dikerjakan',
                      ),
                      _StepItem(
                        number: '3',
                        text: 'Setelah selesai, tekan "Selesaikan" untuk menutup tiket',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String number;
  final String text;

  const _StepItem({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: kPrimaryColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _AssignedTicketsTab extends StatefulWidget {
  final User user;
  final SupabaseTicketService ticketService;
  final GlobalKey<NotificationBellState> bellKey;

  const _AssignedTicketsTab({
    required this.user,
    required this.ticketService,
    required this.bellKey,
  });

  @override
  State<_AssignedTicketsTab> createState() => _AssignedTicketsTabState();
}

class _AssignedTicketsTabState extends State<_AssignedTicketsTab> {
  TicketStatus? _filter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiket Ditugaskan'),
        elevation: 0,
        actions: [
          const ThemeToggleButton(),
          NotificationBell(key: widget.bellKey, userId: widget.user.id),
        ],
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
                _filterChip(TicketStatus.assigned, 'Ditugaskan'),
                _filterChip(TicketStatus.inProgress, 'Dikerjakan'),
                _filterChip(TicketStatus.closed, 'Selesai'),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Ticket>>(
              future: widget.ticketService.getAssignedTickets(widget.user.id),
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
                        ? 'Belum ada tiket yang ditugaskan kepada Anda'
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
                              builder: (context) => AdminTicketDetailScreen(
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

