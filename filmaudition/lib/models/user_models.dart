class User {
  final int id;
  final String username;
  final String email;
  final String role;
  final String? phone;
  final String? status;
  final Map<String, dynamic>? socials;
  final DateTime? createdAt;
  final DateTime? lastLogin;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    this.phone,
    this.status,
    this.socials,
    this.createdAt,
    this.lastLogin,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      phone: json['phone'] as String?,
      status: json['status'] as String?,
      socials: json['socials'] as Map<String, dynamic>?,
      createdAt: json['createdate'] != null
          ? DateTime.parse(json['createdate'] as String)
          : null,
      lastLogin: json['lastLogin'] != null
          ? DateTime.parse(json['lastLogin'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'role': role,
      'phone': phone,
      'status': status,
      'socials': socials,
      'createdate': createdAt?.toIso8601String(),
      'lastLogin': lastLogin?.toIso8601String(),
    };
  }
}

class AuthResponse {
  final String token;
  final String? refreshToken;
  final User user;

  AuthResponse({required this.token, this.refreshToken, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    final payload = data ?? json;

    return AuthResponse(
      token: payload['token'] as String,
      refreshToken: payload['refreshToken'] as String?,
      user: User.fromJson(payload['user'] as Map<String, dynamic>),
    );
  }
}

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() {
    return {'email': email, 'password': password};
  }
}

class RegisterTalentRequest {
  final String name;
  final int age;
  final String gender;
  final String bio;
  final String? experiences;
  final String username;
  final String email;
  final String password;
  final String? phone;
  final Map<String, dynamic>? socials;
  final String? profilePictureUrl;

  RegisterTalentRequest({
    required this.name,
    required this.age,
    required this.gender,
    required this.bio,
    this.experiences,
    required this.username,
    required this.email,
    required this.password,
    this.phone,
    this.socials,
    this.profilePictureUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'gender': gender,
      'bio': bio,
      'experiences': experiences,
      'username': username,
      'email': email,
      'password': password,
      'phone': phone,
      if (socials != null) 'socials': socials,
      if (profilePictureUrl != null) 'profilePictureUrl': profilePictureUrl,
      'role': 'TALENT',
    };
  }
}

class RegisterFilmmakerRequest {
  final String username;
  final String email;
  final String password;
  final String? phone;
  final String? name;
  final int? age;
  final String? bio;
  final String? experiences; // mapped to works/experiences on backend
  final Map<String, dynamic>? socials;
  final String? profilePictureUrl;

  RegisterFilmmakerRequest({
    required this.username,
    required this.email,
    required this.password,
    this.phone,
    this.name,
    this.age,
    this.bio,
    this.experiences,
    this.socials,
    this.profilePictureUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
      'phone': phone,
      if (socials != null) 'socials': socials,
      if (profilePictureUrl != null) 'profilePictureUrl': profilePictureUrl,
      if (name != null) 'name': name,
      if (age != null) 'age': age,
      if (bio != null) 'bio': bio,
      if (experiences != null) 'experiences': experiences,
      'role': 'FILMMAKER',
    };
  }
}

class RegisterAdminRequest {
  final String username;
  final String email;
  final String password;
  final String? phone;
  final Map<String, dynamic>? socials;

  RegisterAdminRequest({
    required this.username,
    required this.email,
    required this.password,
    this.phone,
    this.socials,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'username': username,
      'email': email,
      'password': password,
      'role': 'ADMIN',
    };

    if (phone != null) data['phone'] = phone;
    if (socials != null) data['socials'] = socials;

    return data;
  }
}

class UploadedMediaResult {
  final int mediaId;
  final String url;
  final String? type;

  UploadedMediaResult({required this.mediaId, required this.url, this.type});

  factory UploadedMediaResult.fromJson(Map<String, dynamic> json) {
    return UploadedMediaResult(
      mediaId: json['mediaId'] as int,
      url: json['url'] as String,
      type: json['type'] as String?,
    );
  }
}

class ValidationException implements Exception {
  final String message;
  final Map<String, String> fieldErrors;

  ValidationException(this.message, [Map<String, String>? fieldErrors])
    : fieldErrors = fieldErrors ?? {};

  @override
  String toString() => message;
}

class TalentProfile {
  final int id;
  final int userId;
  final String? name;
  final int? age;
  final String? gender;
  final String? bio;
  final String? experiences;
  final String? username;
  final String? profilePictureUrl;
  final String? latestWork;
  final List<SkillItem> skills;

  TalentProfile({
    required this.id,
    required this.userId,
    this.name,
    this.age,
    this.gender,
    this.bio,
    this.experiences,
    this.username,
    this.profilePictureUrl,
    this.latestWork,
    this.skills = const [],
  });

  factory TalentProfile.fromJson(Map<String, dynamic> json) {
    final skillsJson = json['skills'];
    final parsedSkills = skillsJson is List
        ? skillsJson
              .whereType<Map<String, dynamic>>()
              .map(SkillItem.fromJson)
              .toList()
        : <SkillItem>[];

    return TalentProfile(
      id: json['id'] as int,
      userId: json['userId'] as int,
      name: json['name'] as String?,
      age: json['age'] as int?,
      gender: json['gender'] as String?,
      bio: json['bio'] as String?,
      experiences: json['experiences'] as String?,
      username: json['username'] as String?,
      profilePictureUrl: json['profilePictureUrl'] as String?,
      latestWork: json['latestWork'] as String?,
      skills: parsedSkills,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'bio': bio,
      'age': age,
      'gender': gender,
      'experiences': experiences,
      'username': username,
      'profilePictureUrl': profilePictureUrl,
      'latestWork': latestWork,
      'skills': skills.map((skill) => skill.toJson()).toList(),
    };
  }
}

class SkillItem {
  final int? skillId;
  final String? skillName;

  SkillItem({this.skillId, this.skillName});

  factory SkillItem.fromJson(Map<String, dynamic> json) {
    return SkillItem(
      skillId: json['skillId'] as int?,
      skillName: json['skillName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'skillId': skillId, 'skillName': skillName};
  }
}

class PortfolioItem {
  final int id;
  final int userId;
  final String title;
  final String? description;
  final String? role;
  final bool? countAsExperience;
  final int? mediaId;
  final String? mediaUrl;
  final String? mediaType;

  PortfolioItem({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.role,
    this.countAsExperience,
    this.mediaId,
    this.mediaUrl,
    this.mediaType,
  });

  factory PortfolioItem.fromJson(Map<String, dynamic> json) {
    return PortfolioItem(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      role: json['role'] as String?,
      countAsExperience: json['countAsExperience'] as bool?,
      mediaId: json['mediaId'] as int?,
      mediaUrl: json['mediaUrl'] as String?,
      mediaType: json['mediaType'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'role': role,
      'countAsExperience': countAsExperience,
      'mediaId': mediaId,
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
    };
  }
}

class Audition {
  final int auditionId;
  final int filmmakerId;
  final String title;
  final String? description;
  final String? role;
  final String? requirements;
  final String startDate;
  final String endDate;
  final bool applicationsClosed;

  Audition({
    required this.auditionId,
    required this.filmmakerId,
    required this.title,
    this.description,
    this.role,
    this.requirements,
    required this.startDate,
    required this.endDate,
    this.applicationsClosed = false,
  });

  factory Audition.fromJson(Map<String, dynamic> json) {
    return Audition(
      auditionId: json['auditionId'] as int,
      filmmakerId: json['filmmakerId'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      role: json['role'] as String?,
      requirements: json['requirements'] as String?,
      startDate: json['startDate'] as String,
      endDate: json['endDate'] as String,
      applicationsClosed: json['applicationsClosed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'auditionId': auditionId,
      'filmmakerId': filmmakerId,
      'title': title,
      'description': description,
      'role': role,
      'requirements': requirements,
      'startDate': startDate,
      'endDate': endDate,
      'applicationsClosed': applicationsClosed,
    };
  }
}

class ApplicationItem {
  final int applicationId;
  final int auditionId;
  final int talentId;
  final String status;
  // Optional talent fields when returned for audition owner
  final String? talentName;
  final int? talentAge;
  final String? talentGender;
  final String? talentBio;
  final String? talentExperiences;
  final int? talentUserId;
  final String? auditionTitle;
  final String? auditionRole;
  final String? auditionDescription;
  final String? auditionStartDate;
  final String? auditionEndDate;
  final String? filmmakerName;
  final int? filmmakerId;
  final int? filmmakerUserId;

  ApplicationItem({
    required this.applicationId,
    required this.auditionId,
    required this.talentId,
    required this.status,
    this.talentName,
    this.talentAge,
    this.talentGender,
    this.talentBio,
    this.talentExperiences,
    this.talentUserId,
    this.auditionTitle,
    this.auditionRole,
    this.auditionDescription,
    this.auditionStartDate,
    this.auditionEndDate,
    this.filmmakerName,
    this.filmmakerId,
    this.filmmakerUserId,
  });

  factory ApplicationItem.fromJson(Map<String, dynamic> json) {
    return ApplicationItem(
      applicationId: json['applicationId'] as int,
      auditionId: json['auditionId'] as int,
      talentId: json['talentId'] as int,
      status: json['status'] as String,
      talentName: json['talentName'] as String?,
      talentAge: json['talentAge'] as int?,
      talentGender: json['talentGender'] as String?,
      talentBio: json['talentBio'] as String?,
      talentExperiences: json['talentExperiences'] as String?,
      talentUserId: json['talentUserId'] as int?,
      auditionTitle: json['auditionTitle'] as String?,
      auditionRole: json['auditionRole'] as String?,
      auditionDescription: json['auditionDescription'] as String?,
      auditionStartDate: json['auditionStartDate'] as String?,
      auditionEndDate: json['auditionEndDate'] as String?,
      filmmakerName: json['filmmakerName'] as String?,
      filmmakerId: json['filmmakerId'] as int?,
      filmmakerUserId: json['filmmakerUserId'] as int?,
    );
  }
}

class InterviewItem {
  final int interviewId;
  final int applicationId;
  final int talentId;
  final String status;
  final String interviewDate;
  final String? interviewLink;
  final bool accepted;
  final int? auditionId;
  final String? auditionTitle;
  final String? auditionRole;
  final String? filmmakerName;
  final String? talentName;
  final String? applicationStatus;
  final int? filmmakerId;
  final int? filmmakerUserId;

  InterviewItem({
    required this.interviewId,
    required this.applicationId,
    required this.talentId,
    required this.status,
    required this.interviewDate,
    this.interviewLink,
    required this.accepted,
    this.auditionId,
    this.auditionTitle,
    this.auditionRole,
    this.filmmakerName,
    this.talentName,
    this.applicationStatus,
    this.filmmakerId,
    this.filmmakerUserId,
  });

  factory InterviewItem.fromJson(Map<String, dynamic> json) {
    return InterviewItem(
      interviewId: json['interviewId'] as int,
      applicationId: json['applicationId'] as int,
      talentId: json['talentId'] as int,
      status: json['status'] as String,
      interviewDate: json['interviewDate'] as String,
      interviewLink: json['interviewLink'] as String?,
      accepted: json['accepted'] as bool? ?? false,
      auditionId: json['auditionId'] as int?,
      auditionTitle: json['auditionTitle'] as String?,
      auditionRole: json['auditionRole'] as String?,
      filmmakerName: json['filmmakerName'] as String?,
      talentName: json['talentName'] as String?,
      applicationStatus: json['applicationStatus'] as String?,
      filmmakerId: json['filmmakerId'] as int?,
      filmmakerUserId: json['filmmakerUserId'] as int?,
    );
  }
}
