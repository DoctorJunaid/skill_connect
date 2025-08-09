import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/premium_animations.dart';
import '../../widgets/stacked_cards.dart';
import '../../widgets/location_picker.dart';
import '../../widgets/enhanced_worker_card.dart';
import '../../theme/app_theme.dart';
import '../search/enhanced_search_screen.dart';
import '../notifications/notifications_screen.dart';
import '../booking/book_service_screen.dart';

import '../../providers/service_provider.dart';
import '../../services/location_service.dart';

class PremiumHomeScreen extends StatefulWidget {
  const PremiumHomeScreen({super.key});

  @override
  State<PremiumHomeScreen> createState() => _PremiumHomeScreenState();
}

class _PremiumHomeScreenState extends State<PremiumHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _cardController;
  late AnimationController _floatingController;

  String _currentLocation = 'Detecting location...';
  bool _isLocationLoading = true;

  List<FeaturedService> get _featuredServices {
    final serviceProvider = Provider.of<ServiceProviderProvider>(context, listen: false);
    final providers = serviceProvider.searchResults;
    
    if (providers.isEmpty) {
      return [
        FeaturedService(
          title: 'Plumbing Specialist',
          subtitle: 'Emergency Response',
          description: 'Available 24/7 for all plumbing needs',
          rating: 4.9,
          price: 75,
          image: 'assets/services/plumbing.png',
          color: AppTheme.plumbingColor,
          isExpert: true,
          category: 'Plumbing',
        ),
        FeaturedService(
          title: 'Electrical Expert',
          subtitle: 'Licensed Professional',
          description: 'Home & Commercial electrical work',
          rating: 4.8,
          price: 85,
          image: 'assets/services/electrical.png',
          color: AppTheme.electricalColor,
          isExpert: true,
          category: 'Electrical',
        ),
        FeaturedService(
          title: 'Garden Maintenance',
          subtitle: 'Green Thumb Pro',
          description: 'Professional lawn & garden care',
          rating: 4.9,
          price: 65,
          image: 'assets/services/gardening.png',
          color: AppTheme.gardeningColor,
          isExpert: true,
          category: 'Gardening',
        ),
      ];
    }
    
    return providers.take(3).map((provider) {
      return FeaturedService(
        title: '${provider.category} Expert',
        subtitle: provider.profile.fullName,
        description: provider.description.length > 30 
            ? '${provider.description.substring(0, 30)}...'
            : provider.description,
        rating: provider.rating,
        price: provider.hourlyRate.toInt(),
        image: 'assets/services/${provider.category.toLowerCase()}.png',
        color: AppTheme.getServiceColor(provider.category),
        isExpert: provider.rating >= 4.5,
        category: provider.category,
        providerId: provider.id,
      );
    }).toList();
  }

  List<RecommendedWorker> get _recommendedWorkers {
    final serviceProvider = Provider.of<ServiceProviderProvider>(context, listen: false);
    final realWorkers = serviceProvider.searchResults.where((p) => p.rating >= 4.5).take(5).toList();
    
    if (realWorkers.isNotEmpty) {
      return realWorkers.map((worker) => RecommendedWorker(
        name: worker.profile.fullName,
        category: worker.category,
        rating: worker.rating,
        totalReviews: worker.totalReviews,
        hourlyRate: worker.hourlyRate,
        isRecommended: worker.rating >= 4.5,
        providerId: worker.id,
      )).toList();
    }
    
    // Demo data when no real workers are available
    return [
      RecommendedWorker(
        name: 'Sarah Johnson',
        category: 'Plumbing',
        rating: 4.9,
        totalReviews: 127,
        hourlyRate: 75.0,
        isRecommended: true,
      ),
      RecommendedWorker(
        name: 'Mike Chen',
        category: 'Electrical',
        rating: 4.8,
        totalReviews: 89,
        hourlyRate: 85.0,
        isRecommended: true,
      ),
      RecommendedWorker(
        name: 'Emma Rodriguez',
        category: 'Gardening',
        rating: 4.9,
        totalReviews: 156,
        hourlyRate: 65.0,
        isRecommended: true,
      ),
      RecommendedWorker(
        name: 'David Thompson',
        category: 'Cleaning',
        rating: 4.7,
        totalReviews: 203,
        hourlyRate: 45.0,
        isRecommended: true,
      ),
      RecommendedWorker(
        name: 'Lisa Park',
        category: 'Handyman',
        rating: 4.8,
        totalReviews: 94,
        hourlyRate: 70.0,
        isRecommended: true,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _cardController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _headerController.forward();
    _cardController.forward();
    _floatingController.repeat(reverse: true);
    
    _loadData();
    _initializeLocation();
  }

  Future<void> _loadData() async {
    final serviceProvider = Provider.of<ServiceProviderProvider>(context, listen: false);
    
    try {
      await serviceProvider.searchProviders();
    } catch (e) {
      // Handle error silently or show user-friendly message
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load data: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _initializeLocation() async {
    try {
      LocationPermissionResult permissionResult = await LocationService.instance.initialize();
      
      if (permissionResult == LocationPermissionResult.granted) {
        final result = await LocationService.instance.getCurrentLocation();
        if (result.isSuccess && result.position != null) {
          setState(() {
            _currentLocation = LocationService.instance.getLocationDisplayText();
            _isLocationLoading = false;
          });
        } else {
          setState(() {
            _currentLocation = 'Tap to set location';
            _isLocationLoading = false;
          });
        }
      } else {
        String message = _getLocationErrorMessage(permissionResult);
        setState(() {
          _currentLocation = message;
          _isLocationLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _currentLocation = 'Tap to set location';
        _isLocationLoading = false;
      });
    }
  }

  String _getLocationErrorMessage(LocationPermissionResult result) {
    switch (result) {
      case LocationPermissionResult.denied:
        return 'Tap to enable location';
      case LocationPermissionResult.permanentlyDenied:
        return 'Location access denied';
      case LocationPermissionResult.serviceDisabled:
        return 'Location services disabled';
      default:
        return 'Location not available';
    }
  }

  void _showLocationPicker() async {
    // First try to get current location
    if (_currentLocation.contains('Tap to') || _currentLocation.contains('denied') || _currentLocation.contains('disabled')) {
      try {
        final result = await LocationService.instance.getCurrentLocation();
        if (result.isSuccess && result.position != null) {
          setState(() {
            _currentLocation = LocationService.instance.getLocationDisplayText();
          });
          return;
        }
      } catch (e) {
        // Continue to show location picker
      }
    }

    // Show location picker modal
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: LocationPicker(
          onLocationSelected: (address) {
            setState(() {
              _currentLocation = address;
            });
            LocationService.instance.setManualLocation(address);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _headerController.dispose();
    _cardController.dispose();
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedGradientBackground(
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAnimatedHeader(),
              _buildLocationSection(),
              _buildSearchSection(),
              _buildFeaturedServices(),
              _buildRecommendedSection(),
            ],
          ),
        ),
      ),
    );
  } 
 Widget _buildAnimatedHeader() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            // Welcome text without user name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 100.ms, delay: 0.ms)
                      .slideX(begin: -0.3, end: 0, curve: Curves.easeOutBack),

                  Text(
                    'Find skilled professionals near you',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 100.ms, delay: 25.ms)
                      .slideX(begin: -0.3, end: 0, curve: Curves.easeOutBack),
                ],
              ),
            ),

            // Animated Notification Bell
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationsScreen(),
                  ),
                );
              },
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.cardWhite,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryAccent.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.notifications_outlined,
                  color: AppTheme.textPrimary,
                  size: 24,
                ),
              ),
            )
                .animate()
                .scale(duration: 100.ms, delay: 50.ms)
                .then()
                .shake(duration: 200.ms, hz: 2),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        child: GestureDetector(
          onTap: _showLocationPicker,
          child: Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                color: AppTheme.primaryAccent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _isLocationLoading
                    ? Row(
                        children: [
                          SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.primaryAccent,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Detecting location...',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        _currentLocation,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppTheme.textSecondary,
                size: 20,
              ),
            ],
          ),
        )
            .animate()
            .fadeIn(duration: 100.ms, delay: 75.ms)
            .slideY(begin: 0.3, end: 0, curve: Curves.easeOutBack),
      ),
    );
  }

  Widget _buildSearchSection() {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Find a skilled worker',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            )
                .animate()
                .fadeIn(duration: 100.ms, delay: 100.ms)
                .slideY(begin: 0.3, end: 0, curve: Curves.easeOutBack),

            const SizedBox(height: 20),

            // Modern Search Bar
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EnhancedSearchScreen(),
                  ),
                );
              },
              child: PremiumFloatingWidget(
                intensity: 2,
                duration: const Duration(seconds: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.cardWhite,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryAccent.withValues(alpha: 0.15),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: AppTheme.electricalColor.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      PremiumPulseEffect(
                        child: Icon(
                          Icons.search_rounded,
                          color: AppTheme.primaryAccent,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Enter service type or keyword',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      PremiumGlowEffect(
                        glowColor: AppTheme.primaryAccent,
                        glowRadius: 15,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.gradientStart,
                                AppTheme.gradientEnd,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.tune_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
                .animate()
                .fadeIn(duration: 100.ms, delay: 125.ms)
                .slideY(begin: 0.5, end: 0, curve: Curves.easeOutBack),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedServices() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Featured services',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            )
                .animate()
                .fadeIn(duration: 100.ms, delay: 150.ms)
                .slideX(begin: -0.3, end: 0, curve: Curves.easeOutBack),
          ),

          const SizedBox(height: 20),

          // Modern Stacked Cards Animation
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            child: StackedCards(
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 4),
              cards: _featuredServices.map((service) {
                return ModernServiceCard(
                  title: service.title,
                  subtitle: service.subtitle,
                  description: service.description,
                  rating: service.rating,
                  price: service.price,
                  color: service.color,
                  isExpert: service.isExpert,
                  category: service.category,
                  onTap: () {
                    if (service.providerId != null) {
                      final provider = Provider.of<ServiceProviderProvider>(context, listen: false)
                          .searchResults
                          .firstWhere((p) => p.id == service.providerId);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookServiceScreen(provider: provider),
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EnhancedSearchScreen(category: service.category),
                        ),
                      );
                    }
                  },
                );
              }).toList(),
            ),
          )
              .animate()
              .fadeIn(duration: 150.ms, delay: 175.ms)
              .slideY(begin: 0.3, end: 0, curve: Curves.easeOutBack),
        ],
      ),
    );
  }

  Widget _buildRecommendedSection() {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.only(top: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Recommended for you',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              )
                  .animate()
                  .fadeIn(duration: 100.ms, delay: 225.ms)
                  .slideX(begin: -0.3, end: 0, curve: Curves.easeOutBack),
            ),

            const SizedBox(height: 20),

            // Improved Recommended Cards with better spacing and responsive design
            ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _recommendedWorkers.length > 5 ? 5 : _recommendedWorkers.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final worker = _recommendedWorkers[index];
                return EnhancedWorkerCard(
                  name: worker.name,
                  category: worker.category,
                  rating: worker.rating,
                  totalReviews: worker.totalReviews,
                  hourlyRate: worker.hourlyRate,
                  isRecommended: worker.isRecommended,
                  onTap: () {
                    if (worker.providerId != null) {
                      final serviceProvider = Provider.of<ServiceProviderProvider>(context, listen: false);
                      try {
                        final provider = serviceProvider.searchResults
                            .firstWhere((p) => p.id == worker.providerId);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookServiceScreen(provider: provider),
                          ),
                        );
                      } catch (e) {
                        // Provider not found, show search screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EnhancedSearchScreen(category: worker.category),
                          ),
                        );
                      }
                    } else {
                      // Demo worker - show search screen for category
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EnhancedSearchScreen(category: worker.category),
                        ),
                      );
                    }
                  },
                )
                    .animate()
                    .slideY(
                      begin: 0.3,
                      end: 0,
                      duration: 400.ms,
                      delay: Duration(milliseconds: 250 + index * 100),
                    )
                    .fadeIn(
                      duration: 300.ms,
                      delay: Duration(milliseconds: 250 + index * 100),
                    );
              },
            ),

            const SizedBox(height: 100), // Bottom navigation space
          ],
        ),
      ),
    );
  }
}

class FeaturedService {
  final String title;
  final String subtitle;
  final String description;
  final double rating;
  final int price;
  final String image;
  final Color color;
  final bool isExpert;
  final String category;
  final String? providerId;

  FeaturedService({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.rating,
    required this.price,
    required this.image,
    required this.color,
    required this.isExpert,
    required this.category,
    this.providerId,
  });
}

class RecommendedWorker {
  final String name;
  final String category;
  final double rating;
  final int totalReviews;
  final double hourlyRate;
  final bool isRecommended;
  final String? providerId;

  RecommendedWorker({
    required this.name,
    required this.category,
    required this.rating,
    required this.totalReviews,
    required this.hourlyRate,
    required this.isRecommended,
    this.providerId,
  });
}