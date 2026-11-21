import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:unity_app/features/auth/domain/entities/register_params.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/utils/app_error_handler.dart';
import '../../domain/usecases/clear_registration_draft_usecase.dart';
import '../../domain/usecases/get_main_categories_usecase.dart';
import '../../domain/usecases/get_registration_draft_usecase.dart';
import '../../domain/usecases/get_subcategories_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/save_registration_draft_usecase.dart';
import '../../domain/usecases/validate_referral_code_usecase.dart';
import 'register_event.dart';
import 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final RegisterUseCase registerUseCase;
  final GetMainCategoriesUseCase getMainCategoriesUseCase;
  final GetSubcategoriesUseCase getSubcategoriesUseCase;
  final SaveRegistrationDraftUseCase saveRegistrationDraftUseCase;
  final GetRegistrationDraftUseCase getRegistrationDraftUseCase;
  final ClearRegistrationDraftUseCase? clearRegistrationDraftUseCase;
  final ValidateReferralCodeUseCase? validateReferralCodeUseCase;

  RegisterBloc({
    required this.registerUseCase,
    required this.getMainCategoriesUseCase,
    required this.getSubcategoriesUseCase,
    required this.saveRegistrationDraftUseCase,
    required this.getRegistrationDraftUseCase,
    this.clearRegistrationDraftUseCase,
    this.validateReferralCodeUseCase,
  }) : super(const RegisterState()) {
    on<RegisterDraftLoadRequested>(_onDraftLoadRequested);
    on<RegisterDraftSaveRequested>(_onDraftSaveRequested);
    on<RegisterMainCategoriesRequested>(_onMainCategoriesRequested);
    on<RegisterSubcategoriesRequested>(_onSubcategoriesRequested);
    on<RegisterReferralCodeValidationRequested>(_onReferralValidationRequested);
    on<RegisterReferralCodeCleared>(_onReferralCodeCleared);
    on<RegisterStep1Submitted>(_onStep1Submitted);
    on<RegisterStep2Submitted>(_onStep2Submitted);
    on<RegisterLinkedInSubmitted>(_onLinkedInSubmitted);
    on<RegisterStepChanged>((event, emit) {
      emit(state.copyWith(currentStep: event.step, status: RegisterStatus.stepReady));
    });
    on<RegisterPreviousStepRequested>(_onPreviousStepRequested);
    on<RegisterResetState>(_onResetState);
  }

  bool _isLocalFile(String? p) {
    if (p == null || p.trim().isEmpty) return false;
    final path = p.trim();
    if (path.startsWith('http://') || path.startsWith('https://')) return false;
    return path.startsWith('/') ||
        path.startsWith('file:') ||
        path.contains(RegExp(r'^[A-Za-z]:[\\/]')) ||
        path.contains('/cache/') ||
        path.contains('/data/') ||
        path.contains(r'\cache\') ||
        path.contains(r'\data\') ||
        path.endsWith('.jpg') ||
        path.endsWith('.png') ||
        path.endsWith('.jpeg') ||
        path.endsWith('.webp');
  }

  Future<void> _cleanPersistentDraftPhoto() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final draftDir = Directory('${appDir.path}/registration_draft');
      if (draftDir.existsSync()) {
        await draftDir.delete(recursive: true);
      }
    } catch (_) {}
  }

  Future<void> _onDraftLoadRequested(
    RegisterDraftLoadRequested event,
    Emitter<RegisterState> emit,
  ) async {
    try {
      var draft = await getRegistrationDraftUseCase();
      if (draft != null) {
        if (draft.profilePhotoId != null && draft.profilePhotoId!.isNotEmpty) {
          final photo = draft.profilePhotoId!;
          if (_isLocalFile(photo)) {
            final localFile = File(photo.replaceFirst('file://', ''));
            if (!localFile.existsSync()) {
              draft = draft.copyWith(profilePhotoId: null);
              try {
                await saveRegistrationDraftUseCase(draft);
              } catch (_) {}
            }
          }
        }
        emit(state.copyWith(params: draft, status: RegisterStatus.draftLoaded));
        if (draft.referralCode != null && draft.referralCode!.trim().isNotEmpty) {
          add(RegisterReferralCodeValidationRequested(draft.referralCode!));
        }
      }
    } catch (_) {}
  }

  Future<void> _onDraftSaveRequested(
    RegisterDraftSaveRequested event,
    Emitter<RegisterState> emit,
  ) async {
    try {
      final updated = event.params;
      await saveRegistrationDraftUseCase(updated);
      emit(state.copyWith(params: updated));
    } catch (_) {}
  }

  Future<void> _onMainCategoriesRequested(
    RegisterMainCategoriesRequested event,
    Emitter<RegisterState> emit,
  ) async {
    emit(state.copyWith(isCategoriesLoading: true));
    try {
      final list = await getMainCategoriesUseCase();
      emit(state.copyWith(mainCategories: list, isCategoriesLoading: false));
    } catch (_) {
      emit(state.copyWith(isCategoriesLoading: false));
    }
  }

  Future<void> _onSubcategoriesRequested(
    RegisterSubcategoriesRequested event,
    Emitter<RegisterState> emit,
  ) async {
    emit(state.copyWith(isCategoriesLoading: true));
    try {
      final list = await getSubcategoriesUseCase(event.parentId);
      emit(state.copyWith(subCategories: list, isCategoriesLoading: false));
    } catch (_) {
      emit(state.copyWith(isCategoriesLoading: false));
    }
  }

  Future<void> _onReferralValidationRequested(
    RegisterReferralCodeValidationRequested event,
    Emitter<RegisterState> emit,
  ) async {
    final code = event.code.trim().toUpperCase();
    if (code.isEmpty) {
      emit(
        state.copyWith(
          isReferralValidating: false,
          clearReferralValidation: true,
          clearReferralValidationMessage: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isReferralValidating: true,
        clearReferralValidation: true,
        referralValidationMessage: null,
      ),
    );

    try {
      if (validateReferralCodeUseCase != null) {
        final result = await validateReferralCodeUseCase!(code);
        emit(
          state.copyWith(
            isReferralValidating: false,
            referralValidation: result,
            referralValidationMessage: result.valid
                ? 'Referral code verified: ${result.displayName}'
                : 'Invalid referral code',
          ),
        );
      } else {
        emit(state.copyWith(isReferralValidating: false));
      }
    } catch (_) {
      emit(
        state.copyWith(
          isReferralValidating: false,
          referralValidationMessage: 'Could not verify referral code',
        ),
      );
    }
  }

  void _onReferralCodeCleared(
    RegisterReferralCodeCleared event,
    Emitter<RegisterState> emit,
  ) {
    emit(
      state.copyWith(
        clearReferralValidation: true,
        clearReferralValidationMessage: true,
      ),
    );
  }

  Future<void> _onStep1Submitted(
    RegisterStep1Submitted event,
    Emitter<RegisterState> emit,
  ) async {
    if (event.firstName.trim().isEmpty) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please enter your first name.',
        ),
      );
      return;
    }
    if (event.lastName.trim().isEmpty) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please enter your last name.',
        ),
      );
      return;
    }
    final email = event.email.trim();
    if (email.isEmpty || !email.contains('@')) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please enter a valid email address.',
        ),
      );
      return;
    }
    final cleanPhone = event.phone.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.isEmpty || cleanPhone.length < 5) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please enter a valid phone number.',
        ),
      );
      return;
    }
    final dob = event.dob.trim();
    if (dob.isEmpty) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please select your date of birth.',
        ),
      );
      return;
    }
    final city = event.city.trim();
    if (city.isEmpty) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please select your city.',
        ),
      );
      return;
    }
    final photo = event.profilePhotoId?.trim() ?? '';
    final isLinkedInFlow = (event.linkedInCode != null && event.linkedInCode!.isNotEmpty) ||
        (event.linkedInToken != null && event.linkedInToken!.isNotEmpty) ||
        (state.params.linkedInCode != null && state.params.linkedInCode!.isNotEmpty) ||
        (state.params.linkedInToken != null && state.params.linkedInToken!.isNotEmpty);

    if (photo.isEmpty && !isLinkedInFlow) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please upload your profile photo.',
        ),
      );
      return;
    }

    if (_isLocalFile(photo)) {
      final localFile = File(photo.replaceFirst('file://', ''));
      if (!localFile.existsSync()) {
        final cleared = state.params.copyWith(profilePhotoId: null);
        try {
          saveRegistrationDraftUseCase(cleared);
        } catch (_) {}
        emit(
          state.copyWith(
            status: RegisterStatus.error,
            params: cleared,
            errorMessage:
                'Selected profile photo was cleared by device. Please choose your photo again.',
          ),
        );
        return;
      }
    }

    var updated = state.params.copyWith(
      firstName: event.firstName.trim(),
      lastName: event.lastName.trim(),
      email: email,
      phone: cleanPhone,
      countryCode: event.countryCode,
      dob: dob,
      cityId: event.cityId,
      city: city,
      profilePhotoId: photo.isNotEmpty ? photo : state.params.profilePhotoId,
      linkedInCode: event.linkedInCode ?? state.params.linkedInCode,
      linkedInToken: event.linkedInToken ?? state.params.linkedInToken,
      linkedInRedirectUri: event.linkedInRedirectUri ?? state.params.linkedInRedirectUri,
      referralCode: (event.referralCode?.trim().isNotEmpty ?? false)
          ? event.referralCode!.trim()
          : state.params.referralCode,
    );

    if (event.registerImmediately) {
      final token = event.phoneVerificationToken?.trim() ?? '';
      if (token.isEmpty) {
        // Phone must be verified (WhatsApp OTP) before the account is created.
        emit(
          state.copyWith(
            status: RegisterStatus.phoneVerificationRequired,
            params: updated,
            errorMessage: null,
          ),
        );
        return;
      }
      updated = updated.copyWith(phoneVerificationToken: token);
      // Single-step signup: create the account now. Business details
      // (company, category, address…) are collected later inside the app.
      emit(
        state.copyWith(
          status: RegisterStatus.submitting,
          params: updated,
          errorMessage: null,
        ),
      );
      try {
        AppEnvironment.adjustEnvironmentForIdentifier(
          updated.email,
          phone: updated.phone,
        );
        final result = await registerUseCase(updated);
        AppEnvironment.adjustEnvironmentForIdentifier(
          result.user.email.isNotEmpty ? result.user.email : updated.email,
          phone: result.user.phone ?? updated.phone,
        );
        await clearRegistrationDraftUseCase?.call();
      await _cleanPersistentDraftPhoto();
        await _cleanPersistentDraftPhoto();
        emit(
          state.copyWith(
            status: RegisterStatus.success,
            successMessage: 'Registration successful.',
            user: result.user,
            token: result.token,
          ),
        );
      } catch (e, stackTrace) {
        final friendlyMsg = AppErrorHandler.toUserFriendlyMessage(e, stackTrace);
        emit(
          state.copyWith(
            status: RegisterStatus.error,
            errorMessage: friendlyMsg,
          ),
        );
      }
      return;
    }

    saveRegistrationDraftUseCase(updated);
    emit(
      state.copyWith(
        currentStep: 2,
        params: updated,
        status: RegisterStatus.stepReady,
        errorMessage: null,
      ),
    );
  }

  Future<void> _onStep2Submitted(
    RegisterStep2Submitted event,
    Emitter<RegisterState> emit,
  ) async {
    if (event.companyName.trim().isEmpty) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please enter your company name.',
        ),
      );
      return;
    }
    if (event.mainCategoryId == null) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please select a main business category.',
        ),
      );
      return;
    }
    if (!event.isOtherCategory && event.categoryId == null) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please select a business category or Other.',
        ),
      );
      return;
    }
    if (event.isOtherCategory &&
        (event.otherCategoryName == null ||
            event.otherCategoryName!.trim().isEmpty)) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please enter your custom category name.',
        ),
      );
      return;
    }
    if (event.companyAddress.trim().isEmpty) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please enter your company address.',
        ),
      );
      return;
    }

    final updated = state.params.copyWith(
      companyName: event.companyName.trim(),
      designation: event.designation?.trim() ?? state.params.designation,
      mainBusinessCategoryId: event.mainCategoryId,
      mainBusinessCategoryName: event.mainCategoryName,
      businessCategoryId: event.categoryId,
      businessCategoryName: event.categoryName,
      level1CategoryId: event.level1Id ?? event.mainCategoryId,
      level2CategoryId: event.level2Id,
      level3CategoryId: event.level3Id,
      level4CategoryId: event.level4Id ?? event.categoryId,
      isOtherCategory: event.isOtherCategory,
      otherCategoryName: event.otherCategoryName?.trim(),
      companyAddress: event.companyAddress.trim(),
      referralCode: event.referralCode?.trim(),
      latitude: event.latitude,
      longitude: event.longitude,
      linkedInCode: event.linkedInCode ?? state.params.linkedInCode,
      linkedInToken: event.linkedInToken ?? state.params.linkedInToken,
      linkedInRedirectUri: event.linkedInRedirectUri ?? state.params.linkedInRedirectUri,
    );
    saveRegistrationDraftUseCase(updated);

    emit(
      state.copyWith(
        status: RegisterStatus.submitting,
        params: updated,
        errorMessage: null,
      ),
    );

    try {
      AppEnvironment.adjustEnvironmentForIdentifier(
        updated.email,
        phone: updated.phone,
      );
      final result = await registerUseCase(updated);
      AppEnvironment.adjustEnvironmentForIdentifier(
        result.user.email.isNotEmpty ? result.user.email : updated.email,
        phone: result.user.phone ?? updated.phone,
      );
      await clearRegistrationDraftUseCase?.call();
      await _cleanPersistentDraftPhoto();
      emit(
        state.copyWith(
          status: RegisterStatus.success,
          successMessage: 'Registration successful.',
          user: result.user,
          token: result.token,
        ),
      );
    } catch (e, stackTrace) {
      final friendlyMsg = AppErrorHandler.toUserFriendlyMessage(e, stackTrace);
      emit(
        state.copyWith(status: RegisterStatus.error, errorMessage: friendlyMsg),
      );
    }
  }

  Future<void> _onLinkedInSubmitted(
    RegisterLinkedInSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    if (event.companyName.trim().isEmpty) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please enter your company name.',
        ),
      );
      return;
    }
    if (event.mainCategoryId == null) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please select an industry / main category.',
        ),
      );
      return;
    }
    if (!event.isOtherCategory && event.categoryId == null) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please select a business category or Other.',
        ),
      );
      return;
    }
    if (event.isOtherCategory &&
        (event.otherCategoryName == null ||
            event.otherCategoryName!.trim().isEmpty)) {
      emit(
        state.copyWith(
          status: RegisterStatus.error,
          errorMessage: 'Please enter your custom category name.',
        ),
      );
      return;
    }

    final updated = RegisterParams(
      companyName: event.companyName.trim(),
      designation: event.designation?.trim(),
      mainBusinessCategoryId: event.mainCategoryId,
      mainBusinessCategoryName: event.mainCategoryName,
      businessCategoryId: event.categoryId,
      businessCategoryName: event.categoryName,
      level1CategoryId: event.mainCategoryId,
      level4CategoryId: event.categoryId,
      isOtherCategory: event.isOtherCategory,
      otherCategoryName: event.otherCategoryName?.trim(),
      referralCode: event.referralCode?.trim(),
      profilePhotoUrl:
          event.profilePhotoUrl ?? state.params.profilePhotoUrl,
      profilePhotoId: state.params.profilePhotoId,
      linkedInCode: event.linkedInCode ?? state.params.linkedInCode,
      linkedInToken: event.linkedInToken ?? state.params.linkedInToken,
      linkedInRedirectUri:
          event.linkedInRedirectUri ?? state.params.linkedInRedirectUri,
      firstName: state.params.firstName,
      lastName: state.params.lastName,
      email: state.params.email,
      phone: '',
      city: '',
      cityId: null,
      dob: '',
      companyAddress: '',
    );

    emit(
      state.copyWith(
        status: RegisterStatus.submitting,
        params: updated,
        errorMessage: null,
      ),
    );

    try {
      AppEnvironment.adjustEnvironmentForIdentifier(
        updated.email,
        phone: updated.phone,
      );
      final result = await registerUseCase(updated);
      AppEnvironment.adjustEnvironmentForIdentifier(
        result.user.email.isNotEmpty ? result.user.email : updated.email,
        phone: result.user.phone ?? updated.phone,
      );
      await clearRegistrationDraftUseCase?.call();
      await _cleanPersistentDraftPhoto();
      emit(
        state.copyWith(
          status: RegisterStatus.success,
          successMessage: 'Registration successful.',
          user: result.user,
          token: result.token,
        ),
      );
    } catch (e, stackTrace) {
      final friendlyMsg = AppErrorHandler.toUserFriendlyMessage(e, stackTrace);
      emit(
        state.copyWith(status: RegisterStatus.error, errorMessage: friendlyMsg),
      );
    }
  }

  void _onPreviousStepRequested(
    RegisterPreviousStepRequested event,
    Emitter<RegisterState> emit,
  ) {
    if (state.currentStep > 1) {
      emit(
        state.copyWith(
          currentStep: state.currentStep - 1,
          status: RegisterStatus.stepReady,
          errorMessage: null,
        ),
      );
    }
  }

  void _onResetState(RegisterResetState event, Emitter<RegisterState> emit) {
    emit(const RegisterState());
  }
}
