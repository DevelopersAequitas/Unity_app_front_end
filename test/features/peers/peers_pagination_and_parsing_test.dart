import 'package:flutter_test/flutter_test.dart';
import 'package:unity_app/features/peers/data/models/peer_model.dart';
import 'package:unity_app/features/peers/domain/entities/peer_entity.dart';
import 'package:unity_app/features/peers/domain/repositories/peers_repository.dart';
import 'package:unity_app/features/peers/domain/usecases/get_all_peers_usecase.dart';
import 'package:unity_app/features/peers/domain/usecases/send_connection_request_usecase.dart';
import 'package:unity_app/features/peers/domain/usecases/toggle_peer_bookmark_usecase.dart';
import 'package:unity_app/features/peers/presentation/bloc/peers_bloc.dart';
import 'package:unity_app/features/peers/presentation/bloc/peers_event.dart';
import 'package:unity_app/features/peers/presentation/bloc/peers_state.dart';

class _FakePeersRepository implements PeersRepository {
  final Map<int, List<PeerEntity>> pages;
  final Map<String, List<PeerEntity>>? searchPages;
  final Duration delay;
  final List<int> requestedPages = [];
  final List<String?> requestedSearches = [];

  _FakePeersRepository({
    required this.pages,
    this.searchPages,
    this.delay = Duration.zero,
  });

  @override
  Future<List<PeerEntity>> getAllPeers({
    int page = 1,
    int limit = 20,
    String? search,
    String? sort,
  }) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    requestedPages.add(page);
    requestedSearches.add(search);
    final trimmed = search?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      if (searchPages != null) {
        return searchPages![trimmed.toLowerCase()] ?? const [];
      }
      return const [];
    }
    return pages[page] ?? const [];
  }

  @override
  Future<List<PeerEntity>> getCachedAllPeers() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PeerEntity _makePeer(
  String id, {
  String connectionStatus = 'none',
  String? companyName = 'Acme Corp',
  String? city = 'Ahmedabad',
}) {
  return PeerEntity(
    id: id,
    displayName: 'Peer $id',
    companyName: companyName,
    city: city,
    connectionStatus: connectionStatus,
  );
}

PeersBloc _createBloc(_FakePeersRepository repo) {
  return PeersBloc(
    getAllPeersUseCase: GetAllPeersUseCase(repo),
    sendConnectionRequestUseCase: SendConnectionRequestUseCase(repo),
    togglePeerBookmarkUseCase: TogglePeerBookmarkUseCase(repo),
  );
}

void main() {
  test('PeerModel.fromJson safely handles string/int category fields and map company without throwing', () {
    final modelWithStringLevel2 = PeerModel.fromJson({
      'id': 'u1',
      'display_name': 'Aarav Patel',
      'company': {'name': 'TechVentures'},
      'designation': {'title': 'Founder'},
      'categories': [
        {
          'level2_category': 'Software Engineering',
          'level1_category': 42,
          'category': 99,
        },
      ],
      'city': 'Ahmedabad',
    });

    expect(modelWithStringLevel2.id, 'u1');
    expect(modelWithStringLevel2.displayName, 'Aarav Patel');
    expect(modelWithStringLevel2.companyName, 'TechVentures');
    expect(modelWithStringLevel2.designation, 'Founder');
    expect(modelWithStringLevel2.category, 'Software Engineering');

    final modelWithIntCategory = PeerModel.fromJson({
      'id': 'u2',
      'name': 'Priya Shah',
      'categories': [
        {
          'level2_category': 123,
          'level1_category': {'name': 'Healthcare'},
        },
      ],
    });

    expect(modelWithIntCategory.id, 'u2');
    expect(modelWithIntCategory.category, 'Healthcare');
  });

  test('PeersBloc keeps hasMore true and auto-fetches Page 2 when Page 1 has < 12 unconnected peers', () async {
    final page1 = <PeerEntity>[
      for (int i = 1; i <= 15; i++) _makePeer('c$i', connectionStatus: 'connected'),
      for (int i = 1; i <= 4; i++) _makePeer('u$i'),
      const PeerEntity(
        id: 'inc1',
        displayName: 'Incomplete Peer',
        city: 'Surat',
        connectionStatus: 'none',
      ),
    ];
    final page2 = <PeerEntity>[
      for (int i = 5; i <= 16; i++) _makePeer('u$i'),
    ];

    final repo = _FakePeersRepository(pages: {1: page1, 2: page2});
    final bloc = _createBloc(repo);
    addTearDown(bloc.close);

    bloc.add(const PeersFetchRequested());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<PeersState>()
            .having((s) => s.status, 'status', PeersStatus.success)
            .having((s) => s.page, 'page', 2)
            .having((s) => s.hasMore, 'hasMore', isTrue)
            .having((s) => s.peers.length, 'visible peers length', 17),
      ),
    );
    expect(repo.requestedPages, [1, 2]);
  });

  test('PeersBloc loadMore skips intermediate connected-only page and stops when backend returns empty', () async {
    final page1 = <PeerEntity>[
      for (int i = 1; i <= 14; i++) _makePeer('p$i'),
    ];
    final page2 = <PeerEntity>[
      for (int i = 1; i <= 20; i++) _makePeer('conn$i', connectionStatus: 'connected'),
    ];
    final page3 = <PeerEntity>[
      for (int i = 15; i <= 21; i++) _makePeer('p$i'),
    ];

    final repo = _FakePeersRepository(pages: {1: page1, 2: page2, 3: page3});
    final bloc = _createBloc(repo);
    addTearDown(bloc.close);

    bloc.add(const PeersFetchRequested());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<PeersState>()
            .having((s) => s.status, 'status', PeersStatus.success)
            .having((s) => s.page, 'page', 1)
            .having((s) => s.peers.length, 'initial visible', 14),
      ),
    );

    bloc.add(const PeersLoadMoreRequested());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<PeersState>()
            .having((s) => s.isLoadingMore, 'isLoadingMore', isFalse)
            .having((s) => s.page, 'page', 3)
            .having((s) => s.hasMore, 'hasMore', isTrue)
            .having((s) => s.peers.length, 'visible after loadMore', 21),
      ),
    );
    expect(repo.requestedPages, [1, 2, 3]);

    // Page 4 is empty -> hasMore becomes false
    bloc.add(const PeersLoadMoreRequested());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<PeersState>()
            .having((s) => s.isLoadingMore, 'isLoadingMore', isFalse)
            .having((s) => s.hasMore, 'hasMore', isFalse),
      ),
    );
  });

  test('PeersBloc city search falls back to scanning unfiltered pages when backend search returns empty', () async {
    final page1 = <PeerEntity>[
      for (int i = 1; i <= 15; i++) _makePeer('ahm$i', city: 'Ahmedabad, IN'),
    ];
    final page2 = <PeerEntity>[
      for (int i = 16; i <= 25; i++) _makePeer('ahm$i', city: 'Ahmedabad, IN'),
      _makePeer('hyd1', city: 'Hyderabad, IN'),
      _makePeer('hyd2', city: 'Hyderabad'),
    ];

    final repo = _FakePeersRepository(
      pages: {1: page1, 2: page2},
      searchPages: {'hyderabad': const []},
    );
    final bloc = _createBloc(repo);
    addTearDown(bloc.close);

    bloc.add(const PeersFetchRequested());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<PeersState>()
            .having((s) => s.status, 'status', PeersStatus.success)
            .having((s) => s.peers.length, 'initial peers', 15),
      ),
    );

    bloc.add(const PeersSearchChanged('hyderabad'));
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<PeersState>()
            .having((s) => s.status, 'status', PeersStatus.success)
            .having((s) => s.searchQuery, 'searchQuery', 'hyderabad')
            .having(
              (s) => s.peers.map((p) => p.id).toList(),
              'hyderabad peer ids',
              ['hyd1', 'hyd2'],
            ),
      ),
    );
    expect(PeersState.matchesQuery(page2[10], 'hyderabad, in'), isTrue);
  });

  test('PeersBloc rapid search transitions ("h" -> "hyderabad") do not drop final query or lose unfiltered peers', () async {
    final page1 = <PeerEntity>[
      for (int i = 1; i <= 12; i++) _makePeer('ahm$i', city: 'Ahmedabad, IN'),
      _makePeer(
        'hyd_target',
        companyName: 'Hyderabad Solutions',
        city: 'Hyderabad, IN',
      ),
    ];

    final repo = _FakePeersRepository(
      pages: {1: page1},
      searchPages: {
        'h': [_makePeer('name_h', companyName: 'Harsh Ltd', city: 'Surat, IN')],
        'hyderabad': const [],
      },
      delay: const Duration(milliseconds: 20),
    );
    final bloc = _createBloc(repo);
    addTearDown(bloc.close);

    bloc.add(const PeersFetchRequested());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<PeersState>().having((s) => s.status, 'status', PeersStatus.success),
      ),
    );

    bloc.add(const PeersSearchChanged('h'));
    bloc.add(const PeersSearchChanged('hyderabad'));

    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<PeersState>()
            .having((s) => s.status, 'status', PeersStatus.success)
            .having((s) => s.searchQuery, 'searchQuery', 'hyderabad')
            .having(
              (s) => s.peers.map((p) => p.id).toList(),
              'matching peers',
              ['hyd_target'],
            ),
      ),
    );

    // Clearing search restores the unfiltered directory cleanly
    bloc.add(const PeersSearchChanged(''));
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<PeersState>()
            .having((s) => s.status, 'status', PeersStatus.success)
            .having((s) => s.searchQuery, 'searchQuery', '')
            .having((s) => s.peers.length, 'restored count', 13),
      ),
    );
  });
}
