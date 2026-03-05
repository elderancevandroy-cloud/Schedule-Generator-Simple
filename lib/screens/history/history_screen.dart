import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/constants.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import '../detail/detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'all';

  final List<Map<String, dynamic>> _filters = [
    {'id': 'all', 'label': 'All', 'icon': Icons.all_inclusive},
    {'id': 'work', 'label': 'Work', 'icon': Icons.work},
    {'id': 'study', 'label': 'Study', 'icon': Icons.school},
    {'id': 'personal', 'label': 'Personal', 'icon': Icons.person},
    {'id': 'fitness', 'label': 'Fitness', 'icon': Icons.fitness_center},
    {'id': 'ai', 'label': 'AI Generated', 'icon': Icons.auto_awesome},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Schedule History',
                      style: AppTextStyles.headline2,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'View and manage all your schedules',
                      style: AppTextStyles.subtitle2,
                    ),
                  ],
                ),
              ),
            ),

            // Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: CustomTextField(
                  hint: 'Search schedules...',
                  prefixIcon: Icons.search,
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
            ),

            // Filter Chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    itemBuilder: (context, index) {
                      final filter = _filters[index];
                      final isSelected = _selectedFilter == filter['id'];
                      
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                filter['icon'] as IconData,
                                size: 16,
                                color: isSelected ? Colors.white : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(filter['label'] as String),
                            ],
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          backgroundColor: Colors.white,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          onSelected: (selected) {
                            setState(() => _selectedFilter = filter['id'] as String);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // Schedules List
            Consumer<ScheduleProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                var schedules = provider.schedules;

                // Apply search filter
                if (_searchQuery.isNotEmpty) {
                  schedules = provider.searchSchedules(_searchQuery);
                }

                // Apply category filter
                if (_selectedFilter != 'all') {
                  if (_selectedFilter == 'ai') {
                    schedules = schedules.where((s) => s.aiGenerated).toList();
                  } else {
                    schedules = schedules
                        .where((s) => s.category.toLowerCase() == _selectedFilter)
                        .toList();
                  }
                }

                // Sort by creation date (newest first)
                schedules.sort((a, b) => b.createdAt.compareTo(a.createdAt));

                if (schedules.isEmpty) {
                  return SliverFillRemaining(
                    child: EmptyStateWidget(
                      icon: _searchQuery.isNotEmpty
                          ? Icons.search_off
                          : Icons.event_note,
                      title: _searchQuery.isNotEmpty
                          ? 'No Results Found'
                          : 'No Schedules Yet',
                      subtitle: _searchQuery.isNotEmpty
                          ? 'Try a different search term'
                          : 'Generate your first schedule to see it here',
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final schedule = schedules[index];
                      return ScheduleCard(
                        schedule: schedule,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailScreen(
                              scheduleId: schedule.id,
                            ),
                          ),
                        ),
                        onActivate: () => provider.setActiveSchedule(schedule.id),
                        onDelete: () => _showDeleteConfirmation(context, schedule),
                      );
                    },
                    childCount: schedules.length,
                  ),
                );
              },
            ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, ScheduleModel schedule) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Schedule'),
        content: Text('Are you sure you want to delete "${schedule.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final provider = context.read<ScheduleProvider>();
              await provider.deleteSchedule(schedule.id);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Schedule deleted')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
