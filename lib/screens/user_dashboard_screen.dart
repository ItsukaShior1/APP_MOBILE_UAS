import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/ticket_service.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';

class UserDashboardScreen extends StatefulWidget {
  final User user;

  const UserDashboardScreen({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  late Future<Map<String, dynamic>> _statsFeature;
  late Future<List<Ticket>> _ticketsFeature;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    _statsFeature = TicketService.getTicketStats();
    _ticketsFeature = TicketService.getTicketsByUserId(widget.user.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        elevation: 0,
        actions: [
          const ThemeToggleButton(),
          Padding(
            padding: const EdgeInsets.only(right: kDefaultPadding),
            child: Center(
              child: Text(
                'Halo, ${widget.user.name}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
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
                            'Selamat Datang',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Kelola tiket support Anda dengan mudah',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.support_agent,
                      color: Colors.white,
                      size: 40,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: kDefaultPadding),

            // Statistics
            Text(
              'Statistik Tiket',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            FutureBuilder<Map<String, dynamic>>(
              future: _statsFeature,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget();
                }

                if (!snapshot.hasData) {
                  return const EmptyStateWidget(
                    message: 'Gagal memuat statistik',
                  );
                }

                final stats = snapshot.data!;
                return GridView.count(
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    StatisticCard(
                      label: 'Total Tiket',
                      value: stats['total'] ?? 0,
                      color: Colors.blue,
                      icon: Icons.assignment,
                    ),
                    StatisticCard(
                      label: 'Buka',
                      value: stats['open'] ?? 0,
                      color: Colors.orange,
                      icon: Icons.pending,
                    ),
                    StatisticCard(
                      label: 'Diproses',
                      value: stats['inProgress'] ?? 0,
                      color: Colors.purple,
                      icon: Icons.hourglass_bottom,
                    ),
                    StatisticCard(
                      label: 'Selesai',
                      value: stats['resolved'] ?? 0,
                      color: Colors.green,
                      icon: Icons.check_circle,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: kLargePadding),

            // Action Buttons
            Row(
              children: [
                Expanded(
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
                const SizedBox(width: kDefaultPadding),
                Expanded(
                  child: CustomButton(
                    text: 'Lihat Tiket',
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        '/user-tickets',
                        arguments: widget.user,
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: kDefaultPadding),

            // Profile Button
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Profil',
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    '/profile',
                    arguments: widget.user,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
