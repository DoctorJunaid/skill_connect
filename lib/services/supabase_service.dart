import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance => _instance ??= SupabaseService._();
  SupabaseService._();

  // TODO: Replace with your actual Supabase credentials
  // For production, consider loading these from a secure config or environment variable.
  static const String supabaseUrl = 'https://tilbsmntqlnpptbauert.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRpbGJzbW50cWxucHB0YmF1ZXJ0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTM4MjAwNDMsImV4cCI6MjA2OTM5NjA0M30.mldymUga90FNJ9wkFLuuHjMHE47p7vqNUDxpfunvVYk';

  SupabaseClient get client => Supabase.instance.client;
  User? get currentUser => client.auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  // Initialize Supabase
  static Future<void> initialize() async {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }

  // Authentication Methods
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'phone': phone,
        'avatar_url': '',
        'user_type': 'customer',
      },
    );
    return response;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign in with Google OAuth
  Future<bool> signInWithGoogle() async {
    try {
      await client.auth.signInWithOAuth(OAuthProvider.google);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Sign in with Facebook OAuth
  Future<bool> signInWithFacebook() async {
    try {
      await client.auth.signInWithOAuth(OAuthProvider.facebook);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> signOut() async {
    await client.auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // User Profile Methods
  Future<Map<String, dynamic>?> getUserProfile() async {
    if (!isLoggedIn) return null;

    try {
      final response = await client
          .from('profiles')
          .select()
          .eq('id', currentUser!.id)
          .single();

      return response;
    } catch (e) {
      // Return basic user data if profile doesn't exist
      return {
        'id': currentUser!.id,
        'full_name': currentUser!.userMetadata?['full_name'] ?? '',
        'email': currentUser!.email,
        'phone': currentUser!.userMetadata?['phone'] ?? '',
        'avatar_url': currentUser!.userMetadata?['avatar_url'] ?? '',
        'user_type': currentUser!.userMetadata?['user_type'] ?? 'customer',
      };
    }
  }

  Future<void> updateUserProfile(Map<String, dynamic> updates) async {
    if (!isLoggedIn) return;

    await client.from('profiles').upsert({
      'id': currentUser!.id,
      ...updates,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // Service Provider Methods
  Future<List<Map<String, dynamic>>> getServiceProviders({
    String? category,
    double? latitude,
    double? longitude,
    double? radiusKm = 50.0,
  }) async {
    var query = client.from('service_providers').select('''
          *,
          profiles!service_providers_user_id_fkey(*)
        ''');

    if (category != null) {
      query = query.eq('category', category);
    }

    final response = await query;
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>?> getServiceProvider(String id) async {
    final response = await client
        .from('service_providers')
        .select('''
          *,
          profiles!service_providers_user_id_fkey(*)
        ''')
        .eq('id', id)
        .single();

    return response;
  }

  // Booking Methods
  Future<String> createBooking({
    required String providerId,
    required String serviceType,
    required DateTime scheduledDate,
    required String address,
    required String description,
    required double estimatedPrice,
  }) async {
    if (!isLoggedIn) throw Exception('User not logged in');

    final response = await client
        .from('bookings')
        .insert({
          'user_id': currentUser!.id,
          'provider_id': providerId,
          'service_type': serviceType,
          'scheduled_date': scheduledDate.toIso8601String(),
          'address': address,
          'description': description,
          'estimated_price': estimatedPrice,
          'status': 'pending',
        })
        .select()
        .single();

    return response['id'];
  }

  Future<List<Map<String, dynamic>>> getUserBookings() async {
    if (!isLoggedIn) return [];

    final response = await client
        .from('bookings')
        .select('''
          *,
          service_providers!bookings_provider_id_fkey(
            *,
            profiles!service_providers_user_id_fkey(*)
          )
        ''')
        .eq('user_id', currentUser!.id)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }
}
