import 'package:equatable/equatable.dart';
import '../../domain/entities/peer_entity.dart';

enum PeersStatus { initial, loading, success, failure }

class PeersState extends Equatable {
  final PeersStatus status;
  final List<PeerEntity> allPeers;
  final List<PeerEntity> bookmarkedPeersList;
  final bool isLoadingBookmarks;
  final bool isLoadingMoreBookmarks;
  final bool hasMoreBookmarks;
  final int bookmarksPage;
  final int totalBookmarks;
  final bool hasMore;
  final bool isLoadingMore;
  final int page;
  final String searchQuery;
  final String selectedSort;
  final String? errorMessage;

  const PeersState({
    this.status = PeersStatus.initial,
    this.allPeers = const [],
    this.bookmarkedPeersList = const [],
    this.isLoadingBookmarks = false,
    this.isLoadingMoreBookmarks = false,
    this.hasMoreBookmarks = true,
    this.bookmarksPage = 1,
    this.totalBookmarks = 0,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.page = 1,
    this.searchQuery = '',
    this.selectedSort = 'Most Recent',
    this.errorMessage,
  });

  static bool isNotConnected(PeerEntity p) {
    final status = p.connectionStatus.toLowerCase();
    return status != 'connected' &&
        status != 'approved' &&
        status != 'accepted' &&
        status != 'is_connected';
  }

  /// Returns filtered peers based on searchQuery.
  List<PeerEntity> get peers {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) {
      return allPeers.where(isNotConnected).toList();
    }
    return allPeers.where((p) => matchesQuery(p, q)).toList();
  }

  /// Returns bookmarked peers fetched from /bookmarked-peers or local bookmarks.
  List<PeerEntity> get bookmarkedPeers {
    final q = searchQuery.trim().toLowerCase();
    final sourceList = bookmarkedPeersList.isNotEmpty
        ? bookmarkedPeersList
        : allPeers.where((p) => p.isBookmarked).toList();

    if (q.isEmpty) return sourceList;
    return sourceList.where((p) => matchesQuery(p, q)).toList();
  }

  static const List<({String name, Set<String> codes, Set<String> cities})>
  _indianStateEntries = [
    (
      name: 'gujarat',
      codes: {'gj'},
      cities: {
        'ahmedabad',
        'surat',
        'vadodara',
        'baroda',
        'rajkot',
        'gandhinagar',
        'bhavnagar',
        'jamnagar',
        'junagadh',
        'anand',
        'navsari',
        'morbi',
        'nadiad',
        'surendranagar',
        'bharuch',
        'mehsana',
        'bhuj',
        'porbandar',
        'palanpur',
        'valsad',
        'vapi',
        'gondal',
        'veraval',
        'godhra',
        'patan',
        'kalol',
        'dahod',
        'botad',
        'amreli',
        'deesa',
        'jetpur',
        'kutch',
        'ankleshwar',
        'himatnagar',
        'modasa',
        'bardoli',
        'halol',
        'sanand',
        'mundra',
        'gandhidham',
      },
    ),
    (
      name: 'maharashtra',
      codes: {'mh'},
      cities: {
        'mumbai',
        'pune',
        'nagpur',
        'nashik',
        'thane',
        'navi mumbai',
        'aurangabad',
        'solapur',
        'kolhapur',
        'amravati',
        'sangli',
        'jalgaon',
        'satara',
      },
    ),
    (
      name: 'karnataka',
      codes: {'ka'},
      cities: {
        'bengaluru',
        'bangalore',
        'mysuru',
        'mysore',
        'mangaluru',
        'mangalore',
        'hubli',
        'hubballi',
        'belagavi',
        'belgaum',
        'kalaburagi',
        'udupi',
      },
    ),
    (
      name: 'delhi',
      codes: {'dl'},
      cities: {'delhi', 'new delhi', 'dwarka', 'rohini', 'saket'},
    ),
    (
      name: 'rajasthan',
      codes: {'rj'},
      cities: {
        'jaipur',
        'udaipur',
        'jodhpur',
        'kota',
        'ajmer',
        'bikaner',
        'bhilwara',
        'alwar',
      },
    ),
    (
      name: 'tamil nadu',
      codes: {'tn'},
      cities: {
        'chennai',
        'coimbatore',
        'madurai',
        'tiruchirappalli',
        'trichy',
        'salem',
        'tiruppur',
        'vellore',
        'erode',
      },
    ),
    (
      name: 'telangana',
      codes: {'tg', 'ts'},
      cities: {'hyderabad', 'secunderabad', 'warangal', 'nizamabad', 'karimnagar'},
    ),
    (
      name: 'uttar pradesh',
      codes: {'up'},
      cities: {
        'lucknow',
        'noida',
        'greater noida',
        'ghaziabad',
        'kanpur',
        'varanasi',
        'agra',
        'prayagraj',
        'allahabad',
        'meerut',
      },
    ),
    (
      name: 'west bengal',
      codes: {'wb'},
      cities: {'kolkata', 'calcutta', 'howrah', 'siliguri', 'durgapur', 'asansol'},
    ),
    (
      name: 'madhya pradesh',
      codes: {'mp'},
      cities: {'indore', 'bhopal', 'jabalpur', 'gwalior', 'ujjain', 'rewa'},
    ),
    (
      name: 'punjab',
      codes: {'pb'},
      cities: {'chandigarh', 'ludhiana', 'amritsar', 'jalandhar', 'patiala', 'mohali'},
    ),
    (
      name: 'haryana',
      codes: {'hr'},
      cities: {'gurugram', 'gurgaon', 'faridabad', 'panipat', 'karnal', 'ambala', 'hisar'},
    ),
    (
      name: 'kerala',
      codes: {'kl'},
      cities: {
        'kochi',
        'cochin',
        'thiruvananthapuram',
        'trivandrum',
        'kozhikode',
        'thrissur',
        'kannur',
        'kollam',
      },
    ),
    (
      name: 'andhra pradesh',
      codes: {'ap'},
      cities: {'visakhapatnam', 'vijayawada', 'guntur', 'tirupati', 'nellore', 'kakinada'},
    ),
    (
      name: 'bihar',
      codes: {'br'},
      cities: {'patna', 'gaya', 'bhagalpur', 'muzaffarpur'},
    ),
    (
      name: 'odisha',
      codes: {'od', 'or'},
      cities: {'bhubaneswar', 'cuttack', 'rourkela', 'puri', 'sambalpur'},
    ),
    (
      name: 'assam',
      codes: {'as'},
      cities: {'guwahati', 'dibrugarh', 'silchar', 'jorhat'},
    ),
    (
      name: 'chhattisgarh',
      codes: {'cg', 'ct'},
      cities: {'raipur', 'bilaspur', 'bhilai', 'durg'},
    ),
    (
      name: 'jharkhand',
      codes: {'jh'},
      cities: {'ranchi', 'jamshedpur', 'dhanbad', 'bokaro'},
    ),
    (
      name: 'uttarakhand',
      codes: {'uk', 'ut'},
      cities: {'dehradun', 'haridwar', 'rishikesh', 'haldwani', 'nainital'},
    ),
    (
      name: 'himachal pradesh',
      codes: {'hp'},
      cities: {'shimla', 'dharamshala', 'solan', 'manali'},
    ),
    (
      name: 'goa',
      codes: {'ga'},
      cities: {'panaji', 'margao', 'vasco', 'mapusa', 'goa'},
    ),
  ];

  static bool matchesQuery(PeerEntity p, String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) return true;

    final city = (p.city ?? '').toLowerCase();
    final state = (p.state ?? '').toLowerCase();
    final stateCode = (p.stateCode ?? '').toLowerCase();
    final countryCode = (p.countryCode ?? '').toLowerCase();
    final fields = [
      p.displayName.toLowerCase(),
      (p.firstName ?? '').toLowerCase(),
      (p.lastName ?? '').toLowerCase(),
      (p.companyName ?? '').toLowerCase(),
      (p.designation ?? '').toLowerCase(),
      (p.category ?? '').toLowerCase(),
      city,
      state,
      stateCode,
      countryCode,
    ];

    if (fields.any((field) => field.contains(query))) return true;

    // Support reverse containment (e.g. q is "Ahmedabad, Gujarat" and city is "Ahmedabad")
    if (city.isNotEmpty && query.contains(city)) return true;

    // Match state name/code queries (e.g. "Gujarat" or "GJ") against peer's state, stateCode, or major state cities
    final cityTokens = city
        .split(RegExp(r'[\s,.-]+'))
        .where((t) => t.isNotEmpty)
        .toList();
    for (final entry in _indianStateEntries) {
      final queryMatchesEntry =
          entry.codes.contains(query) ||
          entry.name == query ||
          (query.length >= 3 && entry.name.contains(query));
      if (!queryMatchesEntry) continue;

      if (state == entry.name ||
          (state.isNotEmpty &&
              (state.contains(entry.name) || entry.codes.contains(state))) ||
          (stateCode.isNotEmpty && entry.codes.contains(stateCode))) {
        return true;
      }

      if (city.isNotEmpty &&
          (cityTokens.any(entry.codes.contains) ||
              entry.cities.any((c) => city == c || city.contains(c)))) {
        return true;
      }
    }

    // Support multi-word / comma-separated queries (e.g. "hyderabad, in" or "priyanka shah")
    final tokens = query
        .split(RegExp(r'[\s,]+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.length > 1) {
      final combined = fields.where((f) => f.isNotEmpty).join(' ');
      if (tokens.every(combined.contains)) return true;
    }

    return false;
  }

  PeersState copyWith({
    PeersStatus? status,
    List<PeerEntity>? allPeers,
    List<PeerEntity>? bookmarkedPeersList,
    bool? isLoadingBookmarks,
    bool? isLoadingMoreBookmarks,
    bool? hasMoreBookmarks,
    int? bookmarksPage,
    int? totalBookmarks,
    bool? hasMore,
    bool? isLoadingMore,
    int? page,
    String? searchQuery,
    String? selectedSort,
    String? errorMessage,
  }) {
    return PeersState(
      status: status ?? this.status,
      allPeers: allPeers ?? this.allPeers,
      bookmarkedPeersList: bookmarkedPeersList ?? this.bookmarkedPeersList,
      isLoadingBookmarks: isLoadingBookmarks ?? this.isLoadingBookmarks,
      isLoadingMoreBookmarks: isLoadingMoreBookmarks ?? this.isLoadingMoreBookmarks,
      hasMoreBookmarks: hasMoreBookmarks ?? this.hasMoreBookmarks,
      bookmarksPage: bookmarksPage ?? this.bookmarksPage,
      totalBookmarks: totalBookmarks ?? this.totalBookmarks,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      page: page ?? this.page,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedSort: selectedSort ?? this.selectedSort,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allPeers,
        bookmarkedPeersList,
        isLoadingBookmarks,
        isLoadingMoreBookmarks,
        hasMoreBookmarks,
        bookmarksPage,
        totalBookmarks,
        hasMore,
        isLoadingMore,
        page,
        searchQuery,
        selectedSort,
        errorMessage,
      ];
}
