import '../../domain/entities/peer_entity.dart';

class PeerModel {
  final String id;
  final String displayName;
  final String? firstName;
  final String? lastName;
  final String? profilePhotoUrl;
  final String? companyName;
  final String? city;
  final String? state;
  final String? stateCode;
  final String? countryCode;
  final String? designation;
  final String? category;
  final int? lifeImpactedCount;
  final bool isVerified;
  final bool isBookmarked;
  final bool isFollowing;
  final bool isPro;
  final bool isOnline;
  final String connectionStatus;

  const PeerModel({
    required this.id,
    required this.displayName,
    this.firstName,
    this.lastName,
    this.profilePhotoUrl,
    this.companyName,
    this.city,
    this.state,
    this.stateCode,
    this.countryCode,
    this.designation,
    this.category,
    this.lifeImpactedCount,
    this.isVerified = false,
    this.isBookmarked = false,
    this.isFollowing = false,
    this.isPro = false,
    this.isOnline = false,
    this.connectionStatus = 'none',
  });

  static String? _extractNameOrString(dynamic val) {
    if (val == null) return null;
    if (val is Map) {
      final candidate = val['name'] ??
          val['category_name'] ??
          val['title'] ??
          val['sector_name'] ??
          val['label'];
      if (candidate == null) return null;
      final str = candidate.toString().trim();
      return (str.isEmpty || str.toLowerCase() == 'null') ? null : str;
    }
    if (val is String) {
      final str = val.trim();
      return (str.isEmpty || str.toLowerCase() == 'null') ? null : str;
    }
    return null;
  }

  factory PeerModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> userMap = json['follower'] is Map
        ? Map<String, dynamic>.from(json['follower'] as Map)
        : (json['user'] is Map
            ? Map<String, dynamic>.from(json['user'] as Map)
            : (json['member'] is Map
                ? Map<String, dynamic>.from(json['member'] as Map)
                : (json['peer'] is Map
                    ? Map<String, dynamic>.from(json['peer'] as Map)
                    : (json['following'] is Map
                        ? Map<String, dynamic>.from(json['following'] as Map)
                        : json))));

    final fName = userMap['first_name']?.toString() ?? '';
    final lName = userMap['last_name']?.toString() ?? '';
    String name = userMap['display_name']?.toString() ??
        userMap['name']?.toString() ??
        '$fName $lName'.trim();
    if (name.isEmpty) name = 'Peer';

    String? categoryStr;
    final rawCat = userMap['category'] ??
        json['category'] ??
        userMap['business_sub_category'] ??
        json['business_sub_category'] ??
        userMap['business_category'] ??
        json['business_category'] ??
        userMap['main_business_category'] ??
        json['main_business_category'] ??
        userMap['other_category_name'] ??
        json['other_category_name'] ??
        userMap['category_name'] ??
        json['category_name'] ??
        userMap['sector'] ??
        json['sector'] ??
        userMap['industry'] ??
        json['industry'];

    categoryStr = _extractNameOrString(rawCat);

    final cats = userMap['categories'] ?? json['categories'];
    if ((categoryStr == null || categoryStr.isEmpty) && cats is List && cats.isNotEmpty) {
      final first = cats.first;
      if (first is Map) {
        categoryStr = _extractNameOrString(first['level2_category']) ??
            _extractNameOrString(first['level1_category']) ??
            _extractNameOrString(first['category']) ??
            _extractNameOrString(first);
      } else {
        categoryStr = _extractNameOrString(first);
      }
    }
    categoryStr ??= _extractNameOrString(userMap['level4_category']) ??
        _extractNameOrString(userMap['level3_category']) ??
        _extractNameOrString(userMap['level2_category']) ??
        _extractNameOrString(userMap['level1_category']) ??
        _extractNameOrString(userMap['business_sub_category']) ??
        _extractNameOrString(userMap['business_category']) ??
        _extractNameOrString(userMap['main_business_category']) ??
        _extractNameOrString(userMap['other_category_name']) ??
        _extractNameOrString(userMap['category_name']) ??
        _extractNameOrString(userMap['business_type']) ??
        _extractNameOrString(userMap['sector']) ??
        _extractNameOrString(userMap['industry']) ??
        _extractNameOrString(json['business_sub_category']) ??
        _extractNameOrString(json['business_category']) ??
        _extractNameOrString(json['main_business_category']) ??
        _extractNameOrString(json['other_category_name']) ??
        _extractNameOrString(json['category_name']) ??
        _extractNameOrString(json['business_type']);

    final rawCity = userMap['city'] ??
        userMap['city_name'] ??
        userMap['business_city'] ??
        userMap['location'] ??
        userMap['formatted_location'] ??
        json['city'] ??
        json['city_name'] ??
        json['business_city'] ??
        json['location'];
    String? cityName;
    if (rawCity is Map) {
      cityName = rawCity['name']?.toString() ??
          rawCity['city_name']?.toString() ??
          rawCity['display_name']?.toString() ??
          rawCity['formatted_location']?.toString();
    } else if (rawCity != null &&
        rawCity.toString().trim().isNotEmpty &&
        rawCity.toString().trim().toLowerCase() != 'null') {
      final s = rawCity.toString().trim();
      if (int.tryParse(s) != null) {
        final altCity = userMap['city_name'] ??
            userMap['business_city'] ??
            json['city_name'] ??
            json['business_city'];
        if (altCity != null && altCity.toString().trim().isNotEmpty) {
          cityName = altCity.toString().trim();
        }
      } else {
        cityName = s;
      }
    }
    cityName ??= userMap['city_name']?.toString() ??
        userMap['business_city']?.toString() ??
        json['city_name']?.toString() ??
        json['business_city']?.toString();
    if (cityName != null &&
        (cityName.trim().isEmpty ||
            cityName.trim().toLowerCase() == 'null' ||
            int.tryParse(cityName.trim()) != null)) {
      cityName = null;
    }

    String? extractStateName(dynamic val) {
      final direct = _extractNameOrString(val);
      if (direct != null && int.tryParse(direct) == null) return direct;
      if (val is Map) {
        return _extractNameOrString(val['state_name']) ??
            _extractNameOrString(val['state']);
      }
      return null;
    }

    String? cleanToken(dynamic val) {
      if (val == null) return null;
      final str = val.toString().trim();
      if (str.isEmpty || str.toLowerCase() == 'null' || int.tryParse(str) != null) {
        return null;
      }
      return str;
    }

    String? stateName = (rawCity is Map
            ? (extractStateName(rawCity['state']) ??
                extractStateName(rawCity['state_name']))
            : null) ??
        extractStateName(userMap['state']) ??
        extractStateName(userMap['state_name']) ??
        extractStateName(userMap['business_state']) ??
        extractStateName(json['state']) ??
        extractStateName(json['state_name']) ??
        extractStateName(json['business_state']);

    String? stateCode = (rawCity is Map
            ? (cleanToken(rawCity['state_code']) ??
                cleanToken(rawCity['stateCode']))
            : null) ??
        cleanToken(userMap['state_code']) ??
        cleanToken(userMap['stateCode']) ??
        cleanToken(userMap['business_state_code']) ??
        cleanToken(json['state_code']) ??
        cleanToken(json['stateCode']) ??
        cleanToken(json['business_state_code']) ??
        (userMap['state'] is Map
            ? cleanToken((userMap['state'] as Map)['state_code'] ??
                (userMap['state'] as Map)['code'])
            : null);

    String? countryCode = (rawCity is Map
            ? (cleanToken(rawCity['country_code']) ??
                cleanToken(rawCity['countryCode']))
            : null) ??
        cleanToken(userMap['country_code']) ??
        cleanToken(userMap['countryCode']) ??
        cleanToken(json['country_code']) ??
        cleanToken(json['countryCode']);

    final rawFormattedLocation = cleanToken(
      (rawCity is Map
              ? (rawCity['formatted_location'] ?? rawCity['display_name'])
              : null) ??
          userMap['formatted_location'] ??
          userMap['location'] ??
          json['formatted_location'] ??
          json['location'] ??
          cityName,
    );

    if (rawFormattedLocation != null && rawFormattedLocation.contains(',')) {
      final parts = rawFormattedLocation
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.length >= 3) {
        final mid = parts[1];
        if (mid.length <= 3) {
          stateCode ??= mid;
        } else {
          stateName ??= mid;
        }
        final tail = parts[2];
        if (tail.length <= 3) {
          countryCode ??= tail;
        }
      } else if (parts.length == 2) {
        final second = parts[1];
        if (second.length == 2) {
          stateCode ??= second;
        } else if (second.length > 3) {
          stateName ??= second;
        }
      }
    }

    final rawImpact = userMap['life_impacted_count'] ??
        userMap['total_life_impact'] ??
        json['life_impacted_count'];
    final int? impact = rawImpact is num
        ? rawImpact.toInt()
        : int.tryParse(rawImpact?.toString() ?? '');

    final bool verified = userMap['is_verified'] == true ||
        userMap['is_verified_peer'] == true ||
        json['is_verified'] == true ||
        json['is_verified_peer'] == true;

    final bool bookmarked = userMap['is_bookmark'] == true ||
        userMap['is_bookmarked'] == true ||
        json['is_bookmark'] == true ||
        json['is_bookmarked'] == true;

    final bool following = userMap['is_following'] == true ||
        userMap['is_following'] == 1 ||
        userMap['is_following'] == '1' ||
        userMap['is_following'] == 'true' ||
        userMap['is_followed'] == true ||
        userMap['is_followed'] == 1 ||
        userMap['is_follow'] == true ||
        userMap['is_follow'] == 1 ||
        userMap['is_follow'] == '1' ||
        userMap['is_follow'] == 'true' ||
        userMap['following'] == true ||
        userMap['following'] == 1 ||
        json['is_following'] == true ||
        json['is_following'] == 1 ||
        json['is_following'] == '1' ||
        json['is_following'] == 'true' ||
        json['is_followed'] == true ||
        json['is_followed'] == 1 ||
        json['is_follow'] == true ||
        json['is_follow'] == 1 ||
        json['is_follow'] == '1' ||
        json['is_follow'] == 'true' ||
        json['following'] == true ||
        json['following'] == 1;

    final bool pro = userMap['is_pro'] == true ||
        userMap['is_pro'] == 1 ||
        userMap['is_pro'] == '1' ||
        userMap['is_pro'] == 'true' ||
        json['is_pro'] == true ||
        json['is_pro'] == 1 ||
        json['is_pro'] == '1' ||
        json['is_pro'] == 'true';

    final bool online = userMap['is_online'] == true ||
        userMap['is_online'] == 1 ||
        userMap['is_online'] == '1' ||
        userMap['online_status'] == 'online' ||
        json['is_online'] == true ||
        json['is_online'] == 1 ||
        json['is_online'] == '1' ||
        json['online_status'] == 'online';

    String connStatus = 'none';
    if (json['is_connected'] == true ||
        userMap['is_connected'] == true ||
        json['is_approved'] == true ||
        userMap['is_approved'] == true ||
        json['connected_at'] != null) {
      connStatus = 'connected';
    } else if (json['connection_status'] != null &&
        json['connection_status'].toString().isNotEmpty &&
        json['connection_status'].toString() != 'null') {
      connStatus = json['connection_status'].toString();
    } else if (userMap['connection_status'] != null &&
        userMap['connection_status'].toString().isNotEmpty &&
        userMap['connection_status'].toString() != 'null') {
      connStatus = userMap['connection_status'].toString();
    } else if (json['is_requested'] == true || userMap['is_requested'] == true) {
      connStatus = 'pending_sent';
    }

    return PeerModel(
      id: userMap['id']?.toString() ?? json['id']?.toString() ?? '',
      displayName: name,
      firstName: fName.isNotEmpty ? fName : null,
      lastName: lName.isNotEmpty ? lName : null,
      profilePhotoUrl: userMap['profile_photo_url']?.toString() ??
          userMap['profile_image_url']?.toString() ??
          userMap['profile_photo_image']?.toString() ??
          userMap['profile_image']?.toString() ??
          userMap['avatar']?.toString() ??
          json['profile_photo_url']?.toString() ??
          json['profile_image_url']?.toString(),
      companyName: _extractNameOrString(userMap['company_name']) ??
          _extractNameOrString(userMap['company']) ??
          _extractNameOrString(json['company_name']) ??
          _extractNameOrString(json['company']),
      city: cityName,
      state: stateName,
      stateCode: stateCode,
      countryCode: countryCode,
      designation: _extractNameOrString(userMap['designation']) ??
          _extractNameOrString(userMap['position']) ??
          _extractNameOrString(json['designation']),
      category: categoryStr,
      lifeImpactedCount: impact,
      isVerified: verified,
      isBookmarked: bookmarked,
      isFollowing: following,
      isPro: pro,
      isOnline: online,
      connectionStatus: connStatus,
    );
  }

  PeerModel copyWith({
    String? id,
    String? displayName,
    String? firstName,
    String? lastName,
    String? profilePhotoUrl,
    String? companyName,
    String? city,
    String? state,
    String? stateCode,
    String? countryCode,
    String? designation,
    String? category,
    int? lifeImpactedCount,
    bool? isVerified,
    bool? isBookmarked,
    bool? isFollowing,
    bool? isPro,
    bool? isOnline,
    String? connectionStatus,
  }) {
    return PeerModel(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      companyName: companyName ?? this.companyName,
      city: city ?? this.city,
      state: state ?? this.state,
      stateCode: stateCode ?? this.stateCode,
      countryCode: countryCode ?? this.countryCode,
      designation: designation ?? this.designation,
      category: category ?? this.category,
      lifeImpactedCount: lifeImpactedCount ?? this.lifeImpactedCount,
      isVerified: isVerified ?? this.isVerified,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isFollowing: isFollowing ?? this.isFollowing,
      isPro: isPro ?? this.isPro,
      isOnline: isOnline ?? this.isOnline,
      connectionStatus: connectionStatus ?? this.connectionStatus,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'display_name': displayName,
      'first_name': firstName,
      'last_name': lastName,
      'profile_photo_url': profilePhotoUrl,
      'company_name': companyName,
      'city': city,
      'state': state,
      'state_code': stateCode,
      'country_code': countryCode,
      'designation': designation,
      'category': category,
      'life_impacted_count': lifeImpactedCount,
      'is_verified': isVerified,
      'is_bookmarked': isBookmarked,
      'is_following': isFollowing,
      'is_pro': isPro,
      'is_online': isOnline,
      'connection_status': connectionStatus,
    };
  }

  PeerEntity toEntity() {
    return PeerEntity(
      id: id,
      displayName: displayName,
      firstName: firstName,
      lastName: lastName,
      profilePhotoUrl: profilePhotoUrl,
      companyName: companyName,
      city: city,
      state: state,
      stateCode: stateCode,
      countryCode: countryCode,
      designation: designation,
      category: category,
      lifeImpactedCount: lifeImpactedCount,
      isVerified: isVerified,
      isBookmarked: isBookmarked,
      isFollowing: isFollowing,
      isPro: isPro,
      isOnline: isOnline,
      connectionStatus: connectionStatus,
    );
  }
}
