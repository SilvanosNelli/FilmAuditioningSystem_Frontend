# CineFrame Frontend - Quick Start Guide

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.10.8+
- Backend running on `http://localhost:3000`

### Installation & Run

```bash
# Navigate to frontend directory
cd Frontend/filmaudition

# Get dependencies
flutter pub get

# Run the app
flutter run
```

## 📁 Quick Navigation

### Project Structure Overview

```
lib/
├── config/          → Theme & API configuration
├── models/          → Data models
├── services/        → API & Auth services
├── screens/         → UI screens by user role
└── utils/           → Helper utilities
```

### Key Files to Know

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point & routing |
| `lib/config/app_theme.dart` | iOS design system |
| `lib/config/app_config.dart` | API endpoints & constants |
| `lib/services/auth_provider.dart` | Authentication state |
| `lib/services/api_service.dart` | Backend API calls |

## 🎨 Design System

### Colors
- **Primary Blue**: `#0A84FF` (System Blue)
- **Accent Orange**: `#FF9500`
- **Success Green**: `#34C759`
- **Error Red**: `#FF3B30`
- **Background**: `#F2F2F7` (Light Gray)

### Spacing
- Use constants: `spacing8`, `spacing12`, `spacing16`, `spacing20`, `spacing24`, `spacing32`
- Don't hardcode padding/margin values

## 📱 User Flows

### Talent User
1. Splash Screen → Login → Talent Dashboard
2. Dashboard tabs: Portfolio | Opportunities | Interviews | Profile
3. Can upload portfolio, apply for auditions, track interviews

### Filmmaker User
1. Splash Screen → Login → (Pending Approval) → Filmmaker Dashboard
2. Dashboard tabs: Talents | Opportunities | Interviews | Profile
3. Can search talents, create auditions, schedule interviews
4. Must wait for admin approval before full access

### Admin User
1. Splash Screen → Login → Admin Dashboard
2. Manage users, approve filmmakers, view activity logs
3. Access to system health and server management

## 🔐 Authentication

### Flow
```
User Input → Login Service → API → Token Saved → Navigate Based on Role
```

### Token Storage
- Stored in `FlutterSecureStorage` (encrypted)
- Automatically added to API requests via Dio interceptor
- Cleared on logout

## 🌐 API Integration

### Making API Calls

```dart
// Example: Get user profile
final apiService = ApiService();
try {
  final user = await apiService.getUserProfile();
  // Handle response
} catch (e) {
  // Handle error
}
```

### Key Services
- `ApiService`: All HTTP requests
- `AuthProvider`: Login, register, logout logic

## 📝 Common Tasks

### Add New Screen
1. Create file in `lib/screens/[role]/`
2. Create StatefulWidget or StatelessWidget
3. Add route in `main.dart`
4. Navigate using `Navigator.pushNamed('/route')`

### Change API Endpoint
Edit `lib/config/app_config.dart`:
```dart
static const String baseUrl = 'http://your-api:port';
```

### Update Colors/Spacing
Edit `lib/config/app_theme.dart` and use the constants:
```dart
const EdgeInsets.all(AppTheme.spacing16)
const Color = AppTheme.primaryColor
```

### Add New Dependency
```bash
flutter pub add package_name
```

## 🐛 Debugging Tips

### View Logs
```bash
flutter run -v
```

### Clear Everything
```bash
flutter clean
flutter pub get
flutter run
```

### Common Errors

| Error | Solution |
|-------|----------|
| "Connection refused" | Start backend server on localhost:3000 |
| "Dependency not found" | Run `flutter pub get` |
| "Widget not found" | Check file name and import path |

## 📊 App Architecture

```
┌─────────────────────────────────────┐
│         UI Screens                   │
│  (Talent/Filmmaker/Admin)           │
└────────────────┬────────────────────┘
                 │
┌────────────────▼────────────────────┐
│      State Management                │
│      (AuthProvider)                 │
└────────────────┬────────────────────┘
                 │
┌────────────────▼────────────────────┐
│      Services                        │
│ (ApiService, AuthService)           │
└────────────────┬────────────────────┘
                 │
┌────────────────▼────────────────────┐
│      Backend API                     │
│   (http://localhost:3000)           │
└─────────────────────────────────────┘
```

## 📚 Current Features

- ✅ Complete authentication flow
- ✅ Role-based dashboards (Talent/Filmmaker/Admin)
- ✅ iOS/iPadOS 26 design system
- ✅ API service layer
- ✅ Secure token storage
- ✅ Navigation routing
- ✅ Form validation framework

## 🔄 Next Implementation Steps

1. **Connect to Backend**: Map API responses to models
2. **Portfolio Upload**: Implement image/video upload
3. **Real-time Updates**: Add WebSocket for notifications
4. **Offline Mode**: Implement local caching
5. **Push Notifications**: FCM integration
6. **Testing**: Add unit and widget tests

## 🆘 Need Help?

- Check `README_FRONTEND.md` for detailed documentation
- Review `Frontend_Pages.md` for design requirements
- Check Postman collection for API details
- Review `app_config.dart` for available endpoints

## 💡 Tips for Development

- Use `Consumer<AuthProvider>` to access user state in UI
- Always use AppTheme constants for consistency
- Test on both Android and iOS
- Keep API calls in services, not in UI
- Use meaningful variable and function names

---

**Ready to start building?** Run `flutter run` and see the splash screen! 🎬
