import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/service_provider_model.dart';
import '../models/booking_model.dart';

class ServiceProviderProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService.instance;
  
  List<ServiceProviderModel> _providers = [];
  List<ServiceProviderModel> _searchResults = [];
  List<ServiceProviderModel> _featuredProviders = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedCategory;

  List<ServiceProviderModel> get providers => _providers;
  List<ServiceProviderModel> get searchResults => _searchResults;
  List<ServiceProviderModel> get featuredProviders => _featuredProviders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get selectedCategory => _selectedCategory;

  Future<void> loadProviders({
    String? category,
    double? latitude,
    double? longitude,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _supabaseService.getServiceProviders(
        category: category,
        latitude: latitude,
        longitude: longitude,
      );

      _providers = data.map((json) => ServiceProviderModel.fromJson(json)).toList();
      
      // Get featured providers (top rated)
      _featuredProviders = _providers
          .where((p) => p.rating >= 4.5)
          .take(5)
          .toList();

    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void setSelectedCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
    loadProviders(category: category);
  }

  // Search providers with filters
  Future<void> searchProviders({
    String? query,
    String? category,
    String sortBy = 'rating',
    double? maxPrice,
    double? maxDistance,
    bool availableNow = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _supabaseService.getServiceProviders(
        category: category,
      );
      
      List<ServiceProviderModel> results = 
          data.map((json) => ServiceProviderModel.fromJson(json)).toList();

      // Apply filters
      if (query != null && query.isNotEmpty) {
        results = results.where((provider) {
          return provider.profile.fullName.toLowerCase().contains(query.toLowerCase()) ||
                 provider.category.toLowerCase().contains(query.toLowerCase()) ||
                 provider.description.toLowerCase().contains(query.toLowerCase()) ||
                 provider.skills.any((skill) => 
                     skill.toLowerCase().contains(query.toLowerCase()));
        }).toList();
      }

      if (maxPrice != null) {
        results = results.where((p) => p.hourlyRate <= maxPrice).toList();
      }

      if (availableNow) {
        results = results.where((p) => p.isAvailable).toList();
      }

      // Sort results
      switch (sortBy) {
        case 'rating':
          results.sort((a, b) => b.rating.compareTo(a.rating));
          break;
        case 'price_low':
          results.sort((a, b) => a.hourlyRate.compareTo(b.hourlyRate));
          break;
        case 'price_high':
          results.sort((a, b) => b.hourlyRate.compareTo(a.hourlyRate));
          break;
        case 'reviews':
          results.sort((a, b) => b.totalReviews.compareTo(a.totalReviews));
          break;
        case 'distance':
          // TODO: Implement distance sorting with user location
          break;
      }

      _searchResults = results;
      
    } catch (e) {
      _errorMessage = e.toString();
      // Load mock data for development
      _loadMockData();
    }

    _isLoading = false;
    notifyListeners();
  }

  List<ServiceProviderModel> getProvidersByCategory(String category) {
    return _providers.where((p) => p.category.toLowerCase() == category.toLowerCase()).toList();
  }

  // Clear search results
  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Create booking method
  Future<void> createBooking({
    required String providerId,
    required String serviceType,
    required DateTime scheduledDate,
    required String address,
    required double estimatedPrice,
    String? description,
  }) async {
    try {
      await _supabaseService.createBooking(
        providerId: providerId,
        serviceType: serviceType,
        scheduledDate: scheduledDate,
        address: address,
        estimatedPrice: estimatedPrice,
        description: description ?? '',
      );
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Mock data for development (remove when Supabase is connected)
  void _loadMockData() {
    _searchResults = [
      ServiceProviderModel(
        id: '1',
        userId: 'user1',
        category: 'Electrical',
        description: 'Licensed electrician with 8+ years experience in residential and commercial electrical work.',
        hourlyRate: 75.0,
        skills: ['Wiring', 'Lighting', 'Panel Installation', 'Troubleshooting'],
        latitude: 40.7128,
        longitude: -74.0060,
        address: '123 Main St, New York, NY',
        isAvailable: true,
        isVerified: true,
        rating: 4.9,
        totalReviews: 127,
        profile: UserProfile(
          fullName: 'Ahmed Hassan',
          phone: '+1234567890',
          avatarUrl: null,
        ),
        reviews: [],
      ),
      ServiceProviderModel(
        id: '2',
        userId: 'user2',
        category: 'Plumbing',
        description: 'Expert plumber specializing in emergency repairs and bathroom renovations.',
        hourlyRate: 85.0,
        skills: ['Pipe Repair', 'Drain Cleaning', 'Fixture Installation', 'Water Heater'],
        latitude: 40.7589,
        longitude: -73.9851,
        address: '456 Oak Ave, New York, NY',
        isAvailable: true,
        isVerified: true,
        rating: 4.8,
        totalReviews: 89,
        profile: UserProfile(
          fullName: 'Sarah Johnson',
          phone: '+1234567891',
          avatarUrl: null,
        ),
        reviews: [],
      ),
      ServiceProviderModel(
        id: '3',
        userId: 'user3',
        category: 'Gardening',
        description: 'Professional gardener with expertise in landscape design and maintenance.',
        hourlyRate: 45.0,
        skills: ['Lawn Care', 'Landscaping', 'Tree Trimming', 'Plant Care'],
        latitude: 40.7505,
        longitude: -73.9934,
        address: '789 Pine St, New York, NY',
        isAvailable: false,
        isVerified: true,
        rating: 4.7,
        totalReviews: 64,
        profile: UserProfile(
          fullName: 'Mike Rodriguez',
          phone: '+1234567892',
          avatarUrl: null,
        ),
        reviews: [],
      ),
      ServiceProviderModel(
        id: '4',
        userId: 'user4',
        category: 'Cleaning',
        description: 'Professional cleaning service with attention to detail and eco-friendly products.',
        hourlyRate: 55.0,
        skills: ['Deep Cleaning', 'Eco-friendly Products', 'Organization', 'Sanitization'],
        latitude: 40.7282,
        longitude: -74.0776,
        address: '321 Elm St, New York, NY',
        isAvailable: true,
        isVerified: true,
        rating: 4.6,
        totalReviews: 73,
        profile: UserProfile(
          fullName: 'Lisa Chen',
          phone: '+1234567893',
          avatarUrl: null,
        ),
        reviews: [],
      ),
      ServiceProviderModel(
        id: '5',
        userId: 'user5',
        category: 'Carpentry',
        description: 'Master carpenter with over 12 years of experience in custom furniture and home repairs.',
        hourlyRate: 95.0,
        skills: ['Custom Furniture', 'Wood Repair', 'Cabinet Making', 'Trim Work'],
        latitude: 40.7614,
        longitude: -73.9776,
        address: '654 Maple Dr, New York, NY',
        isAvailable: true,
        isVerified: true,
        rating: 4.9,
        totalReviews: 203,
        profile: UserProfile(
          fullName: 'David Wilson',
          phone: '+1234567894',
          avatarUrl: null,
        ),
        reviews: [],
      ),
    ];
  }

  // Mock user bookings for now
  List<BookingModel> get userBookings => [];

  Future<void> loadUserBookings() async {
    // Mock implementation - in real app, load from Supabase
    notifyListeners();
  }

  Future<void> submitReview(String providerId, double rating, String comment) async {
    // Mock implementation - in real app, submit to Supabase
    notifyListeners();
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    // Mock implementation - in real app, update in Supabase
    notifyListeners();
  }}
