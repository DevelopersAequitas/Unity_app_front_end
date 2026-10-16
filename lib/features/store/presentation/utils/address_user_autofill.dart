import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';

class AddressUserAutofill {
  static void fill(
    BuildContext context, {
    required TextEditingController nameCtrl,
    required TextEditingController phoneCtrl,
    TextEditingController? cityCtrl,
    TextEditingController? stateCtrl,
    TextEditingController? pincodeCtrl,
    TextEditingController? line1Ctrl,
  }) {
    try {
      final p = context.read<ProfileBloc?>()?.state.profile;
      final u = context.read<AuthBloc?>()?.state.user;
      final name = (p?.displayName.trim().isNotEmpty == true)
          ? p!.displayName.trim()
          : (u?.effectiveDisplayName != null && u!.effectiveDisplayName != 'User'
              ? u.effectiveDisplayName
              : '');
      final phone = (p?.phone?.trim().isNotEmpty == true)
          ? p!.phone!.trim()
          : (u?.phone?.trim() ?? '');

      if (nameCtrl.text.isEmpty && name.isNotEmpty) nameCtrl.text = name;
      if (phoneCtrl.text.isEmpty && phone.isNotEmpty) phoneCtrl.text = phone;
      if (cityCtrl != null && cityCtrl.text.isEmpty && p?.city?.name != null) {
        cityCtrl.text = p!.city!.name;
      }
      if (stateCtrl != null && stateCtrl.text.isEmpty && p?.state != null) {
        stateCtrl.text = p!.state!;
      }
      if (pincodeCtrl != null && pincodeCtrl.text.isEmpty && p?.pincode != null) {
        pincodeCtrl.text = p!.pincode!;
      }
      if (line1Ctrl != null && line1Ctrl.text.isEmpty && p?.address != null) {
        line1Ctrl.text = p!.address!;
      }
    } catch (_) {}
  }
}
