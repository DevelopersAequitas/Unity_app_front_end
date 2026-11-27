import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/app_update_service.dart';
import '../../../../core/services/deep_link_service.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../maintenance/services/maintenance_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_update_dialog.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/splash_content.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _animController;
  Timer? _navigationTimer;
  bool _isNavigated = false;
  bool _animationFinished = false;

  AppUpdateResult? _updateResult;
  bool _isCheckingUpdate = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<AuthBloc>().add(const AuthCheckRequested());

    // Asynchronously perform version update check on launch
    _checkAppVersion();

    // Single playthrough animation with reliable completion listener
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _animationFinished = true;
          _handleNextStep();
        }
      });

    _animController.forward();

    // Safety fallback timer ensuring screen advances even if animation finishes late
    _navigationTimer = Timer(const Duration(milliseconds: 2600), () {
      _animationFinished = true;
      _handleNextStep();
    });
  }

  Future<void> _checkAppVersion() async {
    try {
      final result = await AppUpdateService.instance.checkUpdate();
      _updateResult = result;
    } catch (_) {
      _updateResult = null;
    } finally {
      _isCheckingUpdate = false;
      if (mounted && _animationFinished) {
        _handleNextStep();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      // Re-verify if force update is still active upon returning
      _checkAppVersion();
    }
  }

  void _handleNextStep() {
    if (!mounted || _isNavigated) return;

    // If update check is still in progress, wait briefly
    if (_isCheckingUpdate) return;

    // If animation has not completed, wait
    if (!_animationFinished) return;

    // If auth state is still resolving, wait for AuthBloc
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthInitial || authState is AuthLoading) return;

    final update = _updateResult;

    // 0. Active Maintenance -> Intercept and display non-dismissible maintenance screen
    if (MaintenanceService.instance.isMaintenanceActive) {
      _navigationTimer?.cancel();
      _isNavigated = true;
      Navigator.of(context).pushReplacementNamed(AppRoutes.maintenance);
      return;
    }

    // 1. Mandatory Force Update -> Intercept and block access (skip in debug mode for development)
    if (!kDebugMode && update != null && update.isForceUpdate) {
      _navigationTimer?.cancel();
      AppUpdateDialog.show(context, result: update);
      return;
    }

    // 2. Optional Update -> Show dismissible prompt with "Later" option (skip during deep-link / push entry)
    final suppressStartupPopups =
        DeepLinkService.instance.shouldSuppressStartupPopups ||
        PushNotificationService.instance.hasPendingNotification;
    if (update != null && update.isOptionalUpdate && !suppressStartupPopups) {
      _navigationTimer?.cancel();
      _isNavigated = true;
      AppUpdateDialog.show(
        context,
        result: update,
        onDismiss: () => _performNavigation(),
      );
      return;
    }

    // 3. Up to date or network check bypassed -> proceed to App
    _performNavigation();
  }

  void _performNavigation() {
    if (!mounted) return;
    _isNavigated = true;
    _navigationTimer?.cancel();

    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } else if (authState is AuthUnauthenticated && authState.wasSessionExpired) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.login,
        arguments: {'message': 'Session expired. Please log in again.'},
      );
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
    }
  }

  void _onAnimationLoaded(LottieComposition composition) {
    if (mounted) {
      _animController.duration = composition.duration;
      if (!_animController.isAnimating && !_animController.isCompleted) {
        _animController.forward();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _navigationTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated || state is AuthUnauthenticated) {
          if (_animationFinished && !_isCheckingUpdate) {
            _handleNextStep();
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColor.lightBackground,
        body: ResponsiveContainer(
          child: SplashContent(
            animController: _animController,
            onLoaded: _onAnimationLoaded,
          ),
        ),
      ),
    );
  }
}
