# API Integration Guide

## Overview

The frontend is fully scaffolded and ready for API integration. This guide shows where to add real API calls and how to wire them to the UI.

## API Service Layer

### Location
`lib/services/api_service.dart`

### Current Status
- ✅ DIO HTTP client configured
- ✅ JWT interceptor for auth
- ✅ Base methods implemented for key endpoints
- ✅ Error handling framework in place

### Example: Adding a New API Call

```dart
// Add to ApiService class
Future<List<Audition>> getAuditions() async {
  try {
    final response = await _dio.get(
      AppConfig.auditionsEndpoint,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data['data'] ?? response.data;
      return data.map((e) => Audition.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to fetch auditions');
    }
  } on DioException catch (e) {
    throw Exception('Network error: ${e.message}');
  }
}
```

## Integration Points by Screen

### 1. Talent Home - Portfolio

**Location**: `lib/screens/talent/talent_portfolio_screen.dart`

**Integration Points**:
```dart
// TODO: Fetch portfolio from API
final portfolioItems = await apiService.getPortfolio(userId);
setState(() {
  _portfolioItems = portfolioItems;
});

// TODO: Upload new portfolio item
final response = await apiService.uploadPortfolioItem(
  title: _titleController.text,
  description: _descriptionController.text,
  file: _selectedFile,
);
```

**Backend Endpoints**:
- `GET /api/v1/portfolio?userId={userId}` - Get portfolio items
- `POST /api/v1/portfolio` - Create portfolio item
- `PUT /api/v1/portfolio/{id}` - Update portfolio item
- `DELETE /api/v1/portfolio/{id}` - Delete portfolio item

### 2. Talent Home - Opportunities

**Location**: `lib/screens/talent/talent_opportunities_screen.dart`

**Integration Points**:
```dart
// TODO: Fetch auditions
final auditions = await apiService.getAuditions();

// TODO: Apply for audition
await apiService.applyForAudition(auditionId);

// TODO: Fetch applications
final applications = await apiService.getApplications();

// TODO: Withdraw application
await apiService.withdrawApplication(applicationId);
```

**Backend Endpoints**:
- `GET /api/v1/auditions` - List all active auditions
- `POST /api/v1/applications` - Apply for audition
- `GET /api/v1/applications` - Get user's applications
- `PUT /api/v1/applications/{id}` - Update application status
- `DELETE /api/v1/applications/{id}` - Withdraw application

### 3. Talent Home - Interviews

**Location**: `lib/screens/talent/talent_interviews_screen.dart`

**Integration Points**:
```dart
// TODO: Fetch interviews by status
final upcomingInterviews = await apiService.getInterviews('SCHEDULED');
final completedInterviews = await apiService.getInterviews('COMPLETED');
final selectedInterviews = await apiService.getInterviews('SELECTED');
```

**Backend Endpoints**:
- `GET /api/v1/interviews?status={status}` - Get interviews by status
- `GET /api/v1/interviews/{id}` - Get interview details
- `PUT /api/v1/interviews/{id}` - Update interview

### 4. Filmmaker Home - Talents

**Location**: `lib/screens/filmmaker/filmmaker_talents_screen.dart`

**Integration Points**:
```dart
// TODO: Fetch talents list
final talents = await apiService.getTalents();

// TODO: Search talents
final searchResults = await apiService.searchTalents(_searchController.text);

// TODO: View talent profile
final talentProfile = await apiService.getTalentProfile(talentId);
```

**Backend Endpoints**:
- `GET /api/v1/talents` - Get all talents
- `GET /api/v1/talents/search?q={query}` - Search talents
- `GET /api/v1/talents/{id}` - Get talent profile

### 5. Filmmaker Home - Opportunities

**Location**: `lib/screens/filmmaker/filmmaker_opportunities_screen.dart`

**Integration Points**:
```dart
// TODO: Fetch filmmaker's auditions
final activeAuditions = await apiService.getFilmmakerAuditions('ACTIVE');
final historyAuditions = await apiService.getFilmmakerAuditions('CLOSED');

// TODO: Create new audition
await apiService.createAudition(
  title: _titleController.text,
  description: _descriptionController.text,
);

// TODO: View applications for audition
final applications = await apiService.getAuditionApplications(auditionId);
```

**Backend Endpoints**:
- `POST /api/v1/auditions` - Create audition
- `GET /api/v1/auditions?filmmakerId={id}&status={status}` - Get filmmaker's auditions
- `GET /api/v1/auditions/{id}/applications` - Get audition applications
- `PUT /api/v1/auditions/{id}` - Update audition
- `DELETE /api/v1/auditions/{id}` - Delete audition

### 6. Filmmaker Home - Interviews

**Location**: `lib/screens/filmmaker/filmmaker_interviews_screen.dart`

**Integration Points**:
```dart
// TODO: Fetch interviews
final scheduledInterviews = await apiService.getInterviewsByStatus('SCHEDULED');
final completedInterviews = await apiService.getInterviewsByStatus('COMPLETED');

// TODO: Schedule interview
await apiService.scheduleInterview(
  applicationId: appId,
  dateTime: _selectedDateTime,
  notes: _notesController.text,
);

// TODO: Update interview result
await apiService.updateInterviewResult(
  interviewId: id,
  status: 'SELECTED', // or 'REJECTED'
);
```

**Backend Endpoints**:
- `POST /api/v1/interviews` - Schedule interview
- `GET /api/v1/interviews?filmmakerId={id}&status={status}` - Get filmmaker's interviews
- `PUT /api/v1/interviews/{id}` - Update interview (add result)
- `GET /api/v1/interviews/{id}/result` - Get interview result

### 7. Admin Dashboard

**Location**: `lib/screens/admin/admin_dashboard_screen.dart`

**Integration Points**:
```dart
// TODO: Fetch pending filmmaker approvals
final pendingFilmmakers = await apiService.getPendingFilmmakers();

// TODO: Approve filmmaker
await apiService.approveFilmmaker(filmmakerId);

// TODO: Reject filmmaker
await apiService.rejectFilmmaker(filmmakerId, rejectionReason);

// TODO: Get activity logs
final activityLogs = await apiService.getActivityLogs(
  limit: 5,
  skip: 0,
);

// TODO: Get server health
final serverHealth = await apiService.getServerHealth();
```

**Backend Endpoints**:
- `GET /api/v1/admin/filmmakers/pending` - Get pending approvals
- `PUT /api/v1/admin/filmmakers/{id}/approve` - Approve filmmaker
- `PUT /api/v1/admin/filmmakers/{id}/reject` - Reject filmmaker
- `GET /api/v1/admin/activity-logs` - Get activity logs
- `GET /api/v1/admin/server-health` - Get server health

## Data Models to Update

### Add to `lib/models/user_models.dart`:

```dart
class Audition {
  final String id;
  final String filmmakerId;
  final String title;
  final String? description;
  final String status; // 'OPEN', 'CLOSED', etc.
  final DateTime createdAt;
  final DateTime updatedAt;
  // ... add more fields as needed
}

class Application {
  final String id;
  final String auditionId;
  final String talentId;
  final String status; // 'APPLIED', 'SHORTLISTED', 'SELECTED', 'REJECTED'
  final DateTime appliedAt;
  final DateTime? updatedAt;
  // ... add more fields as needed
}

class Interview {
  final String id;
  final String applicationId;
  final DateTime scheduledDate;
  final String status; // 'SCHEDULED', 'COMPLETED', 'CANCELLED'
  final String? result; // 'SELECTED' or 'REJECTED'
  // ... add more fields as needed
}

class Notification {
  final String id;
  final String userId;
  final String type;
  final String message;
  final bool isRead;
  final DateTime createdAt;
}
```

## Error Handling Pattern

Use this pattern throughout the app:

```dart
try {
  final data = await apiService.fetchData();
  setState(() {
    _data = data;
    _isLoading = false;
  });
} on SocketException {
  _showError('No internet connection');
} on TimeoutException {
  _showError('Request timeout. Please try again.');
} catch (e) {
  _showError('Error: ${e.toString()}');
}

void _showError(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
```

## Provider Integration Pattern

For state management with providers:

```dart
// In API Service
class DataProvider extends ChangeNotifier {
  List<Item> _items = [];
  bool _isLoading = false;
  String? _error;

  List<Item> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await apiService.getItems();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}

// In UI
class MyScreen extends StatefulWidget {
  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DataProvider>().fetchItems();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const CircularProgressIndicator();
        }
        if (provider.error != null) {
          return Text('Error: ${provider.error}');
        }
        return ListView.builder(
          itemCount: provider.items.length,
          itemBuilder: (context, index) {
            return ListTile(title: Text(provider.items[index].name));
          },
        );
      },
    );
  }
}
```

## Testing API Integration

### Using Postman

1. Import `Backend/postman/Film_Auditioning_System.postman_collection.json`
2. Set environment variables (base_url, tokens)
3. Test endpoints before integrating into Flutter

### In Flutter

```bash
# Run with verbose logging
flutter run -v

# Check network requests (use Dio logging)
```

## Checklist for Complete Integration

- [ ] Add all API methods to `ApiService`
- [ ] Create data models for all response types
- [ ] Create providers for data management (if needed)
- [ ] Wire API calls to all screens
- [ ] Add error handling and user feedback
- [ ] Test with Postman first
- [ ] Test on actual device/emulator
- [ ] Handle edge cases (network errors, timeouts)
- [ ] Add loading indicators
- [ ] Test with real backend data

## Security Considerations

- ✅ Token stored in secure storage
- ✅ JWT passed in Authorization header
- ✅ Use HTTPS in production
- ✅ Validate all API responses
- ✅ Clear sensitive data on logout
- TODO: Add certificate pinning (if needed)

## Performance Tips

- Use pagination for large lists
- Cache responses locally when appropriate
- Implement lazy loading for images
- Cancel requests when screen is disposed
- Use FutureBuilder for async operations

---

**Next Steps**: Start with authentication, then implement data fetching screens one by one.
