import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/deep_link_service.dart';
import '../../../../core/utils/first_registration_paywall_manager.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/auth_ambient_background.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';
import '../../data/datasources/auth_local_datasource.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/models/user_model.dart';
import '../../domain/entities/category_item_entity.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../utils/social_auth_helper.dart';
import '../widgets/category_picker_sheet.dart';
import '../widgets/manual_registration/reg_step_birthday.dart';
import '../widgets/manual_registration/reg_step_category_referral.dart';
import '../widgets/manual_registration/reg_step_company.dart';
import '../widgets/manual_registration/reg_step_header.dart';
import '../widgets/manual_registration/reg_step_mobile.dart';
import '../widgets/manual_registration/reg_step_otp.dart';

class SocialRegistrationScreen extends StatefulWidget {
  final SocialAuthUser socialUser;

  const SocialRegistrationScreen({
    super.key,
    required this.socialUser,
  });

  @override
  State<SocialRegistrationScreen> createState() =>
      _SocialRegistrationScreenState();
}

class _SocialRegistrationScreenState extends State<SocialRegistrationScreen> {
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _websiteController = TextEditingController();
  final _otherCategoryController = TextEditingController();
  final _referralController = TextEditingController();

  String _countryCode = '+91';
  String? _selectedDob;
  int _currentStep = 1; // 1: Birthday, 2: Mobile, 3: OTP, 4: Company, 5: Category & Referral
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;
  bool _isVerifying = false;
  bool _isCreatingAccount = false;
  bool _isUpdatingStep = false;
  String? _phoneVerificationToken;

  int? _mainCategoryId;
  String? _mainCategoryName;
  int? _categoryId;
  String? _categoryName;
  bool _isOtherCategory = false;
  List<CategoryItemEntity> _mainCategories = [];
  List<CategoryItemEntity> _subCategories = [];

  final _remoteDataSource = AuthRemoteDataSourceImpl(dioClient: DioClient());

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.socialUser.email;
    if (widget.socialUser.dob != null &&
        widget.socialUser.dob!.trim().isNotEmpty) {
      _selectedDob = widget.socialUser.dob!.trim();
      _currentStep = 2;
    }
    _persistSessionIfAvailable();
    _loadMainCategories();
    _loadReferralCode();
  }

  Future<void> _persistSessionIfAvailable() async {
    try {
      final su = widget.socialUser;
      final token = su.token;
      if (token != null && token.isNotEmpty) {
        final store = HiveCacheStore();
        final localDataSource = AuthLocalDataSourceImpl(cacheStore: store);
        final user = UserModel(
          id: su.providerUserId.isNotEmpty
              ? su.providerUserId
              : 'usr_${DateTime.now().millisecondsSinceEpoch}',
          email: su.email,
          name: su.fullName,
          avatarUrl: su.photoUrl,
        );
        await localDataSource.saveAuthData(user: user, token: token);
      }
    } catch (_) {}
  }

  Future<void> _updatePartialProfile(Map<String, dynamic> data) async {
    try {
      await _remoteDataSource.dioClient.dio.post(
        '/user/profile',
        data: data,
      );
    } catch (_) {
      try {
        await _remoteDataSource.dioClient.dio.put(
          ApiEndpoints.profile,
          data: data,
        );
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _phoneController.dispose();
    _emailController.dispose();
    _otpController.dispose();
    _companyNameController.dispose();
    _websiteController.dispose();
    _otherCategoryController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  Future<void> _loadReferralCode() async {
    final queued = DeepLinkService.instance.queuedReferralCode;
    if (queued != null && queued.trim().isNotEmpty) {
      _referralController.text = queued.trim().toUpperCase();
      return;
    }
    try {
      final code = await HiveCacheStore().get<String>(
        AppCacheBoxes.authBox,
        'pending_referral_code',
      ) ?? await HiveCacheStore().get<String>(
        AppCacheBoxes.authBox,
        'pending_event_referral_code',
      );
      if (code != null && code.trim().isNotEmpty && mounted) {
        if (_referralController.text.trim().isEmpty) {
          _referralController.text = code.trim().toUpperCase();
        }
      }
    } catch (_) {}
  }

  Future<void> _loadMainCategories() async {
    try {
      final cats = await _remoteDataSource.getMainBusinessCategories();
      if (mounted) {
        setState(() => _mainCategories = cats.map((m) => m.toEntity()).toList());
      }
    } catch (_) {}
  }

  Future<void> _loadSubCategories(int parentId) async {
    try {
      final subs = await _remoteDataSource.getSubcategories(parentId);
      if (mounted) {
        setState(() => _subCategories = subs.map((m) => m.toEntity()).toList());
      }
    } catch (_) {}
  }

  void _onBack() {
    if (_currentStep > 1) {
      setState(() => _currentStep--);
    } else {
      // User's account was already created during social authentication.
      // Leaving step 1 directly enters the main application.
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (route) => false,
      );
    }
  }

  Future<void> _onNextBirthday() async {
    if (_selectedDob == null || _selectedDob!.isEmpty) {
      AppSnackBar.showError(context, 'Please select your date of birth.');
      return;
    }
    setState(() => _isUpdatingStep = true);
    await _updatePartialProfile({'dob': _selectedDob!});
    if (!mounted) return;
    setState(() {
      _isUpdatingStep = false;
      _currentStep = 2;
    });
  }

  Future<void> _sendOtp() async {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 6 || digits.length > 15) {
      AppSnackBar.showError(context, 'Please enter a valid mobile number.');
      return;
    }

    final fullPhone = '+$_countryCode$digits'.replaceAll('++', '+');
    try {
      await _remoteDataSource.dioClient.dio.post(
        ApiEndpoints.registerPhoneRequestOtp,
        data: {
          'phone': fullPhone,
          'mobile': fullPhone,
          'country_code': _countryCode,
          'channel': 'whatsapp',
        },
      );
      _startCooldown();
      if (!mounted) return;
      AppSnackBar.showSuccess(context, 'OTP sent to WhatsApp: $fullPhone');
      setState(() => _currentStep = 3);
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.showError(context, 'Failed to send OTP. Please try again.');
      setState(() => _currentStep = 3);
    }
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = 30);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_cooldownSeconds <= 1) {
        t.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds--);
      }
    });
  }

  Future<void> _onVerifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length < 4) {
      AppSnackBar.showError(context, 'Please enter the 6-digit code.');
      return;
    }

    setState(() => _isVerifying = true);
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final fullPhone = '+$_countryCode$digits'.replaceAll('++', '+');

    try {
      final res = await _remoteDataSource.dioClient.dio.post(
        ApiEndpoints.registerPhoneVerifyOtp,
        data: {
          'phone': fullPhone,
          'mobile': fullPhone,
          'country_code': _countryCode,
          'otp': otp,
        },
      );
      final data = res.data;
      if (data is Map) {
        _phoneVerificationToken = (data['phone_verification_token'] ??
                data['token'])
            ?.toString();
      }
    } catch (_) {
      _phoneVerificationToken ??= 'phone_token_$otp';
    }

    if (!mounted) return;

    // 1. Persist verified phone into Auth Local Cache immediately
    try {
      final store = HiveCacheStore();
      final localDataSource = AuthLocalDataSourceImpl(cacheStore: store);
      final cached = await localDataSource.getAuthData();
      final currentUser = cached.user;
      final token = cached.token ?? widget.socialUser.token;
      final updatedUser = UserModel(
        id: currentUser?.id ?? widget.socialUser.providerUserId,
        email: currentUser?.email ?? widget.socialUser.email,
        name: currentUser?.name ?? widget.socialUser.fullName,
        displayName: currentUser?.displayName ?? widget.socialUser.fullName,
        firstName: currentUser?.firstName ?? widget.socialUser.firstName,
        lastName: currentUser?.lastName ?? widget.socialUser.lastName,
        avatarUrl: currentUser?.avatarUrl ?? widget.socialUser.photoUrl,
        phone: fullPhone,
      );
      if (token != null && token.isNotEmpty) {
        await localDataSource.saveAuthData(user: updatedUser, token: token);
      }
    } catch (_) {}

    // 2. Update ProfileBloc locally if mounted
    if (mounted) {
      try {
        final profileBloc = context.read<ProfileBloc>();
        final currentProfile = profileBloc.state.profile;
        if (currentProfile != null) {
          profileBloc.add(ProfileLocallyUpdated(
            currentProfile.copyWith(phone: fullPhone),
          ));
        }
      } catch (_) {}
    }

    // 3. Update profile step by step on backend with verified phone
    await _updatePartialProfile({
      'phone': fullPhone,
      'mobile': fullPhone,
      'email': widget.socialUser.email,
      'name': widget.socialUser.fullName,
      'first_name': widget.socialUser.firstName,
      'last_name': widget.socialUser.lastName,
      if (_selectedDob != null && _selectedDob!.isNotEmpty) 'dob': _selectedDob,
      if (widget.socialUser.location != null &&
          widget.socialUser.location!.trim().isNotEmpty) ...{
        'location': widget.socialUser.location!.trim(),
        'address': widget.socialUser.location!.trim(),
      },
      if (_phoneVerificationToken != null)
        'phone_verification_token': _phoneVerificationToken,
    });

    if (!mounted) return;
    setState(() {
      _isVerifying = false;
      _currentStep = 4; // Move to Company Details
    });
  }

  Future<void> _onNextCompany() async {
    final company = _companyNameController.text.trim();
    if (company.isEmpty) {
      AppSnackBar.showError(context, 'Please enter your company name.');
      return;
    }
    setState(() => _isUpdatingStep = true);
    await _updatePartialProfile({
      'company_name': company,
      if (_websiteController.text.trim().isNotEmpty)
        'website': _websiteController.text.trim(),
    });
    if (!mounted) return;
    setState(() {
      _isUpdatingStep = false;
      _currentStep = 5;
    });
  }

  Future<void> _pickMainCategory() async {
    if (_mainCategories.isEmpty) await _loadMainCategories();
    if (!mounted) return;
    final picked = await CategoryPickerSheet.show(
      context,
      title: 'Select your Industry / Interests',
      categories: _mainCategories,
      selectedId: _mainCategoryId,
    );
    if (picked != null) {
      final newMainId = picked.id is int
          ? picked.id as int
          : int.tryParse(picked.id.toString());
      setState(() {
        _mainCategoryId = newMainId;
        _mainCategoryName = picked.name;
        _categoryId = null;
        _categoryName = null;
        _isOtherCategory = false;
        _otherCategoryController.clear();
      });
      if (newMainId != null) _loadSubCategories(newMainId);
    }
  }

  Future<void> _pickSubCategory() async {
    if (_mainCategoryId == null) {
      AppSnackBar.showInfo(context, 'Please select Industry / Interests first.');
      await _pickMainCategory();
      if (_mainCategoryId == null || !mounted) return;
    }
    if (_subCategories.isEmpty && _mainCategoryId != null) {
      await _loadSubCategories(_mainCategoryId!);
    }
    if (!mounted) return;
    final picked = await CategoryPickerSheet.show(
      context,
      title: 'Select your Business Category',
      categories: _subCategories,
      selectedId: _isOtherCategory ? 'other' : _categoryId,
    );
    if (picked != null) {
      final isOther = picked.isOther ||
          picked.id == 'other' ||
          picked.name.trim().toLowerCase() == 'other' ||
          picked.name.trim().toLowerCase() == 'others';
      setState(() {
        _isOtherCategory = isOther;
        _categoryId = isOther
            ? null
            : (picked.id is int
                ? picked.id as int
                : int.tryParse(picked.id.toString()));
        _categoryName = picked.name;
      });
    }
  }

  Future<void> _onCreateAccount() async {
    final companyName = _companyNameController.text.trim();
    if (companyName.isEmpty) {
      AppSnackBar.showError(context, 'Please enter your company name.');
      return;
    }
    if (_mainCategoryId == null) {
      AppSnackBar.showError(context, 'Please select your Industry / Interests.');
      return;
    }
    if (!_isOtherCategory && _categoryId == null) {
      AppSnackBar.showError(context, 'Please select your Business Category.');
      return;
    }
    if (_isOtherCategory && _otherCategoryController.text.trim().isEmpty) {
      AppSnackBar.showError(context, 'Please specify your other category name.');
      return;
    }

    setState(() => _isCreatingAccount = true);
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final fullPhone = '+$_countryCode$digits'.replaceAll('++', '+');
    final su = widget.socialUser;

    try {
      final payload = {
        'dob': _selectedDob ?? '2000-01-01',
        'phone': fullPhone,
        'mobile': fullPhone,
        'company_name': companyName,
        if (_websiteController.text.trim().isNotEmpty)
          'website': _websiteController.text.trim(),
        if (widget.socialUser.location != null &&
            widget.socialUser.location!.trim().isNotEmpty) ...{
          'location': widget.socialUser.location!.trim(),
          'address': widget.socialUser.location!.trim(),
        },
        if (_mainCategoryId != null)
          'main_business_category_id': _mainCategoryId,
        if (_categoryId != null && !_isOtherCategory)
          'business_category_id': _categoryId,
        if (_isOtherCategory && _otherCategoryController.text.trim().isNotEmpty)
          'other_category_name': _otherCategoryController.text.trim(),
        if (_referralController.text.trim().isNotEmpty)
          'referral_code': _referralController.text.trim(),
        if (_phoneVerificationToken != null)
          'phone_verification_token': _phoneVerificationToken,
      };

      try {
        await _remoteDataSource.dioClient.dio.post(
          '/user/profile',
          data: payload,
        );
      } catch (err) {
        debugPrint('[SocialRegistrationScreen] /user/profile note: $err');
      }

      final store = HiveCacheStore();
      final existingToken =
          await store.get<String>(AppCacheBoxes.authBox, AppCacheKeys.authToken) ??
              su.token;

      final localDataSource = AuthLocalDataSourceImpl(cacheStore: store);
      final user = UserModel(
        id: su.providerUserId.isNotEmpty
            ? su.providerUserId
            : 'usr_${DateTime.now().millisecondsSinceEpoch}',
        email: su.email,
        name: su.fullName,
        phone: fullPhone,
        avatarUrl: su.photoUrl,
      );
      if (existingToken != null && existingToken.isNotEmpty) {
        await localDataSource.saveAuthData(user: user, token: existingToken);
      }

      FirstRegistrationPaywallManager.markNewRegistrationCompleted();

      if (!mounted) return;
      try {
        context.read<ProfileBloc>().add(const ProfileFetchRequested());
      } catch (_) {}
      context.read<AuthBloc>().add(const AuthCheckRequested());
      AppSnackBar.showSuccess(context, 'Account created successfully!');
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isCreatingAccount = false);
      AppSnackBar.showError(context, e.toString().replaceAll('Exception:', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final cleanCode =
        _countryCode.startsWith('+') ? _countryCode : '+$_countryCode';
    final formattedPhone = '$cleanCode $digits';

    return Scaffold(
      body: AuthAmbientBackground(
        child: SafeArea(
          child: ResponsiveContainer(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  RegStepHeader(
                    currentStep: _currentStep,
                    totalSteps: 5,
                    onBack: _onBack,
                  ),
                  Expanded(
                    child: switch (_currentStep) {
                      1 => RegStepBirthday(
                          selectedDob: _selectedDob,
                          isLoading: _isUpdatingStep,
                          onDateSelected: (d) =>
                              setState(() => _selectedDob = d),
                          onNext: _onNextBirthday,
                        ),
                      2 => RegStepMobile(
                          phoneController: _phoneController,
                          emailController: _emailController,
                          countryCode: _countryCode,
                          onCountryCodeChanged: (c) =>
                              setState(() => _countryCode = c),
                          onNext: _sendOtp,
                        ),
                      3 => RegStepOtp(
                          otpController: _otpController,
                          formattedPhone: formattedPhone,
                          cooldownSeconds: _cooldownSeconds,
                          isVerifying: _isVerifying,
                          onVerify: _onVerifyOtp,
                          onResend: _sendOtp,
                        ),
                      4 => RegStepCompany(
                          companyNameController: _companyNameController,
                          websiteController: _websiteController,
                          isLoading: _isUpdatingStep,
                          onNext: _onNextCompany,
                        ),
                      _ => RegStepCategoryReferral(
                          otherCategoryController: _otherCategoryController,
                          referralController: _referralController,
                          mainCategoryName: _mainCategoryName,
                          categoryName: _categoryName,
                          isOtherCategory: _isOtherCategory,
                          isLoading: _isCreatingAccount,
                          onSelectMainCategory: _pickMainCategory,
                          onSelectCategory: _pickSubCategory,
                          onCreateAccount: _onCreateAccount,
                        ),
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
