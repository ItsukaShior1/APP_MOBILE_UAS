import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../models/models.dart';
import '../services/ticket_service.dart';
import '../widgets/custom_widgets.dart';
import '../utils/app_utils.dart';

class AdminDashboardScreen extends StatefulWidget {
  final User user;

  const AdminDashboardScreen({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<Map<String, dynamic>> _statsFeature;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    _statsFeature = TicketService.getTicketStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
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
                            'Dashboard Admin',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Kelola semua tiket support',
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
                      Icons.admin_panel_settings,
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
              'Statistik Sistem',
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
                return Column(
                  children: [
                    // Total tickets card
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
                                    'Total Tiket',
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
                    // Status breakdown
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
                          color: Colors.blue,
                          icon: Icons.pending,
                        ),
                        StatisticCard(
                          label: 'Diproses',
                          value: stats['inProgress'] ?? 0,
                          color: Colors.orange,
                          icon: Icons.hourglass_bottom,
                        ),
                        StatisticCard(
                          label: 'Selesai',
                          value: stats['resolved'] ?? 0,
                          color: Colors.green,
                          icon: Icons.check_circle,
                        ),
                        StatisticCard(
                          label: 'Ditutup',
                          value: stats['closed'] ?? 0,
                          color: Colors.red,
                          icon: Icons.close,
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: kLargePadding),

            // Action Buttons
            Text(
              'Manajemen Tiket',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Lihat Semua Tiket',
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    '/admin-tickets',
                    arguments: widget.user,
                  );
                },
              ),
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
