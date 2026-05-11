# CineFrame - Flutter Frontend

## Project Overview

CineFrame is a professional film auditioning system built with Flutter and Dart. This mobile application connects filmmakers with talented individuals, streamlining the casting and talent recruitment process.

The frontend is designed with iOS and iPadOS 26 UI styling principles, providing a modern and intuitive user experience across both Android and iOS platforms.

## Project Structure

```
lib/
├── main.dart                          # Entry point with routing setup
├── config/
│   ├── app_theme.dart                # iOS/iPadOS 26 design system theme
│   └── app_config.dart               # API configuration and constants
├── models/
│   └── user_models.dart              # Data models (User, Auth, Portfolio, etc.)
├── services/
│   ├── api_service.dart              # HTTP client for API calls
│   └── auth_provider.dart            # Authentication state management
├── screens/
│   ├── splash/
│   │   └── splash_screen.dart        # Splash screen with CineFrame logo
│   ├── auth/
│   │   ├── login_screen.dart         # Login screen
│   │   └── register_screen.dart      # Registration flow (role selection & multi-step)
│   ├── talent/
│   │   ├── talent_home_screen.dart   # Talent dashboard with bottom navigation
│   │   ├── talent_portfolio_screen.dart    # Portfolio management
│   │   ├── talent_opportunities_screen.dart # Opportunity discovery & applications
│   │   ├── talent_interviews_screen.dart    # Interview tracking
│   │   └── talent_profile_screen.dart       # Profile management
│   ├── filmmaker/
│   │   ├── filmmaker_home_screen.dart      # Filmmaker dashboard
│   │   ├── filmmaker_talents_screen.dart   # Talent search & discovery
│   │   ├── filmmaker_opportunities_screen.dart # Audition management
│   │   ├── filmmaker_interviews_screen.dart    # Interview management
│   │   └── filmmaker_profile_screen.dart       # Profile management
│   ├── admin/
│   │   └── admin_dashboard_screen.dart     # Admin control center
│   └── widgets/                       # Reusable UI components
└── utils/                             # Utility functions
```

## Features Implemented

### 1. Authentication & Onboarding
- **Splash Screen**: Displays CineFrame logo with film clapboard icon
- **Login Screen**: Username and password authentication
- **Registration Flow**: 
  - Role selection (Talent or Filmmaker)
  - Multi-step registration with validation
  - Talent registration: Basic info → Bio & Works → Account details
  - Filmmaker registration: Basic info → About You → Account details

### 2. Talent Features
- **Portfolio Management**: View, upload, edit, and delete portfolio items
- **Opportunities Discovery**: Browse auditions and apply for opportunities
- **Application Tracking**: View applied, shortlisted, and rejected opportunities
- **Interview Management**: Track upcoming, completed, and selected interviews
- **Profile Management**: Edit personal info, manage settings

### 3. Filmmaker Features
- **Talent Search**: Searchable list of available talents
- **Opportunity Management**: Create and manage auditions (Active/History)
- **Application Review**: Track talent applications
- **Interview Scheduling**: Schedule and manage interviews
- **Profile Management**: Edit production company details

### 4. Admin Features
- **Dashboard**: Overview with Recent Activity, Pending Approvals, Server Health
- **User Management**: Manage talents, filmmakers, and administrators
- **Filmmaker Approvals**: Review and approve/reject pending filmmaker applications
- **Activity Logs**: Monitor system activities
- **Server Management**: View and manage server health

### 5. Design & Theming
- **iOS/iPadOS 26 Design System**:
  - System Blue primary color (#0A84FF)
  - Proper spacing, typography, and border radius
  - Cupertino-style components where appropriate
  - Consistent theme across all screens
  - Light mode implementation with proper contrast ratios

### 6. State Management
- **Provider Pattern**: Used for authentication state management
- **AuthProvider**: Handles login, registration, logout, and user state
- **Secure Token Storage**: Using flutter_secure_storage

## Dependencies

The project uses the following key dependencies:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  http: ^1.1.0                    # HTTP client
  provider: ^6.0.0                # State management
  shared_preferences: ^2.2.2      # Local storage
  flutter_secure_storage: ^9.0.0  # Secure token storage
  image_picker: ^1.0.4            # Media selection
  video_player: ^2.7.2            # Video playback
  intl: ^0.19.0                   # Internationalization
  dio: ^5.3.1                     # HTTP client with interceptors
  get_it: ^7.6.0                  # Service locator
```

## Getting Started

### Prerequisites
- Flutter SDK: ^3.10.8
- Dart SDK (included with Flutter)
- Android Studio or Xcode for testing
- Backend server running on `http://localhost:3000`

### Installation

1. **Navigate to Frontend Directory**:
   ```bash
   cd Frontend/filmaudition
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the Application**:
   ```bash
   flutter run
   ```

### Configuration

Update the API base URL in `lib/config/app_config.dart` if your backend is running on a different host:

```dart
static const String baseUrl = 'http://localhost:3000';
```

## API Integration

The application communicates with the backend using RESTful APIs. Key endpoints configured in `app_config.dart`:

- **Authentication**: `/api/v1/auth/login`, `/api/v1/auth/register/*`
- **Users**: `/api/v1/users/*`
- **Talents**: `/api/v1/talents/*`
- **Portfolio**: `/api/v1/portfolio`
- **Auditions**: `/api/v1/auditions`
- **Applications**: `/api/v1/applications`
- **Interviews**: `/api/v1/interviews`
- **Notifications**: `/api/v1/notifications`

Refer to the [Postman Collection](../Docs/PostmanCollection.json) for detailed API documentation.

## Theme Colors

The app uses iOS/iPadOS 26 color scheme:

| Purpose | Color | Hex Code |
|---------|-------|----------|
| Primary (Blue) | System Blue | #0A84FF |
| Secondary | Light Blue | #5AC8FA |
| Success | System Green | #34C759 |
| Accent | System Orange | #FF9500 |
| Background | Light Gray | #F2F2F7 |
| Surface | White | #FFFFFF |
| Error | System Red | #FF3B30 |

## Routing

The application uses named routes for navigation:

- `/splash` - Splash screen
- `/login` - Login page
- `/register` - Registration flow
- `/talent_home` - Talent dashboard
- `/filmmaker_home` - Filmmaker dashboard
- `/admin_dashboard` - Admin panel

## Authentication Flow

1. User opens app → Splash screen
2. Splash checks for existing token → Routes accordingly
3. If no token → Login screen
4. Login/Register → Token saved to secure storage
5. User routed to appropriate dashboard based on role

## Data Storage

- **Secure Token Storage**: Authentication token stored in secure storage
- **Local Preferences**: User role and ID stored in SharedPreferences
- **API Responses**: Data models parsed from JSON responses

## Testing the Application

### Test Credentials

Since the backend is required to be running, you'll need to:

1. Register a new account (Talent or Filmmaker)
2. For Filmmaker accounts: Admin approval is required before accessing features
3. Use login screen to authenticate

### Manual Testing

Test the following workflows:
- User registration flow (both roles)
- Login/Logout
- Navigation between sections
- Profile editing
- Portfolio management (Talent)
- Audition creation (Filmmaker - if approved)

## Next Steps & TODOs

To complete the frontend implementation, consider:

1. **Enhanced Portfolio Management**:
   - Image/video upload with progress indicator
   - Media gallery view with thumbnails

2. **Real-time Features**:
   - WebSocket integration for notifications
   - Real-time application status updates

3. **Advanced Filtering**:
   - Filter opportunities by category, location, date range
   - Advanced talent search with skills filtering

4. **Offline Support**:
   - Implement offline-first architecture
   - Data synchronization when back online

5. **Push Notifications**:
   - FCM integration for mobile push notifications
   - Local notifications for interview reminders

6. **Media Upload**:
   - Implement file upload to backend
   - Progress tracking and resumable uploads

7. **Payment Integration**:
   - If applicable for premium features

8. **Accessibility**:
   - Screen reader support
   - High contrast mode
   - Keyboard navigation

## Troubleshooting

### Common Issues

**Connection Error**: Make sure backend is running on `http://localhost:3000`

**Dependencies Error**: Run `flutter pub get` to resolve dependencies

**Build Error**: Try running `flutter clean` followed by `flutter pub get`

### Debug Mode

Enable verbose logging:
```bash
flutter run -v
```

## Contributing

When adding new features:
1. Follow the existing folder structure
2. Maintain iOS/iPadOS 26 design consistency
3. Update AppTheme if adding new colors/sizes
4. Use Provider for state management
5. Test on both Android and iOS

## License

This project is part of the Film Auditioning System. All rights reserved.

## Support

For issues or questions, refer to:
- [Frontend Pages Documentation](../Docs/Frontend_Pages.md)
- [SRS Documentation](../Docs/SRS.md)
- [Backend README](../Backend/README.md)
