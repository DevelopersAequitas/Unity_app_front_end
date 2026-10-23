import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../p2p_meetings/presentation/widgets/scheduled/schedule_p2p_meeting_sheet.dart';
import '../bloc/near_me_bloc.dart';
import '../bloc/near_me_event.dart';
import '../bloc/near_me_state.dart';
import '../widgets/near_me_directions_sheet.dart';
import '../widgets/near_me_peer_card.dart';
import '../widgets/near_me_radius_selector.dart';
import '../widgets/peers_skeleton_loader.dart';

class NearMeScreen extends StatefulWidget {
  final bool isTab;
  const NearMeScreen({super.key, this.isTab = false});

  @override
  State<NearMeScreen> createState() => _NearMeScreenState();
}

class _NearMeScreenState extends State<NearMeScreen> {
  final Completer<GoogleMapController> _mapController =
      Completer<GoogleMapController>();
  bool _showRadiusSelector = false;
  LatLng? _lastCenteredPosition;

  // Default coordinate center (Ahmedabad / user city fallback)
  static const LatLng _defaultCenter = LatLng(23.0225, 72.5714);

  @override
  void initState() {
    super.initState();
    if (!widget.isTab) {
      final bloc = context.read<NearMeBloc>();
      if (bloc.state.status == NearMeStatus.initial) {
        bloc.add(const NearMeFetchRequested());
      }
    }
  }

  Future<void> _moveCamera(LatLng target, {double zoom = 13.0}) async {
    if (_mapController.isCompleted) {
      try {
        final controller = await _mapController.future;
        await controller.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: target, zoom: zoom),
          ),
        );
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;

    return Scaffold(
      backgroundColor: isDark ? AppColor.darkBackground : AppColor.lightSurface,
      appBar: widget.isTab
          ? null
          : AppCommonBar(
              title: 'Nearby Peers',
              showBack: true,
              showSearch: false,
              showNotifications: false,
              showProfile: false,
              onBackTap: () => Navigator.pop(context),
              actions: [
                // Eye / Filter Radius button
                IconButton(
                  icon: Icon(
                    _showRadiusSelector
                        ? Icons.visibility_rounded
                        : Icons.visibility_outlined,
                    size: 22,
                    color: _showRadiusSelector ? AppColor.primaryBlue : iconColor,
                  ),
                  tooltip: 'Toggle Radius Filter',
                  onPressed: () {
                    setState(() => _showRadiusSelector = !_showRadiusSelector);
                  },
                ),
                // Refresh button
                IconButton(
                  icon: Icon(Icons.refresh_rounded, size: 24, color: iconColor),
                  tooltip: 'Refresh Nearby',
                  onPressed: () {
                    context.read<NearMeBloc>().add(
                          const NearMeFetchRequested(refresh: true),
                        );
                  },
                ),
                const SizedBox(width: 4),
              ],
            ),
      body: BlocConsumer<NearMeBloc, NearMeState>(
        listener: (context, state) {
          if (state.userLatitude != null &&
              state.userLongitude != null &&
              state.userLatitude != 0) {
            final userPos = LatLng(state.userLatitude!, state.userLongitude!);
            if (_lastCenteredPosition == null) {
              _lastCenteredPosition = userPos;
              _moveCamera(userPos, zoom: 13.5);
            }
          }
        },
        builder: (context, state) {
          final userCenter = (state.userLatitude != null &&
                  state.userLongitude != null &&
                  state.userLatitude != 0)
              ? LatLng(state.userLatitude!, state.userLongitude!)
              : _defaultCenter;

          final markers = _buildGoogleMarkers(state, userCenter);
          final circles = _buildGoogleCircles(state, userCenter);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Half: Google Map View with Pins & Controls
              SizedBox(
                height: 270,
                child: Stack(
                  children: [
                    GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: userCenter,
                        zoom: 13.0,
                      ),
                      markers: markers,
                      circles: circles,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      mapToolbarEnabled: false,
                      onMapCreated: (controller) {
                        if (!_mapController.isCompleted) {
                          _mapController.complete(controller);
                        }
                      },
                    ),

                    // Top Right Re-center button
                    Positioned(
                      top: 14,
                      right: 14,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _moveCamera(userCenter, zoom: 14.0),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColor.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.my_location_rounded,
                                size: 20,
                                color: AppColor.primaryBlue,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Expandable Radius Selector (when eye/filter icon is active)
              AnimatedCrossFade(
                firstChild: Container(
                  color: AppColor.lightSurfaceMuted,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: NearMeRadiusSelector(
                    selectedRadius: state.selectedRadiusKm,
                    onRadiusChanged: (r) {
                      context.read<NearMeBloc>().add(NearMeRadiusChanged(r));
                    },
                  ),
                ),
                secondChild: const SizedBox.shrink(),
                crossFadeState: _showRadiusSelector
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                duration: const Duration(milliseconds: 200),
              ),

              // Section Header: Nearby Peers
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                decoration: const BoxDecoration(
                  color: AppColor.lightSurface,
                  border: Border(
                    bottom: BorderSide(color: AppColor.lightBorder, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    const Text(
                      'Nearby Peers',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColor.lightTextPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const Spacer(),
                    if (state.nearbyPeers.isNotEmpty)
                      Text(
                        '${state.nearbyPeers.length} Peers found',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColor.lightTextSecondary,
                        ),
                      ),
                  ],
                ),
              ),

              // Bottom Half: Scrollable List of Peers
              Expanded(
                child: RefreshIndicator(
                  color: AppColor.primaryBlue,
                  onRefresh: () async {
                    context.read<NearMeBloc>().add(
                          const NearMeFetchRequested(refresh: true),
                        );
                  },
                  child: state.status == NearMeStatus.loading &&
                          state.nearbyPeers.isEmpty
                      ? const PeersSkeletonLoader()
                      : state.status == NearMeStatus.failure &&
                              state.nearbyPeers.isEmpty
                          ? AppErrorView(
                              title: 'Unable to Load Nearby Peers',
                              message: state.errorMessage,
                              onRetry: () => context.read<NearMeBloc>().add(
                                    const NearMeFetchRequested(refresh: true),
                                  ),
                              screenName: 'Near Me',
                            )
                          : state.nearbyPeers.isEmpty
                              ? _buildEmptyState()
                              : NotificationListener<ScrollNotification>(
                                  onNotification: (notification) {
                                    if (notification is ScrollUpdateNotification) {
                                      if (notification.metrics.pixels >=
                                          notification.metrics.maxScrollExtent - 200) {
                                        context.read<NearMeBloc>().add(
                                              const NearMeLoadMoreRequested(),
                                            );
                                      }
                                    }
                                    return false;
                                  },
                                  child: ListView.builder(
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    itemCount: state.nearbyPeers.length +
                                        (state.isLoadingMore ? 1 : 0),
                                    itemBuilder: (context, index) {
                                      if (index >= state.nearbyPeers.length) {
                                        return const Padding(
                                          padding: EdgeInsets.symmetric(vertical: 20),
                                          child: Center(
                                            child: SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AppColor.primaryBlue,
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                      final peer = state.nearbyPeers[index];
                                      return NearMePeerCard(
                                        key: ValueKey(
                                            '${peer.id}_${peer.isFollowing}_${peer.isBookmarked}_${peer.connectionStatus}'),
                                        peer: peer,
                                        onConnect: () {
                                          context.read<NearMeBloc>().add(
                                                NearMeConnectRequested(peer.id),
                                              );
                                        },
                                        onFollow: () {
                                          context.read<NearMeBloc>().add(
                                                NearMeFollowToggled(
                                                  peerId: peer.id,
                                                  isCurrentlyFollowing:
                                                      peer.isFollowing,
                                                ),
                                              );
                                        },
                                        onScheduleP2P: () {
                                          ScheduleP2pMeetingSheet.show(
                                            context,
                                            initialPeer: peer,
                                            onSuccess: () {
                                              AppSnackBar.showSuccess(
                                                context,
                                                'Meeting invitation sent successfully',
                                              );
                                            },
                                          );
                                        },
                                        onBookmark: () {
                                          context.read<NearMeBloc>().add(
                                                NearMeBookmarkToggled(
                                                  peerId: peer.id,
                                                  isCurrentlyBookmarked:
                                                      peer.isBookmarked,
                                                ),
                                              );
                                        },
                                        onMessage: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.directChat,
                                            arguments: {
                                              'peer_id': peer.id,
                                              'peer_name': peer.displayName,
                                              'peer_avatar': peer.profilePhotoUrl,
                                            },
                                          );
                                        },
                                        onTap: () {
                                          // Move camera to peer on map
                                          final pLat = peer.latitude != 0
                                              ? peer.latitude
                                              : userCenter.latitude;
                                          final pLng = peer.longitude != 0
                                              ? peer.longitude
                                              : userCenter.longitude;
                                          _moveCamera(LatLng(pLat, pLng), zoom: 15.0);

                                          NearMeDirectionsSheet.show(
                                            context,
                                            peer: peer,
                                            userLatitude: state.userLatitude,
                                            userLongitude: state.userLongitude,
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Set<Marker> _buildGoogleMarkers(NearMeState state, LatLng center) {
    final markers = <Marker>{};

    // Current User Marker
    markers.add(
      Marker(
        markerId: const MarkerId('current_user'),
        position: center,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRose),
        infoWindow: const InfoWindow(title: 'You (Current Location)'),
      ),
    );

    // Nearby Peers Markers
    for (int i = 0; i < state.nearbyPeers.length; i++) {
      final peer = state.nearbyPeers[i];
      LatLng point;

      if (peer.latitude != 0 && peer.longitude != 0) {
        point = LatLng(peer.latitude, peer.longitude);
      } else {
        // Disperse within distance
        final angle = (i * 2.39996) + (i * 0.4);
        final dist = 0.015 + ((i % 5) * 0.018);
        point = LatLng(
          center.latitude + (dist * math.cos(angle)),
          center.longitude + (dist * math.sin(angle)),
        );
      }

      markers.add(
        Marker(
          markerId: MarkerId(peer.id),
          position: point,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: InfoWindow(
            title: peer.displayName,
            snippet: peer.companyName != null && peer.companyName!.isNotEmpty
                ? '${peer.companyName} • ${peer.distanceKm.toStringAsFixed(1)} km'
                : '${peer.distanceKm.toStringAsFixed(1)} km away',
            onTap: () {
              NearMeDirectionsSheet.show(
                context,
                peer: peer,
                userLatitude: state.userLatitude,
                userLongitude: state.userLongitude,
              );
            },
          ),
          onTap: () {
            NearMeDirectionsSheet.show(
              context,
              peer: peer,
              userLatitude: state.userLatitude,
              userLongitude: state.userLongitude,
            );
          },
        ),
      );
    }

    return markers;
  }

  Set<Circle> _buildGoogleCircles(NearMeState state, LatLng center) {
    final circles = <Circle>{};
    final radiusKm = state.selectedRadiusKm ?? 50;
    final radiusMeters = (radiusKm * 1000).toDouble();

    circles.add(
      Circle(
        circleId: const CircleId('search_radius'),
        center: center,
        radius: radiusMeters,
        fillColor: AppColor.primaryBlue.withValues(alpha: 0.08),
        strokeColor: AppColor.primaryBlue.withValues(alpha: 0.35),
        strokeWidth: 2,
      ),
    );

    return circles;
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
        alignment: Alignment.center,
        child: const Column(
          children: [
            Icon(
              Icons.location_off_outlined,
              size: 48,
              color: AppColor.lightTextDisabled,
            ),
            SizedBox(height: 12),
            Text(
              'No peers found nearby',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColor.lightTextPrimary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Try increasing the search radius to discover more peers.',
              style: TextStyle(
                fontSize: 13,
                color: AppColor.lightTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
