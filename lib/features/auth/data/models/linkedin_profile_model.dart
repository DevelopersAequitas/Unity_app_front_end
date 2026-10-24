class LinkedInProfileModel {
  final bool isRegistered;
  final String email;
  final String firstName;
  final String lastName;
  final String? avatar;
  final String? linkedinId;
  final String? token;
  final String? phone;
  final String? dob;
  final String? city;
  final String? companyName;
  final String? designation;
  final String? headline;
  final String code;
  final String redirectUri;

  const LinkedInProfileModel({
    required this.isRegistered,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.avatar,
    this.linkedinId,
    this.token,
    this.phone,
    this.dob,
    this.city,
    this.companyName,
    this.designation,
    this.headline,
    required this.code,
    required this.redirectUri,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory LinkedInProfileModel.fromJson(
    Map<String, dynamic> json, {
    required String code,
    required String redirectUri,
  }) {
    final existingUser = json['existing_user'] is Map<String, dynamic>
        ? json['existing_user'] as Map<String, dynamic>
        : null;

    final token = (json['token'] ?? json['access_token']) as String?;

    return LinkedInProfileModel(
      isRegistered: json['is_registered'] == true,
      email: (json['email'] as String?)?.trim() ?? '',
      firstName: (json['first_name'] as String?)?.trim() ?? '',
      lastName: (json['last_name'] as String?)?.trim() ?? '',
      avatar: json['avatar'] as String?,
      linkedinId: json['linkedin_id']?.toString(),
      token: token,
      phone: (json['phone'] ?? json['phone_number'] ?? existingUser?['phone']) as String?,
      dob: (json['dob'] ?? json['birthdate'] ?? existingUser?['dob']) as String?,
      city: (json['city'] ?? json['location'] ?? existingUser?['city']) as String?,
      companyName: (json['company_name'] ?? json['company'] ?? existingUser?['company_name']) as String?,
      designation: (json['designation'] ?? json['headline'] ?? json['title'] ?? existingUser?['designation']) as String?,
      headline: (json['headline'] ?? json['designation']) as String?,
      code: code,
      redirectUri: redirectUri,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is_registered': isRegistered,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'avatar': avatar,
      'linkedin_id': linkedinId,
      'token': token,
      'phone': phone,
      'dob': dob,
      'city': city,
      'company_name': companyName,
      'designation': designation,
      'headline': headline,
      'code': code,
      'redirect_uri': redirectUri,
    };
  }
}
