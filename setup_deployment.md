# 🚀 SkillConnect Deployment Setup Script

## Quick Setup Commands

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Update Supabase Configuration
Replace the placeholders in `lib/services/supabase_service.dart`:
```dart
static const String supabaseUrl = 'YOUR_ACTUAL_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_ACTUAL_SUPABASE_ANON_KEY';
```

### 3. Run Database Setup (Copy to Supabase SQL Editor)
```sql
-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create profiles table
CREATE TABLE profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  full_name TEXT NOT NULL,
  phone TEXT,
  avatar_url TEXT,
  user_type TEXT CHECK (user_type IN ('customer', 'provider')) DEFAULT 'customer',
  address TEXT,
  latitude DECIMAL,
  longitude DECIMAL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create service_providers table
CREATE TABLE service_providers (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  category TEXT NOT NULL,
  subcategories TEXT[],
  experience_years INTEGER,
  hourly_rate DECIMAL(10,2),
  description TEXT,
  skills TEXT[],
  availability JSONB,
  is_verified BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  rating DECIMAL(3,2) DEFAULT 0,
  total_reviews INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create bookings table
CREATE TABLE bookings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  customer_id UUID REFERENCES profiles(id),
  provider_id UUID REFERENCES service_providers(id),
  service_type TEXT NOT NULL,
  scheduled_date TIMESTAMP WITH TIME ZONE,
  address TEXT NOT NULL,
  estimated_price DECIMAL(10,2),
  final_price DECIMAL(10,2),
  status TEXT CHECK (status IN ('pending', 'confirmed', 'in_progress', 'completed', 'cancelled')) DEFAULT 'pending',
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create reviews table
CREATE TABLE reviews (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  customer_id UUID REFERENCES profiles(id),
  provider_id UUID REFERENCES service_providers(id),
  booking_id UUID REFERENCES bookings(id),
  rating INTEGER CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create conversations table
CREATE TABLE conversations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  customer_id UUID REFERENCES profiles(id),
  provider_id UUID REFERENCES service_providers(id),
  booking_id UUID REFERENCES bookings(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create messages table
CREATE TABLE messages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  conversation_id UUID REFERENCES conversations(id) ON DELETE CASCADE,
  sender_id UUID REFERENCES profiles(id),
  content TEXT NOT NULL,
  message_type TEXT DEFAULT 'text',
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE service_providers ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Users can view own profile" ON profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Anyone can view service providers" ON service_providers
  FOR SELECT USING (is_active = true);

CREATE POLICY "Providers can update own profile" ON service_providers
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can view own bookings" ON bookings
  FOR SELECT USING (
    auth.uid() = customer_id OR 
    auth.uid() IN (SELECT user_id FROM service_providers WHERE id = provider_id)
  );

CREATE POLICY "Users can create bookings" ON bookings
  FOR INSERT WITH CHECK (auth.uid() = customer_id);

CREATE POLICY "Users can view relevant reviews" ON reviews
  FOR SELECT USING (true);

CREATE POLICY "Users can create reviews" ON reviews
  FOR INSERT WITH CHECK (auth.uid() = customer_id);
```

### 4. Insert Sample Data (Optional for Testing)
```sql
-- Insert sample profiles (run after creating test users)
INSERT INTO profiles (id, full_name, phone, user_type) VALUES
  ('user-id-1', 'Ahmed Hassan', '+1234567890', 'provider'),
  ('user-id-2', 'Sarah Johnson', '+1234567891', 'provider'),
  ('user-id-3', 'Mike Rodriguez', '+1234567892', 'provider');

-- Insert sample service providers
INSERT INTO service_providers (user_id, category, hourly_rate, description, skills, is_verified, rating, total_reviews) VALUES
  ('user-id-1', 'Electrical', 75.00, 'Licensed electrician with 8+ years experience', ARRAY['Wiring', 'Lighting', 'Panel Installation'], true, 4.9, 127),
  ('user-id-2', 'Plumbing', 85.00, 'Expert plumber specializing in emergency repairs', ARRAY['Pipe Repair', 'Drain Cleaning', 'Fixture Installation'], true, 4.8, 89),
  ('user-id-3', 'Gardening', 45.00, 'Professional gardener with landscape expertise', ARRAY['Lawn Care', 'Landscaping', 'Tree Trimming'], true, 4.7, 64);
```

### 5. Test the App
```bash
# Run on emulator/device
flutter run

# Run tests
flutter test

# Build for production
flutter build apk --release  # Android
flutter build ios --release  # iOS
```

## 🔧 Development Mode Features

The app includes mock data that works without Supabase connection for development:

### Mock Data Includes:
- ✅ 5 Sample service providers
- ✅ Different service categories
- ✅ Realistic ratings and reviews
- ✅ Proper pricing structure
- ✅ Skills and descriptions

### Real Features Working:
- ✅ Authentication flow (UI ready)
- ✅ Search with filters
- ✅ Service booking flow
- ✅ Profile management
- ✅ Booking history
- ✅ Review system
- ✅ Real-time animations
- ✅ Service-specific theming

## 🎯 Production Checklist

### Before Going Live:
- [ ] Replace Supabase URLs with production values
- [ ] Set up proper authentication
- [ ] Configure storage buckets
- [ ] Test all user flows
- [ ] Set up push notifications
- [ ] Configure payment processing
- [ ] Add error tracking (Sentry/Crashlytics)
- [ ] Performance testing
- [ ] Security audit

### App Store Preparation:
- [ ] App icons (all sizes)
- [ ] Screenshots for store listings
- [ ] App descriptions
- [ ] Privacy policy
- [ ] Terms of service
- [ ] App signing certificates

## 🚨 Important Notes

1. **Security**: Never commit real Supabase keys to version control
2. **Testing**: Always test on physical devices before release
3. **Performance**: Monitor app performance and optimize as needed
4. **Updates**: Plan for regular updates and feature additions

## 📞 Support

For deployment help:
- Check DEPLOYMENT_GUIDE.md for detailed instructions
- Review Supabase documentation
- Test thoroughly before production release

---
**Ready for Production!** 🎉