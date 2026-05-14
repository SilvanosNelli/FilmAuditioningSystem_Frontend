import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';
import '../config/app_config.dart';
import '../models/user_models.dart';

class ApiService {
  late Dio _dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  ApiService() {
    _initializeDio();
  }

  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: AppConfig.requestTimeout,
        receiveTimeout: AppConfig.requestTimeout,
        contentType: Headers.jsonContentType,
        validateStatus: (status) => status! < 500,
      ),
    );

    // Add interceptor for authorization
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.read(
            key: AppConfig.tokenStorageKey,
          );
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );

    // Add detailed logging in debug mode to help with debugging network requests
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
          error: true,
          logPrint: (obj) {
            // Print with a consistent prefix to make logs easy to find
            // and include timestamp.
            final ts = DateTime.now().toIso8601String();
            // ignore: avoid_print
            print('[API][$ts] $obj');
          },
        ),
      );
    }
  }

  // Authentication endpoints
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await _dio.post(
        AppConfig.authLoginEndpoint,
        data: LoginRequest(email: email, password: password).toJson(),
      );

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        await _saveToken(authResponse.token);
        return authResponse;
      } else if (response.statusCode == 401 ||
          response.statusCode == 403 ||
          response.statusCode == 404) {
        final message = response.data['message'] ?? 'Login failed';
        throw Exception(message);
      } else {
        final message = response.data['message'] ?? 'Login failed';
        throw Exception(message);
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Connection timed out. Please check your internet connection.',
        );
      } else if (e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Server took too long to respond. Please try again.');
      } else if (e.type == DioExceptionType.unknown) {
        throw Exception(
          'Network error. Please check your internet connection.',
        );
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<AuthResponse> registerTalent(RegisterTalentRequest request) async {
    try {
      final response = await _dio.post(
        AppConfig.authRegisterEndpoint,
        data: request.toJson(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        await _saveToken(authResponse.token);
        return authResponse;
      } else {
        _throwRegistrationException(response.data, 'Registration failed');
      }
    } on DioException catch (e) {
      // Friendly message for connectivity issues
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.unknown) {
        throw Exception('Unable to reach the server. Please check your internet connection or try again later.');
      }

      throw Exception(_extractDioMessage(e, 'Network error during registration'));
    }
  }

  Future<AuthResponse> registerFilmmaker(
    RegisterFilmmakerRequest request,
  ) async {
    try {
      final response = await _dio.post(
        AppConfig.authRegisterEndpoint,
        data: request.toJson(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        await _saveToken(authResponse.token);
        return authResponse;
      } else {
        _throwRegistrationException(response.data, 'Registration failed');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.unknown) {
        throw Exception('Unable to reach the server. Please check your internet connection or try again later.');
      }

      throw Exception(_extractDioMessage(e, 'Network error during registration'));
    }
  }

  Future<UploadedMediaResult> uploadMediaAttachment(XFile file, {bool isRegistration = false}) async {
    try {
      final multipartFile = await _buildMultipartFile(file);
      final formData = FormData.fromMap({'file': multipartFile});

      final endpoint = isRegistration 
        ? '/media/upload-registration'
        : AppConfig.mediaUploadEndpoint;

        // Debug logging
        print('[uploadMediaAttachment] isRegistration: $isRegistration');
        print('[uploadMediaAttachment] endpoint: $endpoint');
        print('[uploadMediaAttachment] full URL: ${AppConfig.baseUrl}$endpoint');
        print('[uploadMediaAttachment] file: ${file.name}');

      final response = await _dio.post(
        endpoint,
        data: formData,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        return UploadedMediaResult.fromJson(data);
      }

      throw Exception(
        _extractApiMessage(response.data, 'Failed to upload media'),
      );
    } on DioException catch (e) {
      throw Exception(
        _extractDioMessage(e, 'Network error while uploading media'),
      );
    }
  }

  Future<int> createVerificationDocument(
    String documentLink, {
    bool isRegistration = false,
  }) async {
    try {
      final endpoint = isRegistration
          ? AppConfig.verificationDocumentsRegistrationEndpoint
          : AppConfig.verificationDocumentsEndpoint;
      
        // Debug logging
        print('[createVerificationDocument] isRegistration: $isRegistration');
        print('[createVerificationDocument] endpoint: $endpoint');
        print('[createVerificationDocument] full URL: ${AppConfig.baseUrl}$endpoint');
        print('[createVerificationDocument] documentLink: $documentLink');

      final response = await _dio.post(
        endpoint,
        data: {'documentLink': documentLink},
      );

      if (response.statusCode == 201) {
        final data = response.data['data'] as Map<String, dynamic>;
        final verificationId =
            data['verificationId'] ?? data['verification_id'];
        if (verificationId is int) {
          return verificationId;
        }
        if (verificationId is num) {
          return verificationId.toInt();
        }
        throw Exception('Invalid verification response');
      }

      // Extract actual error message from backend response
      final errorMessage = response.data is Map<String, dynamic>
          ? (response.data['message'] ?? 'Failed to create verification document')
          : 'Failed to create verification document (${response.statusCode})';
      throw Exception(errorMessage);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(
        message ?? 'Network error while creating verification document',
      );
    }
  }

  Future<void> updateFilmmakerProfile(Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(
        AppConfig.filmmakersProfilesEndpoint,
        data: data,
      );

      if (response.statusCode == 200) {
        return;
      }

      _throwRegistrationException(
        response.data,
        'Failed to update filmmaker profile',
      );
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(
        message ?? 'Network error while updating filmmaker profile',
      );
    }
  }

  Future<User> createAdminUser(RegisterAdminRequest request) async {
    try {
      final response = await _dio.post(
        AppConfig.authRegisterEndpoint,
        data: request.toJson(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        return authResponse.user;
      }

      _throwRegistrationException(response.data, 'Failed to create admin user');
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while creating admin user');
    }
  }

  Never _throwRegistrationException(dynamic payload, String fallbackMessage) {
    if (payload is Map<String, dynamic>) {
      final message = payload['message']?.toString() ?? fallbackMessage;
      final data = payload['data'];
      final fieldErrors = <String, String>{};

      if (data is Map<String, dynamic>) {
        final errors = data['errors'];
        if (errors is List) {
          for (final error in errors) {
            if (error is Map<String, dynamic>) {
              final field = error['field']?.toString();
              final errorMessage = error['message']?.toString();
              if (field != null && errorMessage != null) {
                fieldErrors[field] = errorMessage;
              }
            }
          }
        }
      }

      throw ValidationException(message, fieldErrors);
    }

    throw ValidationException(fallbackMessage);
  }

  // User endpoints
  Future<User> getUserProfile() async {
    try {
      final response = await _dio.get(AppConfig.userProfileEndpoint);

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        return User.fromJson(data['user'] as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch profile');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(
        AppConfig.userProfileEndpoint,
        data: data,
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update profile');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Talent endpoints
  Future<TalentProfile> getTalentProfile() async {
    try {
      final response = await _dio.get(AppConfig.talentProfileMeEndpoint);

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        return TalentProfile.fromJson(data['profile'] as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch talent profile');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<void> updateTalentProfile(Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(
        AppConfig.talentProfilesEndpoint,
        data: data,
      );

      if (response.statusCode == 200) {
        return;
      }

      throw Exception('Failed to update talent profile');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<List<TalentProfile>> getTalents({String? search}) async {
    try {
      final response = await _dio.get(
        AppConfig.talentProfilesEndpoint,
        queryParameters: {
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );

      if (response.statusCode == 200) {
        final payload = response.data['data'];
        final profilesRaw = payload is Map<String, dynamic>
            ? payload['profiles']
            : payload;

        if (profilesRaw is! List) {
          throw Exception('Invalid talent profiles response');
        }

        return profilesRaw
            .whereType<Map<String, dynamic>>()
            .map(TalentProfile.fromJson)
            .toList();
      } else {
        throw Exception('Failed to fetch talents');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<TalentProfile> getTalentProfileById(int profileId) async {
    try {
      final response = await _dio.get(
        '${AppConfig.talentProfilesEndpoint}/$profileId',
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        return TalentProfile.fromJson(data['profile'] as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch talent profile');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Portfolio endpoints
  Future<List<PortfolioItem>> getOwnPortfolio() async {
    try {
      final response = await _dio.get(AppConfig.portfolioMeEndpoint);

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final List<dynamic> items = data['items'] as List<dynamic>;
        return items
            .map((e) => PortfolioItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch portfolio');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<List<PortfolioItem>> getPortfolioByUserId(int userId) async {
    try {
      final response = await _dio.get(
        '${AppConfig.portfolioByUserEndpoint}/$userId',
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final List<dynamic> items = data['items'] as List<dynamic>;
        return items
            .map((e) => PortfolioItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch portfolio');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<PortfolioItem> createPortfolioItem({
    required String title,
    String? description,
    String? role,
    bool? countAsExperience,
    int? mediaId,
  }) async {
    try {
      final response = await _dio.post(
        AppConfig.portfolioEndpoint,
        data: {
          'title': title,
          if (description != null) 'description': description,
          if (role != null) 'role': role,
          if (countAsExperience != null) 'countAsExperience': countAsExperience,
          if (mediaId != null) 'mediaId': mediaId,
        },
      );

      if (response.statusCode == 201) {
        final data = response.data['data'] as Map<String, dynamic>;
        return PortfolioItem.fromJson(data['item'] as Map<String, dynamic>);
      } else {
        throw Exception('Failed to create portfolio item');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<PortfolioItem> updatePortfolioItem({
    required int id,
    String? title,
    String? description,
    String? role,
    bool? countAsExperience,
    int? mediaId,
  }) async {
    try {
      final response = await _dio.put(
        '${AppConfig.portfolioEndpoint}/$id',
        data: {
          if (title != null) 'title': title,
          if (description != null) 'description': description,
          if (role != null) 'role': role,
          if (countAsExperience != null) 'countAsExperience': countAsExperience,
          if (mediaId != null) 'mediaId': mediaId,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        return PortfolioItem.fromJson(data['item'] as Map<String, dynamic>);
      } else {
        throw Exception('Failed to update portfolio item');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<void> deletePortfolioItem(int id) async {
    try {
      final response = await _dio.delete('${AppConfig.portfolioEndpoint}/$id');

      if (response.statusCode != 200) {
        throw Exception('Failed to delete portfolio item');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> getMediaById(int id) async {
    try {
      final response = await _dio.get('${AppConfig.mediaEndpoint}/$id');

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        String url = data['url'] as String? ?? '';
        
        // Convert relative URLs to full URLs
        if (url.isNotEmpty && !url.startsWith('http')) {
          url = '${AppConfig.baseUrl}$url';
        }
        
        return {
          'mediaId': data['mediaId'],
          'url': url,
          'type': data['type'],
        };
      } else {
        throw Exception('Failed to fetch media');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Auditions & applications endpoints
  Future<List<Audition>> getActiveAuditions() async {
    try {
      final response = await _dio.get(AppConfig.auditionsActiveEndpoint);

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final List<dynamic> auditions = data['auditions'] as List<dynamic>;
        return auditions
            .map((e) => Audition.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch auditions');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<List<Audition>> getMyAuditions() async {
    try {
      final response = await _dio.get(AppConfig.auditionsMineEndpoint);

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final List<dynamic> auditions = data['auditions'] as List<dynamic>;
        return auditions
            .map((e) => Audition.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to fetch your auditions')
            : 'Failed to fetch your auditions';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while loading your auditions');
    }
  }

  Future<Audition> getAuditionById(int auditionId) async {
    try {
      final response = await _dio.get('${AppConfig.auditionsEndpoint}/$auditionId');

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        return Audition.fromJson(data['audition'] as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch audition');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<Map<String, int>> getFilmmakerDashboardStats() async {
    try {
      final response = await _dio.get(AppConfig.filmmakerDashboardStatsEndpoint);

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final stats = data['stats'] as Map<String, dynamic>;
        return {
          'activeAuditions': (stats['activeAuditions'] as num?)?.toInt() ?? 0,
          'applications': (stats['applications'] as num?)?.toInt() ?? 0,
          'interviews': (stats['interviews'] as num?)?.toInt() ?? 0,
          'shortlisted': (stats['shortlisted'] as num?)?.toInt() ?? 0,
        };
      }

      final message = response.data is Map<String, dynamic>
          ? (response.data['message'] ?? 'Failed to fetch dashboard stats')
          : 'Failed to fetch dashboard stats';
      throw Exception(message);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while loading dashboard stats');
    }
  }

  Future<List<ApplicationItem>> getAuditionApplications(int auditionId) async {
    try {
      final response = await _dio.get('/auditions/$auditionId/applications');

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final List<dynamic> applications = data['applications'] as List<dynamic>;
        return applications
            .map((e) => ApplicationItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to fetch applications')
            : 'Failed to fetch applications';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while loading applications');
    }
  }

  Future<void> shortlistApplication(int applicationId) async {
    try {
      final response = await _dio.put('/applications/$applicationId/shortlist');
      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to shortlist application')
            : 'Failed to shortlist application';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while shortlisting application');
    }
  }

  Future<void> rejectApplication(int applicationId) async {
    try {
      final response = await _dio.put('/applications/$applicationId/reject');
      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to reject application')
            : 'Failed to reject application';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while rejecting application');
    }
  }

  Future<void> scheduleInterview(int applicationId, String interviewDate, {String? interviewLink}) async {
    try {
      final response = await _dio.post('/applications/$applicationId/interview', data: {
        'interviewDate': interviewDate,
        if (interviewLink != null) 'interviewLink': interviewLink,
      });
      if (response.statusCode != 201 && response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to schedule interview')
            : 'Failed to schedule interview';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while scheduling interview');
    }
  }

  Future<Audition> createAudition({
    required String title,
    required String startDate,
    required String endDate,
    String? description,
    String? role,
    String? requirements,
    bool? applicationsClosed,
  }) async {
    try {
      final response = await _dio.post(
        AppConfig.auditionsEndpoint,
        data: {
          'title': title,
          'startDate': startDate,
          'endDate': endDate,
          if (description != null && description.isNotEmpty)
            'description': description,
          if (role != null && role.isNotEmpty) 'role': role,
          if (requirements != null && requirements.isNotEmpty)
            'requirements': requirements,
          if (applicationsClosed != null) 'applicationsClosed': applicationsClosed,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        return Audition.fromJson(data['audition'] as Map<String, dynamic>);
      }

      final message = response.data is Map<String, dynamic>
          ? (response.data['message'] ?? 'Failed to create audition')
          : 'Failed to create audition';
      throw Exception(message);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while creating audition');
    }
  }

  Future<Audition> updateAudition({
    required int id,
    String? title,
    String? startDate,
    String? endDate,
    String? description,
    String? role,
    String? requirements,
    bool? applicationsClosed,
  }) async {
    try {
      final response = await _dio.put(
        '${AppConfig.auditionsEndpoint}/$id',
        data: {
          if (title != null && title.isNotEmpty) 'title': title,
          if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
          if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
          if (description != null && description.isNotEmpty) 'description': description,
          if (role != null && role.isNotEmpty) 'role': role,
          if (requirements != null && requirements.isNotEmpty) 'requirements': requirements,
          if (applicationsClosed != null) 'applicationsClosed': applicationsClosed,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        return Audition.fromJson(data['audition'] as Map<String, dynamic>);
      }

      final message = response.data is Map<String, dynamic>
          ? (response.data['message'] ?? 'Failed to update audition')
          : 'Failed to update audition';
      throw Exception(message);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while updating audition');
    }
  }

  Future<void> deleteAudition(int id) async {
    try {
      final response = await _dio.delete('${AppConfig.auditionsEndpoint}/$id');
      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to delete audition')
            : 'Failed to delete audition';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while deleting audition');
    }
  }

  Future<List<ApplicationItem>> getOwnApplications() async {
    try {
      final response = await _dio.get(AppConfig.applicationsEndpoint);

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final List<dynamic> applications =
            data['applications'] as List<dynamic>;
        return applications
            .map((e) => ApplicationItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch applications');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<void> applyToAudition(int auditionId) async {
    try {
      final response = await _dio.post('/auditions/$auditionId/apply');

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Failed to apply');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<void> withdrawApplication(int applicationId) async {
    try {
      final response = await _dio.put(
        '${AppConfig.applicationsEndpoint}/$applicationId/withdraw',
      );

      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to withdraw application')
            : 'Failed to withdraw application';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error: ${e.message}');
    }
  }

  Future<List<InterviewItem>> getOwnInterviews() async {
    try {
      final response = await _dio.get(AppConfig.interviewsEndpoint);

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final List<dynamic> interviews = data['interviews'] as List<dynamic>;
        return interviews
            .map((e) => InterviewItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to fetch interviews')
            : 'Failed to fetch interviews';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while loading interviews');
    }
  }

  Future<InterviewItem> getInterviewById(int interviewId) async {
    try {
      final response = await _dio.get('${AppConfig.interviewsEndpoint}/$interviewId');

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        return InterviewItem.fromJson(data['interview'] as Map<String, dynamic>);
      } else {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to fetch interview')
            : 'Failed to fetch interview';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while loading interview');
    }
  }

  Future<void> acceptInterview(int interviewId) async {
    try {
      final response = await _dio.put(
        '${AppConfig.interviewsEndpoint}/$interviewId/accept',
      );

      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to accept interview')
            : 'Failed to accept interview';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while accepting interview');
    }
  }

  Future<void> completeInterview(int interviewId, String outcome) async {
    try {
      final response = await _dio.put(
        '${AppConfig.interviewsEndpoint}/$interviewId/complete',
        data: {'outcome': outcome},
      );

      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to complete interview')
            : 'Failed to complete interview';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while completing interview');
    }
  }

  // Skills endpoints
  Future<List<Map<String, dynamic>>> getAllSkills() async {
    try {
      final response = await _dio.get('/skills');

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final List<dynamic> skillsList = data['skills'] as List<dynamic>;
        return skillsList.whereType<Map<String, dynamic>>().toList();
      } else {
        throw Exception('Failed to fetch skills');
      }
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Network error while loading skills');
    }
  }

  Future<List<Map<String, dynamic>>> getTalentSkills() async {
    try {
      final response = await _dio.get('/skills/my-skills');

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final List<dynamic> skillsList = data['skills'] as List<dynamic>;
        return skillsList.whereType<Map<String, dynamic>>().toList();
      } else {
        throw Exception('Failed to fetch talent skills');
      }
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Network error while loading talent skills');
    }
  }

  Future<void> addSkillToTalent(int skillId) async {
    try {
      final response = await _dio.post(
        '/skills/my-skills',
        data: {'skillId': skillId},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to add skill')
            : 'Failed to add skill';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while adding skill');
    }
  }

  Future<void> removeSkillFromTalent(int skillId) async {
    try {
      final response = await _dio.delete('/skills/my-skills/$skillId');

      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to remove skill')
            : 'Failed to remove skill';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while removing skill');
    }
  }

  Future<List<Map<String, dynamic>>> searchSkills(String query) async {
    try {
      final response = await _dio.get('/skills/search', queryParameters: {'q': query});

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final List<dynamic> skillsList = data['skills'] as List<dynamic>;
        return skillsList.whereType<Map<String, dynamic>>().toList();
      } else {
        throw Exception('Failed to search skills');
      }
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Network error while searching skills');
    }
  }

  Future<void> addSkillToTalentByName(String skillName) async {
    try {
      final response = await _dio.post(
        '/skills/my-skills/add-by-name',
        data: {'skillName': skillName},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to add skill')
            : 'Failed to add skill';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while adding skill');
    }
  }

  // Admin endpoints
  Future<Map<String, dynamic>> getServerHealth() async {
    try {
      final response = await _dio.get(AppConfig.healthEndpoint);
      if (response.statusCode == 200) {
        return (response.data['data'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
      }
      throw Exception('Failed to fetch server health');
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Network error while loading server health');
    }
  }

  Future<List<Map<String, dynamic>>> getPendingFilmmakers() async {
    try {
      final response = await _dio.get(AppConfig.pendingFilmmakersEndpoint);
      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final filmmakers = data['filmmakers'] as List<dynamic>;
        return filmmakers.whereType<Map<String, dynamic>>().toList();
      }
      final message = response.data is Map<String, dynamic>
          ? (response.data['message'] ?? 'Failed to load pending filmmakers')
          : 'Failed to load pending filmmakers';
      throw Exception(message);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(
        message ?? 'Network error while loading pending filmmakers',
      );
    }
  }

  Future<Map<String, dynamic>> getPendingFilmmakerDetails(int userId) async {
    try {
      final response = await _dio.get(
        '${AppConfig.pendingFilmmakerDetailsPath}/$userId/details',
      );
      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        return (data['details'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
      }
      final message = response.data is Map<String, dynamic>
          ? (response.data['message'] ?? 'Failed to load filmmaker details')
          : 'Failed to load filmmaker details';
      throw Exception(message);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(
        message ?? 'Network error while loading filmmaker details',
      );
    }
  }

  Future<void> approveFilmmaker(int userId) async {
    try {
      final response = await _dio.put('/admin/filmmakers/$userId/approve');
      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to approve filmmaker')
            : 'Failed to approve filmmaker';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while approving filmmaker');
    }
  }

  Future<void> rejectFilmmaker(int userId, {String? reason}) async {
    try {
      final response = await _dio.put(
        '/admin/filmmakers/$userId/reject',
        data: {
          if (reason != null && reason.trim().isNotEmpty) 'reason': reason,
        },
      );
      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to reject filmmaker')
            : 'Failed to reject filmmaker';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while rejecting filmmaker');
    }
  }

  Future<List<Map<String, dynamic>>> getAdminUsers({
    String? role,
    String? status,
    String? search,
    bool includeDeleted = false,
  }) async {
    try {
      final response = await _dio.get(
        AppConfig.adminUsersEndpoint,
        queryParameters: {
          if (role != null && role.isNotEmpty) 'role': role,
          if (status != null && status.isNotEmpty) 'status': status,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          if (includeDeleted) 'includeDeleted': 'true',
        },
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final users = data['users'] as List<dynamic>;
        return users.whereType<Map<String, dynamic>>().toList();
      }

      final message = response.data is Map<String, dynamic>
          ? (response.data['message'] ?? 'Failed to fetch users')
          : 'Failed to fetch users';
      throw Exception(message);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while loading users');
    }
  }

  Future<List<Map<String, dynamic>>> getAdminActivityLogs({
    int limit = 50,
  }) async {
    try {
      final response = await _dio.get(
        AppConfig.adminLogsEndpoint,
        queryParameters: {'limit': limit},
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final logs = data['logs'] as List<dynamic>;
        return logs.whereType<Map<String, dynamic>>().toList();
      }

      final message = response.data is Map<String, dynamic>
          ? (response.data['message'] ?? 'Failed to fetch admin logs')
          : 'Failed to fetch admin logs';
      throw Exception(message);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while loading admin logs');
    }
  }

  Future<void> suspendUser(int userId, {String? reason}) async {
    try {
      final response = await _dio.put(
        '/admin/users/$userId/suspend',
        data: {
          if (reason != null && reason.trim().isNotEmpty) 'reason': reason,
        },
      );
      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to suspend user')
            : 'Failed to suspend user';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while suspending user');
    }
  }

  Future<void> activateUser(int userId) async {
    try {
      final response = await _dio.put('/admin/users/$userId/activate');
      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to activate user')
            : 'Failed to activate user';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while activating user');
    }
  }

  Future<void> deleteUser(int userId, {String? reason}) async {
    try {
      final response = await _dio.delete(
        '/admin/users/$userId',
        data: {
          if (reason != null && reason.trim().isNotEmpty) 'reason': reason,
        },
      );
      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to delete user')
            : 'Failed to delete user';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while deleting user');
    }
  }

  Future<List<Map<String, dynamic>>> getAdminNotifications({
    bool includeDeleted = false,
  }) async {
    try {
      final response = await _dio.get(
        AppConfig.adminNotificationsEndpoint,
        queryParameters: {if (includeDeleted) 'includeDeleted': 'true'},
      );
      if (response.statusCode == 200) {
        final rows = response.data['data'] as List<dynamic>;
        return rows.whereType<Map<String, dynamic>>().toList();
      }
      final message = response.data is Map<String, dynamic>
          ? (response.data['message'] ?? 'Failed to fetch notifications')
          : 'Failed to fetch notifications';
      throw Exception(message);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while loading notifications');
    }
  }

  Future<List<Map<String, dynamic>>> getPendingVerificationDocuments() async {
    try {
      final response = await _dio.get(AppConfig.verificationPendingEndpoint);
      if (response.statusCode == 200) {
        final rows = response.data['data'] as List<dynamic>;
        return rows.whereType<Map<String, dynamic>>().toList();
      }
      final message = response.data is Map<String, dynamic>
          ? (response.data['message'] ??
                'Failed to fetch pending verification documents')
          : 'Failed to fetch pending verification documents';
      throw Exception(message);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(
        message ?? 'Network error while loading verification documents',
      );
    }
  }

  Future<void> verifyDocument(int verificationId) async {
    try {
      final response = await _dio.put(
        '${AppConfig.verificationApprovePath}/$verificationId/verify',
      );
      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to verify document')
            : 'Failed to verify document';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while verifying document');
    }
  }

  Future<void> rejectDocument(int verificationId) async {
    try {
      final response = await _dio.put(
        '${AppConfig.verificationApprovePath}/$verificationId/reject',
      );
      if (response.statusCode != 200) {
        final message = response.data is Map<String, dynamic>
            ? (response.data['message'] ?? 'Failed to reject document')
            : 'Failed to reject document';
        throw Exception(message);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? (e.response?.data['message'] ?? e.message)
          : e.message;
      throw Exception(message ?? 'Network error while rejecting document');
    }
  }

  Future<int> uploadMediaFile(XFile file) async {
    try {
      final multipartFile = await _buildMultipartFile(file);
      final formData = FormData.fromMap({'file': multipartFile});

      final response = await _dio.post(
        AppConfig.mediaUploadEndpoint,
        data: formData,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final mediaId = data['mediaId'] ?? data['media_id'];
        if (mediaId is int) return mediaId;
        if (mediaId is num) return mediaId.toInt();
        throw Exception('Invalid media upload response');
      } else {
        throw Exception(
          _extractApiMessage(response.data, 'Failed to upload media'),
        );
      }
    } on DioException catch (e) {
      throw Exception(
        _extractDioMessage(e, 'Network error while uploading media'),
      );
    }
  }

  Future<MultipartFile> _buildMultipartFile(XFile file) async {
    final contentType = _contentTypeForFileName(file.name);

    if (kIsWeb) {
      final bytes = await file.readAsBytes();
      return MultipartFile.fromBytes(
        bytes,
        filename: file.name,
        contentType: contentType,
      );
    }

    return MultipartFile.fromFile(
      file.path,
      filename: file.name,
      contentType: contentType,
    );
  }

  MediaType? _contentTypeForFileName(String fileName) {
    final lower = fileName.toLowerCase();

    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
      return MediaType('image', 'jpeg');
    }
    if (lower.endsWith('.png')) {
      return MediaType('image', 'png');
    }
    if (lower.endsWith('.gif')) {
      return MediaType('image', 'gif');
    }
    if (lower.endsWith('.webp')) {
      return MediaType('image', 'webp');
    }
    if (lower.endsWith('.pdf')) {
      return MediaType('application', 'pdf');
    }
    if (lower.endsWith('.docx')) {
      return MediaType(
        'application',
        'vnd.openxmlformats-officedocument.wordprocessingml.document',
      );
    }
    if (lower.endsWith('.mp4')) {
      return MediaType('video', 'mp4');
    }
    if (lower.endsWith('.mov')) {
      return MediaType('video', 'quicktime');
    }
    if (lower.endsWith('.avi')) {
      return MediaType('video', 'x-msvideo');
    }
    if (lower.endsWith('.mkv')) {
      return MediaType('video', 'x-matroska');
    }
    if (lower.endsWith('.webm')) {
      return MediaType('video', 'webm');
    }

    return MediaType('application', 'octet-stream');
  }

  String _extractApiMessage(dynamic payload, String fallbackMessage) {
    if (payload is Map<String, dynamic>) {
      final message = payload['message'];
      if (message != null) return message.toString();

      final error = payload['error'];
      if (error != null) return error.toString();
    }

    return fallbackMessage;
  }

  String _extractDioMessage(DioException e, String fallbackMessage) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message != null) return message.toString();

      final error = data['error'];
      if (error != null) return error.toString();
    }

    if (e.message != null && e.message!.trim().isNotEmpty) {
      return e.message!;
    }

    return fallbackMessage;
  }

  // Storage methods
  Future<void> _saveToken(String token) async {
    await _secureStorage.write(key: AppConfig.tokenStorageKey, value: token);
  }

  Future<String?> getToken() async {
    return await _secureStorage.read(key: AppConfig.tokenStorageKey);
  }

  Future<void> logout() async {
    await _secureStorage.delete(key: AppConfig.tokenStorageKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
