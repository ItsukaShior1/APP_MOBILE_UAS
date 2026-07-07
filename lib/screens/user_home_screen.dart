import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/supabase_ticket_service.dart';
import '../widgets/custom_widgets.dart';
import '../widgets/notification_bell.dart';
import 'create_ticket_screen.dart';
import 'ticket_detail_screen.dart';
import 'profile_tab_screen.dart';

class UserHomeScreen extends StatefulWidget {
  final User user;

  const UserHomeScreen({
    super.key,
    required this.user,
  });

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _currentIndex = 0;
  final _ticketService = SupabaseTicketService();
  final GlobalKey<NotificationBellState> _bellKey =
      GlobalKey<NotificationBellState>();

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DashboardTab(
        user: widget.user,
        ticketService: _ticketService,
        bellKey: _bellKey,
      ),
      _MyTicketsTab(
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
            icon: Icon(Icons.confirmation_number_outlined),
            activeIcon: Icon(Icons.confirmation_number),
            label: 'Tiket Saya',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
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
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Buat Tiket'),
            )
          : null,
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final User user;
  final SupabaseTicketService ticketService;
  final GlobalKey<NotificationBellState> bellKey;

  const _DashboardTab({
    required this.user,
    required this.ticketService,
    required this.bellKey,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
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
                              'Laporkan masalah IT Anda di sini',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.white.withValues(alpha: 0.8)),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.support_agent, color: Colors.white, size: 40),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: kDefaultPadding),
              Text(
                'Statistik Tiket Anda',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              FutureBuilder<Map<String, dynamic>>(
                future: ticketService.getTicketStats(userId: user.id),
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
                        icon: Icons.build,
                        color: Colors.orange,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: kLargePadding),
              Text(
                'Panduan Singkat',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _GuideCard(
                number: '1',
                title: 'Buat tiket',
                description: 'Tekan tombol "Buat Tiket" di bawah',
                color: Colors.blue,
              ),
              _GuideCard(
                number: '2',
                title: 'Admin menerima',
                description: 'Status otomatis berubah menjadi Ditugaskan',
                color: Colors.deepPurple,
              ),
              _GuideCard(
                number: '3',
                title: 'Helpdesk mengerjakan',
                description: 'Status otomatis berubah menjadi Dikerjakan',
                color: Colors.orange,
              ),
              _GuideCard(
                number: '4',
                title: 'Selesai',
                description: 'Status otomatis berubah menjadi Selesai/Closed',
                color: Colors.green,
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final String number;
  final String title;
  final String description;
  final Color color;

  const _GuideCard({
    required this.number,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  number,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall,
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

class _MyTicketsTab extends StatefulWidget {
  final User user;
  final SupabaseTicketService ticketService;
  final GlobalKey<NotificationBellState> bellKey;

  const _MyTicketsTab({
    required this.user,
    required this.ticketService,
    required this.bellKey,
  });

  @override
  State<_MyTicketsTab> createState() => _MyTicketsTabState();
}

class _MyTicketsTabState extends State<_MyTicketsTab> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiket Saya'),
        elevation: 0,
        actions: [
          const ThemeToggleButton(),
          NotificationBell(key: widget.bellKey, userId: widget.user.id),
        ],
      ),
      body: FutureBuilder<List<Ticket>>(
        future: widget.ticketService.getTicketsByUserId(widget.user.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget();
          }

          final tickets = snapshot.data ?? [];

          if (tickets.isEmpty) {
            return EmptyStateWidget(
              message: 'Belum ada tiket. Tekan tombol + untuk membuat tiket.',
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
}



