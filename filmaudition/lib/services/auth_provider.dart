import 'package:flutter/material.dart';
import 'dart:convert';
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
  late final Future<void> _initializationFuture;

  // Getters
  User? get user => _user;
  String? get token => _token;
  String? get userRole => _userRole;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;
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
      _token = savedToken;
      _userRole = savedRole;

      if (savedUserData != null && savedUserData.isNotEmpty) {
        try {
          final parsedUser = jsonDecode(savedUserData) as Map<String, dynamic>;
          _user = User.fromJson(parsedUser);
          _userRole ??= _user?.role;
        } catch (_) {
          // Ignore stale cached user data and continue with the stored token/role.
        }
      }

      if (_userRole == null && _user != null) {
        _userRole = _user!.role;
      }

      if (_userRole == null) {
        await _clearSession();
        _isInitialized = true;
        notifyListeners();
        return;
      }

      _isLoggedIn = true;
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    await initialization;
    _isLoading = true;
    _errorMessage = null;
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
      if (message == 'Account is pending approval. Please wait for administrator verification.') {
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
  }) async {
    await initialization;
    _isLoading = true;
    _errorMessage = null;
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
      );

      final authResponse = await _apiService.registerTalent(request);

      _user = authResponse.user;
      _token = authResponse.token;
      _userRole = authResponse.user.role;
      _isLoggedIn = true;

      await _saveSession(authResponse);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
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
  }) async {
    await initialization;
    _isLoading = true;
    _errorMessage = null;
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
      );

      final authResponse = await _apiService.registerFilmmaker(request);

      _user = authResponse.user;
      _token = authResponse.token;
      _userRole = authResponse.user.role;
      _isLoggedIn = true;

      await _saveSession(authResponse);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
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

    await _prefs.setString(AppConfig.userRoleStorageKey, authResponse.user.role);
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
  }

  Future<void> refreshUser() async {
    await initialization;
    try {
      final fresh = await _apiService.getUserProfile();
      _user = fresh;
      _userRole = fresh.role;
      await _prefs.setString(AppConfig.userRoleStorageKey, _userRole ?? '');
      await _prefs.setString(AppConfig.userDataStorageKey, jsonEncode(_user!.toJson()));
      notifyListeners();
    } catch (_) {
      // ignore errors here
    }
  }
}
