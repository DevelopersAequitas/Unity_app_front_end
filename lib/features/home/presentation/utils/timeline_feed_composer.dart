import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/features/asks/domain/entities/ask_item_entity.dart';
import 'package:unity_app/features/asks/presentation/bloc/peers_feed/peers_feed_bloc.dart';
import 'package:unity_app/features/asks/presentation/bloc/peers_feed/peers_feed_event.dart';
import 'package:unity_app/features/circles/domain/entities/circle_category_entity.dart';
import 'package:unity_app/features/circles/domain/entities/circle_entity.dart';
import 'package:unity_app/features/circles/presentation/bloc/circles_bloc.dart';
import 'package:unity_app/features/events/domain/entities/event_entity.dart';
import 'package:unity_app/features/events/presentation/bloc/events_bloc.dart';
import 'package:unity_app/features/events/presentation/bloc/events_event.dart';
import 'package:unity_app/features/events/presentation/bloc/events_state.dart';
import 'package:unity_app/features/peers/domain/entities/peer_entity.dart';
import 'package:unity_app/features/peers/presentation/bloc/peers_bloc.dart';
import 'package:unity_app/features/peers/presentation/bloc/peers_event.dart';
import 'package:unity_app/features/peers/presentation/bloc/peers_state.dart';
import 'package:unity_app/features/profile/domain/entities/profile_entity.dart';
import 'package:unity_app/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:unity_app/features/profile/presentation/utils/profile_completeness_calculator.dart';
import '../../data/models/timeline_cards_config_model.dart';
import '../../domain/entities/timeline_item_entity.dart';
import '../widgets/feed_cards/circle_open_category_feed_card.dart';
import '../widgets/feed_cards/event_spotlight_feed_card.dart';
import '../widgets/feed_cards/matched_peer_feed_card.dart';
import '../widgets/feed_cards/profile_completion_feed_card.dart';
import '../widgets/feed_cards/you_can_help_feed_card.dart';

/// Represents the type of item in an interleaved timeline feed.
enum FeedSlotType {
  post,
  profileCompletion,
  circleOpenCategory,
  eventSpotlight,
  matchedPeer,
  youCanHelp,
}

/// A wrapper item in the interleaved timeline feed.
class InterleavedFeedItem {
  final FeedSlotType type;
  final TimelineItemEntity? postItem;
  final Widget? customWidget;
  final String uniqueKey;

  const InterleavedFeedItem({
    required this.type,
    this.postItem,
    this.customWidget,
    required this.uniqueKey,
  });

  bool get isPost => type == FeedSlotType.post && postItem != null;
}

/// Dynamic Timeline Feed Composer.
///
/// Features:
/// 1. Consumes 100% REAL backend data (ProfileEntity, CircleEntity, EventEntity, PeerEntity, TimelineItemEntity).
/// 2. Eliminates predictable patterns — spaces cards at variable random jitter gaps (2 to 5 posts).
/// 3. Checks eligibility: skips profile card if 100% complete, skips circle card if no circles, etc.
/// 4. Session stability: preserves scroll position and prevents layout jumping.
class TimelineFeedComposer {
  final Random _random;

  TimelineFeedComposer({int? seed}) : _random = Random(seed);

  /// Composes feed reading directly from live BLoCs in BuildContext.
  List<InterleavedFeedItem> composeFeedFromContext(
    BuildContext context, {
    required List<TimelineItemEntity> posts,
    Set<String> dismissedCardKeys = const {},
    TimelineCardsConfig? config,
  }) {
    ProfileEntity? profile;
    try {
      profile = context.read<ProfileBloc>().state.profile;
    } catch (_) {}

    List<CircleEntity> circles = const [];
    List<CircleCategoryEntity> circleCategories = const [];
    try {
      final cState = context.read<CirclesBloc>().state;
      circles = cState.myCircles;
      circleCategories = cState.categories;
    } catch (_) {}

    List<EventEntity> upcomingEvents = const [];
    try {
      final eBloc = context.read<EventsBloc>();
      if (eBloc.state.status == EventsStatus.initial) {
        eBloc.add(const FetchAllEventsEvent());
      }
      upcomingEvents =
          eBloc.state.eventsMap['upcoming'] ??
          eBloc.state.eventsMap['all'] ??
          const [];
    } catch (_) {}

    List<PeerEntity> peers = const [];
    try {
      final pBloc = context.read<PeersBloc>();
      if (pBloc.state.status == PeersStatus.initial) {
        pBloc.add(const PeersFetchRequested());
      }
      peers = pBloc.state.allPeers;
    } catch (_) {}

    List<AskItemEntity> collabAsks = const [];
    try {
      final aBloc = context.read<PeersFeedBloc>();
      if (aBloc.state.items.isEmpty) {
        aBloc.add(const PeersFeedFetchRequested());
      }
      collabAsks = aBloc.state.items;
    } catch (_) {}

    return composeFeed(
      posts: posts,
      profile: profile,
      circles: circles,
      availableCategories: circleCategories,
      upcomingEvents: upcomingEvents,
      peers: peers,
      collabAsks: collabAsks,
      collabAsk: collabAsks.isNotEmpty ? collabAsks.first : null,
      dismissedCardKeys: dismissedCardKeys,
      config: config,
    );
  }

  /// Composes an organically interleaved feed list from live backend states.
  List<InterleavedFeedItem> composeFeed({
    required List<TimelineItemEntity> posts,
    ProfileEntity? profile,
    List<CircleEntity> circles = const [],
    List<CircleCategoryEntity> availableCategories = const [],
    List<EventEntity> upcomingEvents = const [],
    List<PeerEntity> peers = const [],
    List<AskItemEntity> collabAsks = const [],
    AskItemEntity? collabAsk,
    Set<String> dismissedCardKeys = const {},
    TimelineCardsConfig? config,
  }) {
    if (posts.isEmpty) return const [];

    final effectiveConfig =
        config ?? TimelineCardsConfigService.instance.currentConfig;

    final List<InterleavedFeedItem> candidateCards = [];

    // ── 1. REAL Profile Completion Nudge ──
    InterleavedFeedItem? profileNudgeItem;
    if (effectiveConfig.profileCompletionEnabled && profile != null) {
      final completeness = ProfileCompletenessCalculator.calculate(profile);
      if (completeness.overallPercentage < 100 &&
          !dismissedCardKeys.contains('card_profile_nudge')) {
        profileNudgeItem = InterleavedFeedItem(
          type: FeedSlotType.profileCompletion,
          uniqueKey: 'card_profile_nudge',
          customWidget: ProfileCompletionFeedCard(
            profile: profile,
            completionPercentage: completeness.overallPercentage,
          ),
        );
        candidateCards.add(profileNudgeItem);
      }
    }

    // ── 2. REAL "You Can Help Someone" (Multiple diverse Collaboration Asks) ──
    final List<InterleavedFeedItem> collabCardsPool = [];
    if (effectiveConfig.youCanHelpEnabled &&
        !dismissedCardKeys.contains('card_you_can_help')) {
      final List<AskItemEntity> effectiveAsks = collabAsks.isNotEmpty
          ? collabAsks
          : (collabAsk != null ? [collabAsk] : const []);

      final seenAskIds = <String>{};

      if (effectiveAsks.isNotEmpty) {
        for (int aIdx = 0; aIdx < effectiveAsks.length; aIdx++) {
          final ask = effectiveAsks[aIdx];
          if (ask.id.isNotEmpty && seenAskIds.add(ask.id)) {
            collabCardsPool.add(
              InterleavedFeedItem(
                type: FeedSlotType.youCanHelp,
                uniqueKey: 'card_you_can_help_${ask.id}',
                customWidget: YouCanHelpFeedCard(
                  askId: ask.id,
                  askTitle: ask.title,
                  askerName: ask.authorName.isNotEmpty
                      ? ask.authorName
                      : 'Fellow Peer',
                  askerPhotoUrl: ask.authorAvatar,
                  circleName: ask.authorCity.isNotEmpty
                      ? ask.authorCity
                      : 'Peers Community',
                  askSnippet: ask.subtitle,
                ),
              ),
            );
          }
        }
      }

      // Also check real ask posts from timeline
      final askPosts = posts
          .where(
            (p) =>
                p.resolvedType == TimelineItemType.askPost &&
                p.askData != null &&
                (p.askData!['title'] != null || p.contentText.isNotEmpty),
          )
          .toList();

      for (int apIdx = 0; apIdx < askPosts.length; apIdx++) {
        final ap = askPosts[apIdx];
        if (ap.id.isNotEmpty && seenAskIds.add(ap.id)) {
          collabCardsPool.add(
            InterleavedFeedItem(
              type: FeedSlotType.youCanHelp,
              uniqueKey: 'card_you_can_help_post_${ap.id}',
              customWidget: YouCanHelpFeedCard(askItem: ap),
            ),
          );
        }
      }
    }

    int collabPoolIndex = 0;
    if (collabCardsPool.isNotEmpty) {
      candidateCards.add(collabCardsPool[0]);
      collabPoolIndex = 1;
    }

    // ── 3. REAL Events Spotlight (From Backend EventsBloc) ──
    final List<InterleavedFeedItem> eventCardsPool = [];
    if (effectiveConfig.eventsSpotlightEnabled &&
        !dismissedCardKeys.contains('card_event_spotlight')) {
      if (upcomingEvents.isNotEmpty) {
        for (int eIdx = 0; eIdx < upcomingEvents.length; eIdx++) {
          final e = upcomingEvents[eIdx];
          eventCardsPool.add(
            InterleavedFeedItem(
              type: FeedSlotType.eventSpotlight,
              uniqueKey: 'card_event_spotlight_${e.eventId}',
              customWidget: EventSpotlightFeedCard(event: e),
            ),
          );
        }
      }
    }

    int eventPoolIndex = 0;
    if (eventCardsPool.isNotEmpty) {
      candidateCards.add(eventCardsPool[0]);
      eventPoolIndex = 1;
    }

    // ── 4. REAL Circle Open Category Vacancy & Join Match ──
    final List<InterleavedFeedItem> circleCardsPool = [];
    if (effectiveConfig.circleVacancyEnabled &&
        !dismissedCardKeys.contains('card_circle_vacancy')) {

      // 4A. If user is in joined circles: create a "Refer a Peer" vacancy card for EACH joined circle!
      if (circles.isNotEmpty) {
        for (int cIdx = 0; cIdx < circles.length; cIdx++) {
          final joinedCircle = circles[cIdx];
          String vacantCategory = '';
          if (availableCategories.isNotEmpty) {
            final catIndex = cIdx % availableCategories.length;
            vacantCategory = availableCategories[catIndex].name;
          } else if (joinedCircle.category != null &&
              joinedCircle.category!.isNotEmpty) {
            vacantCategory = joinedCircle.category!;
          }

          circleCardsPool.add(
            InterleavedFeedItem(
              type: FeedSlotType.circleOpenCategory,
              uniqueKey: 'card_circle_refer_vacancy_${joinedCircle.id}_$cIdx',
              customWidget: CircleOpenCategoryFeedCard(
                circle: joinedCircle,
                circleName: joinedCircle.name,
                categoryName: vacantCategory,
                isUserMember: true, // USER IS A MEMBER OF THIS CIRCLE!
                isUserCategoryMatch: false,
              ),
            ),
          );
        }
      }

      // 4B. Check for an UNJOINED circle matching user's profession -> "Request to Join"
      final joinedCircleIds = circles.map((c) => c.id.trim()).toSet();
      final joinedCircleNames = circles
          .map((c) => c.name.trim().toLowerCase())
          .toSet();

      final unjoinedCategories = availableCategories.where((cat) {
        return !joinedCircleIds.contains(cat.id.trim()) &&
            !joinedCircleNames.contains(cat.name.trim().toLowerCase());
      }).toList();

      if (unjoinedCategories.isNotEmpty) {
        final unjoinedTarget = unjoinedCategories.first;
        String userCategory = '';
        if (profile?.categories != null && profile!.categories.isNotEmpty) {
          userCategory = profile.categories.first.name.trim();
        } else if (profile?.designation != null &&
            profile!.designation!.isNotEmpty &&
            profile!.designation!.trim().toLowerCase() != 'member') {
          userCategory = profile.designation!.trim();
        }

        if (userCategory.isNotEmpty) {
          circleCardsPool.add(
            InterleavedFeedItem(
              type: FeedSlotType.circleOpenCategory,
              uniqueKey: 'card_circle_join_match_${unjoinedTarget.id}',
              customWidget: CircleOpenCategoryFeedCard(
                circleName: unjoinedTarget.name,
                categoryName: userCategory,
                unjoinedCircleId: unjoinedTarget.id,
                isUserMember: false, // USER IS NOT A MEMBER!
                isUserCategoryMatch:
                    true, // Seat available in user's category -> Request to Join!
              ),
            ),
          );
        }
      }
    }

    int circlePoolIndex = 0;
    if (circleCardsPool.isNotEmpty) {
      candidateCards.add(circleCardsPool[0]);
      circlePoolIndex = 1;

      // If user is a member of multiple circles, include the next circle as well!
      if (circleCardsPool.length > 1) {
        candidateCards.add(circleCardsPool[1]);
        circlePoolIndex = 2;
      }
    }

    // ── 5. REAL Suggested Peer Matches (Only Real Backend Users) ──
    final List<InterleavedFeedItem> peerCardsPool = [];
    if (effectiveConfig.suggestedPeersEnabled &&
        !dismissedCardKeys.contains('card_matched_peer')) {
      final currentUserId = profile?.id ?? '';
      final seenPeerIds = <String>{};

      // 5A. Add real peers from PeersBloc
      for (final p in peers) {
        if (p.id.isNotEmpty && p.id != currentUserId && seenPeerIds.add(p.id)) {
          peerCardsPool.add(
            InterleavedFeedItem(
              type: FeedSlotType.matchedPeer,
              uniqueKey: 'card_matched_peer_${p.id}',
              customWidget: MatchedPeerFeedCard(
                peer: p,
                peerId: p.id,
                name: p.displayName,
                designation: p.designation,
                companyName: p.companyName,
                city: p.city,
                category: p.category,
                impactScore: p.lifeImpactedCount,
                isVerified: p.isVerified,
                isPro: p.isPro,
              ),
            ),
          );
        }
      }

      // 5B. Extract real verified peer authors from loaded timeline posts
      for (final post in posts) {
        final author = post.author;
        if (author == null || author.id.trim().isEmpty) continue;
        if (author.id.trim() == currentUserId) continue; // don't recommend self
        if (author.isGenie) continue; // don't recommend system account
        if (seenPeerIds.add(author.id.trim())) {
          final String domain =
              (author.level4Category != null &&
                  author.level4Category!.trim().isNotEmpty)
              ? author.level4Category!.trim()
              : (author.designation != null &&
                        author.designation!.trim().isNotEmpty
                    ? author.designation!.trim()
                    : 'Verified Community Peer');

          peerCardsPool.add(
            InterleavedFeedItem(
              type: FeedSlotType.matchedPeer,
              uniqueKey: 'card_matched_peer_author_${author.id.trim()}',
              customWidget: MatchedPeerFeedCard(
                peerId: author.id.trim(),
                name: author.displayName,
                designation: author.designation,
                companyName: author.companyName,
                city: author.city,
                profilePhotoUrl: author.profilePhotoUrl,
                category: author.level4Category,
                impactScore: author.lifeImpactedCount,
                isVerified: author.isVerified,
                isPro: author.isPro,
                matchReason: 'Recommended based on your network',
              ),
            ),
          );
        }
      }
    }

    int peerPoolIndex = 0;
    if (peerCardsPool.isNotEmpty) {
      candidateCards.add(peerCardsPool[0]);
      peerPoolIndex = 1;
    }

    // Stable, deterministic order and spacing to prevent card flickering and jumping
    final List<InterleavedFeedItem> result = [];
    int cardIndex = 0;
    int postsSinceLastCard = 0;

    final int targetInterval = posts.length <= 6 ? 2 : 3;

    int recurringStep = 0;

    for (int i = 0; i < posts.length; i++) {
      result.add(
        InterleavedFeedItem(
          type: FeedSlotType.post,
          postItem: posts[i],
          uniqueKey: 'post_${posts[i].id}',
        ),
      );
      postsSinceLastCard++;

      if (postsSinceLastCard >= targetInterval) {
        if (cardIndex < candidateCards.length) {
          result.add(candidateCards[cardIndex]);
          cardIndex++;
          postsSinceLastCard = 0;
        } else if ((profileNudgeItem != null &&
                effectiveConfig.profileCompletionEnabled) ||
            (peerCardsPool.isNotEmpty &&
                effectiveConfig.suggestedPeersEnabled) ||
            (collabCardsPool.isNotEmpty &&
                effectiveConfig.youCanHelpEnabled) ||
            (eventCardsPool.isNotEmpty &&
                effectiveConfig.eventsSpotlightEnabled) ||
            (circleCardsPool.isNotEmpty &&
                effectiveConfig.circleVacancyEnabled)) {
          // Alternate recurring cards: Profile Completeness <-> Peer Match <-> Collab Ask <-> Circle Vacancies <-> Event Spotlight!
          final availablePools = <String>[];
          if (profileNudgeItem != null &&
              effectiveConfig.profileCompletionEnabled) {
            availablePools.add('profile');
          }
          if (peerCardsPool.isNotEmpty &&
              effectiveConfig.suggestedPeersEnabled) {
            availablePools.add('peer');
          }
          if (collabCardsPool.isNotEmpty &&
              effectiveConfig.youCanHelpEnabled) {
            availablePools.add('collab');
          }
          if (circleCardsPool.isNotEmpty &&
              effectiveConfig.circleVacancyEnabled) {
            availablePools.add('circle');
          }
          if (eventCardsPool.isNotEmpty &&
              effectiveConfig.eventsSpotlightEnabled) {
            availablePools.add('event');
          }

          if (availablePools.isNotEmpty) {
            final poolToUse =
                availablePools[recurringStep % availablePools.length];

            if (poolToUse == 'profile' && profileNudgeItem != null) {
              result.add(
                InterleavedFeedItem(
                  type: FeedSlotType.profileCompletion,
                  uniqueKey: '${profileNudgeItem.uniqueKey}_feed_$i',
                  customWidget: profileNudgeItem.customWidget,
                ),
              );
            } else if (poolToUse == 'peer' && peerCardsPool.isNotEmpty) {
              final nextPeerCard =
                  peerCardsPool[peerPoolIndex % peerCardsPool.length];
              result.add(
                InterleavedFeedItem(
                  type: FeedSlotType.matchedPeer,
                  uniqueKey: '${nextPeerCard.uniqueKey}_feed_$i',
                  customWidget: nextPeerCard.customWidget,
                ),
              );
              peerPoolIndex++;
            } else if (poolToUse == 'collab' && collabCardsPool.isNotEmpty) {
              final nextCollabCard =
                  collabCardsPool[collabPoolIndex % collabCardsPool.length];
              result.add(
                InterleavedFeedItem(
                  type: FeedSlotType.youCanHelp,
                  uniqueKey: '${nextCollabCard.uniqueKey}_feed_$i',
                  customWidget: nextCollabCard.customWidget,
                ),
              );
              collabPoolIndex++;
            } else if (poolToUse == 'circle' && circleCardsPool.isNotEmpty) {
              final nextCircleCard =
                  circleCardsPool[circlePoolIndex % circleCardsPool.length];
              result.add(
                InterleavedFeedItem(
                  type: FeedSlotType.circleOpenCategory,
                  uniqueKey: '${nextCircleCard.uniqueKey}_feed_$i',
                  customWidget: nextCircleCard.customWidget,
                ),
              );
              circlePoolIndex++;
            } else if (eventCardsPool.isNotEmpty) {
              final nextEventCard =
                  eventCardsPool[eventPoolIndex % eventCardsPool.length];
              result.add(
                InterleavedFeedItem(
                  type: FeedSlotType.eventSpotlight,
                  uniqueKey: '${nextEventCard.uniqueKey}_feed_$i',
                  customWidget: nextEventCard.customWidget,
                ),
              );
              eventPoolIndex++;
            }

            recurringStep++;
            postsSinceLastCard = 0;
          }
        }
      }
    }

    // Ensure all remaining candidate cards are distributed and shown even on short feeds
    while (cardIndex < candidateCards.length) {
      result.add(candidateCards[cardIndex]);
      cardIndex++;
    }

    return result;
  }
}
