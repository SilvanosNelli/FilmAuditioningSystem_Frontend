import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/user_models.dart';
import 'api_service.dart';

class AuthProvider extends ChangeNotifier {
  late ApiService _apiService;
  late SharedPreferences _prefs;

  User? _user;
  String? _token;
  String? _userRole;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;
  Map<String, String> _fieldErrors = {};
  late final Future<void> _initializationFuture;

  // Getters
  User? get user => _user;
  String? get token => _token;
  String? get userRole => _userRole;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;
  Map<String, String> get fieldErrors => _fieldErrors;
  Future<void> get initialization => _initializationFuture;

  AuthProvider() {
    _apiService = ApiService();
    _initializationFuture = _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    _prefs = await SharedPreferences.getInstance();

    final savedToken = await _apiService.getToken();
    final savedRole = _prefs.getString(AppConfig.userRoleStorageKey);
    final savedUserData = _prefs.getString(AppConfig.userDataStorageKey);

    if (savedToken != null && savedToken.isNotEmpty) {
      final tokenIsUsable = _isJwtUsable(savedToken);
      if (!tokenIsUsable) {
        await _clearSession();
        _isInitialized = true;
        notifyListeners();
        return;
      }

      _token = savedToken;
      _userRole = savedRole;

      if (savedUserData != null && savedUserData.isNotEmpty) {
        try {
          final parsedUser = jsonDecode(savedUserData) as Map<String, dynamic>;
          _user = User.fromJson(parsedUser);
          _userRole ??= _user?.role;
        } catch (_) {
          // Ignore stale cached user data and continue with a live profile fetch.
        }
      }

      try {
        final freshUser = await _apiService.getUserProfile();
        _user = freshUser;
        _userRole = freshUser.role;
        await _prefs.setString(AppConfig.userRoleStorageKey, freshUser.role);
        await _prefs.setString(
          AppConfig.userDataStorageKey,
          jsonEncode(freshUser.toJson()),
        );
        _isLoggedIn = true;
      } catch (_) {
        await _clearSession();
        _isInitialized = true;
        notifyListeners();
        return;
      }
    }

    _isInitialized = true;
    notifyListeners();
  }

  bool _isJwtUsable(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return false;

    try {
      final payload = jsonDecode(
        utf8.decode(base64Url.normalize(parts[1]).codeUnits),
      ) as Map<String, dynamic>;
      final exp = payload['exp'];
      if (exp is! num) return true;
      final expiry = DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000);
      return expiry.isAfter(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    await initialization;
    _isLoading = true;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();

    try {
      final authResponse = await _apiService.login(email, password);

      _user = authResponse.user;
      _token = authResponse.token;
      _userRole = authResponse.user.role;
      _isLoggedIn = true;

      await _saveSession(authResponse);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _fieldErrors = _extractFieldErrors(e);
      _errorMessage = _parseErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  String _parseErrorMessage(Object error) {
    final errorString = error.toString();

    // Extract message from Exception wrapper
    if (errorString.startsWith('Exception: ')) {
      final message = errorString.substring('Exception: '.length);
      if (message ==
          'Account is pending approval. Please wait for administrator verification.') {
        return 'Your filmmaker account is pending admin approval. You will be able to sign in once it is approved.';
      }
      if (message == 'Account is suspended. Please contact support.') {
        return 'Your account is suspended. Please contact support for help.';
      }
      return message;
    }

    // Handle network errors
    if (errorString.contains('Connection refused')) {
      return 'Unable to connect to server. Please check your internet connection.';
    }
    if (errorString.contains('Connection timeout')) {
      return 'Connection timed out. Please check your internet connection.';
    }
    if (errorString.contains('Network error')) {
      return 'Network error occurred. Please try again.';
    }

    return errorString.isEmpty ? 'An unexpected error occurred' : errorString;
  }

  Future<bool> registerTalent({
    required String name,
    required int age,
    required String gender,
    required String bio,
    required String username,
    required String email,
    required String password,
    String? phone,
    String? experiences,
    Map<String, dynamic>? socials,
    XFile? profilePicture,
  }) async {
    await initialization;
    _isLoading = true;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();

    try {
      final request = RegisterTalentRequest(
        name: name,
        age: age,
        gender: gender,
        bio: bio,
        experiences: experiences,
        username: username,
        email: email,
        password: password,
        phone: phone,
        socials: socials,
        // profilePictureUrl will be uploaded after registration (if provided)
      );

      final authResponse = await _apiService.registerTalent(request);

      _user = authResponse.user;
      _token = authResponse.token;
      _userRole = authResponse.user.role;
      _isLoggedIn = true;

      await _saveSession(authResponse);

      // If profile picture provided, upload it while the temporary session exists
      if (profilePicture != null) {
        try {
          final uploadResult = await _apiService.uploadMediaAttachment(profilePicture, isRegistration: true);
          await _apiService.updateTalentProfile({'profilePictureUrl': uploadResult.url});
        } catch (e) {
          // ignore non-fatal upload errors
        }
      }

      await _clearSession();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _fieldErrors = _extractFieldErrors(e);
      _errorMessage = _parseErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerFilmmaker({
    required String username,
    required String email,
    required String password,
    String? phone,
    String? name,
    int? age,
    String? bio,
    String? experiences,
    required String governmentIdText,
    required String faIdText,
    required XFile governmentDocument,
    required XFile faDocument,
    Map<String, dynamic>? socials,
    XFile? profilePicture,
  }) async {
    await initialization;
    _isLoading = true;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();

    try {
      final request = RegisterFilmmakerRequest(
        username: username,
        email: email,
        password: password,
        phone: phone,
        name: name,
        age: age,
        bio: bio,
        experiences: experiences,
        socials: socials,
        // profilePictureUrl to be uploaded after registration
      );

      final authResponse = await _apiService.registerFilmmaker(request);

      _user = authResponse.user;
      _token = authResponse.token;
      _userRole = authResponse.user.role;
      _isLoggedIn = true;

      await _saveSession(authResponse);

      // Upload both documents first so one failing verification doesn't abort the other
      final governmentUpload = await _apiService.uploadMediaAttachment(
        governmentDocument,
        isRegistration: true,
      );
      print('[registerFilmmaker] Government upload completed: ${governmentUpload.url}');

      final faUpload = await _apiService.uploadMediaAttachment(
        faDocument,
        isRegistration: true,
      );
      print('[registerFilmmaker] FA upload completed: ${faUpload.url}');

      int? governmentVerificationId;
      int? faVerificationId;

      try {
        governmentVerificationId = await _apiService.createVerificationDocument(
          governmentUpload.url,
          isRegistration: true,
        );
        print('[registerFilmmaker] Government verification ID: $governmentVerificationId');
      } catch (e) {
        print('[registerFilmmaker] Government verification creation failed: $e');
      }

      try {
        faVerificationId = await _apiService.createVerificationDocument(
          faUpload.url,
          isRegistration: true,
        );
        print('[registerFilmmaker] FA verification ID: $faVerificationId');
      } catch (e) {
        print('[registerFilmmaker] FA verification creation failed: $e');
      }

      await _apiService.updateFilmmakerProfile({
        'name': (name != null && name.trim().isNotEmpty)
            ? name.trim()
            : username,
        if (age != null) 'age': age,
        if (bio != null && bio.trim().isNotEmpty) 'bio': bio.trim(),
        if (experiences != null && experiences.trim().isNotEmpty)
          'works': experiences.trim(),
        'governmentIdText': governmentIdText.trim(),
        'faIdText': faIdText.trim(),
        if (governmentVerificationId != null)
          'governmentVerificationId': governmentVerificationId,
        if (faVerificationId != null) 'faVerificationId': faVerificationId,
      });

      // Upload profile picture if provided
      if (profilePicture != null) {
        try {
          final uploadResult = await _apiService.uploadMediaAttachment(profilePicture, isRegistration: true);
          await _apiService.updateFilmmakerProfile({'profilePictureUrl': uploadResult.url});
        } catch (e) {
          // ignore
        }
      }

      await _clearSession();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _fieldErrors = _extractFieldErrors(e);
      _errorMessage = _parseErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Map<String, String> _extractFieldErrors(Object error) {
    if (error is ValidationException) {
      return error.fieldErrors;
    }

    final errorString = error.toString();
    if (errorString.startsWith('Exception: Validation failed')) {
      return const {};
    }

    return const {};
  }

  Future<void> logout() async {
    await initialization;
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.logout();
      await _clearSession();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _saveSession(AuthResponse authResponse) async {
    _user = authResponse.user;
    _token = authResponse.token;
    _userRole = authResponse.user.role;
    _isLoggedIn = true;

    await _prefs.setString(
      AppConfig.userRoleStorageKey,
      authResponse.user.role,
    );
    await _prefs.setString(
      AppConfig.userIdStorageKey,
      authResponse.user.id.toString(),
    );
    await _prefs.setString(
      AppConfig.userDataStorageKey,
      jsonEncode(authResponse.user.toJson()),
    );
  }

  Future<void> _clearSession() async {
    await _prefs.remove(AppConfig.userRoleStorageKey);
    await _prefs.remove(AppConfig.userIdStorageKey);
    await _prefs.remove(AppConfig.userDataStorageKey);

    _user = null;
    _token = null;
    _userRole = null;
    _isLoggedIn = false;
    _errorMessage = null;
    _fieldErrors = {};
  }

  Future<void> refreshUser() async {
    await initialization;
    try {
      final fresh = await _apiService.getUserProfile();
      _user = fresh;
      _userRole = fresh.role;
      await _prefs.setString(AppConfig.userRoleStorageKey, _userRole ?? '');
      await _prefs.setString(
        AppConfig.userDataStorageKey,
        jsonEncode(_user!.toJson()),
      );
      notifyListeners();
    } catch (_) {
      // ignore errors here
    }
  }
}
