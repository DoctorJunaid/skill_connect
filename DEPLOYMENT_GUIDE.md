# 🚀 SkillConnect Deployment Guide

## �  Overview
SkillConnect is a premium home services marketplace app connecting customers with skilled service providers. This guide covers everything needed for deployment and ongoing maintenance.

## 🏗️ Architecture Overview

### Frontend (Flutter)
- **Framework**: Flutter 3.x with Material 3
- **State Management**: Provider pattern
- **Authentication**: Supabase Auth
- **Database**: Supabase PostgreSQL
- **Real-time**: Supabase Realtime subscriptions

### Backend (Supabase)
- **Database**: PostgreSQL with Row Level Security (RLS)
- **Authentication**: Built-in auth with email/password
- **Storage**: File storage for avatars and service images
- **Real-time**: WebSocket connections for live updates

## 🗄️ Database Schema

### Core Tables

#### 1. profiles (User profiles)
```sql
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
```

#### 2. service_providers (Service provider details)
```sql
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
```

#### 3. bookings (Service bookings)
```sql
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
```

#### 4. reviews (Service reviews)
```sql
CREATE TABLE reviews (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  customer_id UUID REFERENCES profiles(id),
  provider_id UUID REFERENCES service_providers(id),
  booking_id UUID REFERENCES bookings(id),
  rating INTEGER CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

#### 5. conversations (Chat conversations)
```sql
CREATE TABLE conversations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  customer_id UUID REFERENCES profiles(id),
  provider_id UUID REFERENCES service_providers(id),
  booking_id UUID REFERENCES bookings(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

#### 6. messages (Chat messages)
```sql
CREATE TABLE messages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  conversation_id UUID REFERENCES conversations(id) ON DELETE CASCADE,
  sender_id UUID REFERENCES profiles(id),
  content TEXT NOT NULL,
  message_type TEXT DEFAULT 'text',
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

## 🔐 Row Level Security (RLS) Policies

### Enable RLS on all tables:
```sql
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE service_providers ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
```

### Sample RLS Policies:
```sql
-- Profiles: Users can only see and edit their own profile
CREATE POLICY "Users can view own profile" ON profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id);

-- Service providers: Public read, owner write
CREATE POLICY "Anyone can view service providers" ON service_providers
  FOR SELECT USING (is_active = true);

CREATE POLICY "Providers can update own profile" ON service_providers
  FOR UPDATE USING (auth.uid() = user_id);

-- Bookings: Customers and providers can see their bookings
CREATE POLICY "Users can view own bookings" ON bookings
  FOR SELECT USING (
    auth.uid() = customer_id OR 
    auth.uid() IN (SELECT user_id FROM service_providers WHERE id = provider_id)
  );
```

## 🚀 Supabase Setup Instructions

### 1. Create Supabase Project
1. Go to [supabase.com](https://supabase.com)
2. Create new project
3. Note down your project URL and anon key

### 2. Database Setup
1. Go to SQL Editor in Supabase dashboard
2. Run the table creation scripts above
3. Set up RLS policies
4. Create database functions for complex queries

### 3. Authentication Setup
1. Enable email authentication
2. Configure email templates
3. Set up OAuth providers (optional)

### 4. Storage Setup
1. Create bucket for avatars: `avatars`
2. Create bucket for service images: `service-images`
3. Set up storage policies

## 📱 Flutter App Configuration

### 1. Environment Variables
Create `.env` file in project root:
```
SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_anon_key
```

### 2. Update Supabase Service
Update `lib/services/supabase_service.dart`:
```dart
static const String supabaseUrl = 'YOUR_ACTUAL_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_ACTUAL_SUPABASE_ANON_KEY';
```

### 3. Dependencies
Ensure these are in `pubspec.yaml`:
```yaml
dependencies:
  supabase_flutter: ^2.0.0
  provider: ^6.1.1
  shared_preferences: ^2.2.2
  image_picker: ^1.0.4
  geolocator: ^10.1.0
  permission_handler: ^11.0.1
```

## 🎯 Key Features Implementation Status

### ✅ Completed Features
- [x] Premium UI with animations
- [x] Service-specific color theming
- [x] Authentication screens
- [x] Home screen with featured services
- [x] Search functionality
- [x] Booking flow
- [x] Profile management
- [x] Supabase integration setup

### 🚧 Features to Implement
- [ ] Real-time chat system
- [ ] Payment integration (Stripe/PayPal)
- [ ] Push notifications
- [ ] Location-based search
- [ ] Service provider onboarding
- [ ] Review and rating system
- [ ] Admin dashboard

## 🔧 Development Workflow

### 1. Local Development
```bash
# Clone repository
git clone <repository-url>
cd skill_connect

# Install dependencies
flutter pub get

# Run app
flutter run
```

### 2. Testing
```bash
# Run tests
flutter test

# Run integration tests
flutter drive --target=test_driver/app.dart
```

### 3. Build for Production
```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release
```

## 📦 Deployment Checklist

### Pre-deployment
- [ ] Update Supabase URLs in code
- [ ] Test all authentication flows
- [ ] Verify database connections
- [ ] Test on physical devices
- [ ] Performance optimization
- [ ] Security audit

### App Store Deployment
- [ ] Create app store listings
- [ ] Prepare screenshots and descriptions
- [ ] Set up app signing
- [ ] Submit for review

### Post-deployment
- [ ] Monitor crash reports
- [ ] Track user analytics
- [ ] Monitor database performance
- [ ] Set up backup strategies

## 🔍 Important File Locations

### Core Files
- **Main App**: `lib/main.dart`
- **Theme**: `lib/theme/app_theme.dart`
- **Supabase Service**: `lib/services/supabase_service.dart`
- **Auth Provider**: `lib/providers/auth_provider.dart`

### Screens
- **Home**: `lib/screens/home/premium_home_screen.dart`
- **Authentication**: `lib/screens/auth/`
- **Booking**: `lib/screens/booking/`
- **Profile**: `lib/screens/profile/`

### Models
- **User**: `lib/models/user_model.dart`
- **Service Provider**: `lib/models/service_provider_model.dart`
- **Booking**: `lib/models/booking_model.dart`

## 🚨 Critical Security Notes

1. **Never commit Supabase keys to version control**
2. **Always use RLS policies**
3. **Validate all user inputs**
4. **Use HTTPS only**
5. **Implement proper error handling**

## 📊 Monitoring & Analytics

### Supabase Dashboard
- Monitor database performance
- Track API usage
- Review authentication metrics

### App Analytics
- User engagement metrics
- Feature usage tracking
- Crash reporting
- Performance monitoring

## 🆘 Troubleshooting

### Common Issues
1. **Supabase connection fails**: Check URL and keys
2. **Authentication not working**: Verify RLS policies
3. **Slow queries**: Add database indexes
4. **App crashes**: Check error logs

### Support Contacts
- **Developer**: [Your contact info]
- **Supabase Support**: support@supabase.com
- **Flutter Community**: flutter.dev/community

## 📈 Future Enhancements

### Phase 2 Features
- Multi-language support
- Advanced search filters
- Service provider analytics
- Subscription plans
- Referral system

### Phase 3 Features
- AI-powered matching
- Video consultations
- IoT device integration
- Advanced reporting
- White-label solutions

---

**Last Updated**: January 2025
**Version**: 1.0.0
**Status**: Ready for Deployment 🚀