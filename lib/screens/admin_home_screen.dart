import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/supabase_ticket_service.dart';
import '../widgets/custom_widgets.dart';
import '../widgets/notification_bell.dart';
import '../utils/app_utils.dart';
import 'admin_ticket_detail_screen.dart';
import 'profile_tab_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  final User user;

  const AdminHomeScreen({
    super.key,
    required this.user,
  });

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _currentIndex = 0;
  final _ticketService = SupabaseTicketService();
  final GlobalKey<NotificationBellState> _bellKey =
      GlobalKey<NotificationBellState>();

  @override
  Widget build(BuildContext context) {
    final pages = [
      _AdminDashboardTab(user: widget.user, ticketService: _ticketService, bellKey: _bellKey),
      _AdminAllTicketsTab(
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
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'Semua Tiket',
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

class _AdminDashboardTab extends StatelessWidget {
  final User user;
  final SupabaseTicketService ticketService;
  final GlobalKey<NotificationBellState> bellKey;

  const _AdminDashboardTab({
    required this.user,
    required this.ticketService,
    required this.bellKey,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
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
                              'Halo Admin, ${user.name}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Kelola semua tiket support',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.white.withValues(alpha: 0.8)),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.admin_panel_settings,
                          color: Colors.white, size: 40),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: kDefaultPadding),
              Text(
                'Statistik Sistem',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              FutureBuilder<Map<String, dynamic>>(
                future: ticketService.getTicketStats(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      height: 200,
                      child: LoadingWidget(),
                    );
                  }
                  final stats = snapshot.data ?? {};
                  return Column(
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(kDefaultPadding),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withValues(alpha: 0.1),
                                  borderRadius:
                                      BorderRadius.circular(kSmallBorderRadius),
                                ),
                                child: const Icon(
                                  Icons.assignment,
                                  color: Colors.blue,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total Tiket Sistem',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${stats['total'] ?? 0}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .displaySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        childAspectRatio: 1.2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        children: [
                          StatisticCard(
                            label: 'Buka',
                            value: stats['open'] ?? 0,
                            color: Colors.indigo,
                            icon: Icons.pending,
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
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: kLargePadding),
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(kDefaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Alur Status Tiket',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _FlowItem(
                        color: Colors.indigo,
                        text: 'Buka (User membuat tiket)',
                      ),
                      _FlowItem(
                        color: Colors.deepPurple,
                        text: 'Ditugaskan (Admin assign ke helpdesk)',
                      ),
                      _FlowItem(
                        color: Colors.orange,
                        text: 'Dikerjakan (Helpdesk mulai menangani)',
                      ),
                      _FlowItem(
                        color: Colors.green,
                        text: 'Selesai (Helpdesk menyelesaikan)',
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

class _FlowItem extends StatelessWidget {
  final Color color;
  final String text;

  const _FlowItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _AdminAllTicketsTab extends StatefulWidget {
  final User user;
  final SupabaseTicketService ticketService;
  final GlobalKey<NotificationBellState> bellKey;

  const _AdminAllTicketsTab({
    required this.user,
    required this.ticketService,
    required this.bellKey,
  });

  @override
  State<_AdminAllTicketsTab> createState() => _AdminAllTicketsTabState();
}

class _AdminAllTicketsTabState extends State<_AdminAllTicketsTab> {
  TicketStatus? _filter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Semua Tiket'),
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
                _filterChip(TicketStatus.open, 'Buka'),
                _filterChip(TicketStatus.assigned, 'Ditugaskan'),
                _filterChip(TicketStatus.inProgress, 'Dikerjakan'),
                _filterChip(TicketStatus.closed, 'Selesai'),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Ticket>>(
              future: widget.ticketService.getAllTickets(),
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
                        ? 'Belum ada tiket dalam sistem'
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

