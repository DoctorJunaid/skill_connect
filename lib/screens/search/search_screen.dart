import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/glass_container.dart';
import '../../theme/app_theme.dart';
import '../booking/booking_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Electrician',
    'Plumber',
    'Mechanic',
    'Cleaner',
    'Carpenter',
    'Painter',
  ];

  final List<Worker> _workers = [
    Worker(
      name: 'Ahmed Hassan',
      profession: 'Electrician',
      rating: 4.9,
      reviews: 127,
      hourlyRate: 25,
      distance: 2.3,
      isAvailable: true,
      skills: ['Wiring', 'Repairs', 'Installation'],
    ),
    Worker(
      name: 'Sarah Johnson',
      profession: 'Plumber',
      rating: 4.8,
      reviews: 89,
      hourlyRate: 30,
      distance: 1.8,
      isAvailable: true,
      skills: ['Pipe Repair', 'Installation', 'Emergency'],
    ),
    Worker(
      name: 'Mike Rodriguez',
      profession: 'Mechanic',
      rating: 4.7,
      reviews: 156,
      hourlyRate: 35,
      distance: 3.1,
      isAvailable: false,
      skills: ['Car Repair', 'Maintenance', 'Diagnostics'],
    ),
    Worker(
      name: 'Lisa Chen',
      profession: 'Cleaner',
      rating: 4.9,
      reviews: 203,
      hourlyRate: 20,
      distance: 1.2,
      isAvailable: true,
      skills: ['Deep Cleaning', 'Regular Cleaning', 'Move-in/out'],
    ),
  ];

  List<Worker> get _filteredWorkers {
    return _workers.where((worker) {
      final matchesCategory = _selectedCategory == 'All' || 
          worker.profession == _selectedCategory;
      final matchesSearch = _searchController.text.isEmpty ||
          worker.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          worker.profession.toLowerCase().contains(_searchController.text.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Workers'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: AnimatedGradientBackground(
        child: Column(
          children: [
            _buildSearchHeader(),
            _buildCategoryFilter(),
            Expanded(
              child: _buildWorkersList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppTheme.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search for workers or services...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: AppTheme.textSecondary),
                ),
                onChanged: (value) {
                  setState(() {});
                },
              ),
            ),
            GestureDetector(
              onTap: () {
                // TODO: Show filter options
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.tune,
                  color: AppTheme.primaryAccent,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(begin: -0.3, end: 0);
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;
          
          return Container(
            margin: EdgeInsets.only(right: index < _categories.length - 1 ? 12 : 0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = category;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? AppTheme.primaryAccent.withOpacity(0.2)
                      : Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected 
                        ? AppTheme.primaryAccent
                        : Colors.white.withOpacity(0.2),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? AppTheme.primaryAccent : AppTheme.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ).animate().fadeIn(
            duration: 200.ms,
            delay: (200 + index * 50).ms,
          ).slideX(begin: 0.3, end: 0);
        },
      ),
    );
  }

  Widget _buildWorkersList() {
    final filteredWorkers = _filteredWorkers;
    
    if (filteredWorkers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: AppTheme.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No workers found',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search or filters',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: filteredWorkers.length,
      itemBuilder: (context, index) {
        final worker = filteredWorkers[index];
        return Container(
          margin: EdgeInsets.only(bottom: index < filteredWorkers.length - 1 ? 16 : 0),
          child: GlassCard(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookingScreen(worker: worker),
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppTheme.primaryAccent.withOpacity(0.2),
                      child: Text(
                        worker.name.split(' ').map((e) => e[0]).join(),
                        style: TextStyle(
                          color: AppTheme.primaryAccent,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  worker.name,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: worker.isAvailable 
                                      ? AppTheme.electricalColor 
                                      : AppTheme.textLight,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            worker.profession,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${worker.rating}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(${worker.reviews})',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(width: 16),
                              const Icon(
                                Icons.location_on,
                                color: AppTheme.textLight,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${worker.distance} km',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: worker.skills.map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.plumbingColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        skill,
                        style: TextStyle(
                          color: AppTheme.plumbingColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${worker.hourlyRate}/hour',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryAccent,
                      ),
                    ),
                    Text(
                      worker.isAvailable ? 'Available Now' : 'Busy',
                      style: TextStyle(
                        color: worker.isAvailable 
                            ? AppTheme.electricalColor 
                            : AppTheme.textLight,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ).animate().fadeIn(
          duration: 200.ms,
          delay: (400 + index * 100).ms,
        ).slideY(begin: 0.3, end: 0);
      },
    );
  }
}

class Worker {
  final String name;
  final String profession;
  final double rating;
  final int reviews;
  final int hourlyRate;
  final double distance;
  final bool isAvailable;
  final List<String> skills;

  Worker({
    required this.name,
    required this.profession,
    required this.rating,
    required this.reviews,
    required this.hourlyRate,
    required this.distance,
    required this.isAvailable,
    required this.skills,
  });
}