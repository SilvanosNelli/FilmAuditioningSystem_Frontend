class AppConfig {
  // API Configuration
  static const String baseUrl = 'http://13.233.211.55:3000';
  // API Endpoints
  static const String authLoginEndpoint = '/auth/login';
  static const String authRegisterEndpoint = '/auth/register';
  
  // User Endpoints
  static const String userProfileEndpoint = '/users/profile';
  
  // Talent Endpoints
  static const String talentProfilesEndpoint = '/talent-profiles';
  static const String talentProfileMeEndpoint = '/talent-profiles/me';
  static const String portfolioEndpoint = '/portfolio';
  static const String portfolioMeEndpoint = '/portfolio/me';
  static const String portfolioByUserEndpoint = '/portfolio/user';
  static const String skillsEndpoint = '/skills';
  
  // Filmmaker Endpoints
  static const String filmmakersProfilesEndpoint = '/filmmaker-profiles';
  static const String filmmakerProfileMeEndpoint = '/filmmaker-profiles/me';
  static const String pendingFilmmakersEndpoint = '/admin/filmmakers/pending';
  static const String pendingFilmmakerDetailsPath = '/admin/filmmakers';
  static const String adminUsersEndpoint = '/admin/users';
  static const String adminLogsEndpoint = '/admin/logs';
  static const String auditionsEndpoint = '/auditions';
  static const String auditionsActiveEndpoint = '/auditions/active';
  static const String auditionsMineEndpoint = '/auditions/my-auditions';
  static const String filmmakerDashboardStatsEndpoint = '/dashboard/filmmaker/stats';

  // Health
  static const String healthEndpoint = '/health';
  
  // Application Endpoints
  static const String applicationsEndpoint = '/applications';
  
  // Interview Endpoints
  static const String interviewsEndpoint = '/interviews';
  
  // Notifications Endpoint
  static const String notificationsEndpoint = '/notifications';
  static const String adminNotificationsEndpoint = '/admin/notifications';

  // Verification
  static const String verificationDocumentsEndpoint = '/verification/documents';
  static const String verificationDocumentsRegistrationEndpoint = '/verification/documents-registration';
  static const String verificationPendingEndpoint = '/admin/verification/pending';
  static const String verificationAllEndpoint = '/admin/verification/all';
  static const String verificationApprovePath = '/admin/verification';

  // Media
  static const String mediaUploadEndpoint = '/media/upload';
  static const String mediaEndpoint = '/media';
  
  // Storage Keys
  static const String tokenStorageKey = 'auth_token';
  static const String refreshTokenStorageKey = 'refresh_token';
  static const String userRoleStorageKey = 'user_role';
  static const String userIdStorageKey = 'user_id';
  static const String userDataStorageKey = 'user_data';
  
  // User Roles
  static const String roleTalent = 'TALENT';
  static const String roleFilmmaker = 'FILMMAKER';
  static const String roleAdmin = 'ADMIN';
  
  // Filmmaker Status
  static const String filmmakersStatusPending = 'PENDING';
  static const String filmmakersStatusActive = 'ACTIVE';
  static const String filmmakersStatusRejected = 'REJECTED';
  
  // Application Status
  static const String applicationStatusApplied = 'APPLIED';
  static const String applicationStatusShortlisted = 'SHORTLISTED';
  static const String applicationStatusRejected = 'REJECTED';
  static const String applicationStatusSelected = 'SELECTED';
  static const String applicationStatusWithdrawn = 'WITHDRAWN';
  
  // Interview Status
  static const String interviewStatusScheduled = 'SCHEDULED';
  static const String interviewStatusCompleted = 'COMPLETED';
  static const String interviewStatusCancelled = 'CANCELLED';
  
  // Timeout
  static const Duration requestTimeout = Duration(seconds: 30);
}
