import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import 'store_policies_menu_sheet.dart';

class CheckoutTermsAgreementRow extends StatelessWidget {
  final bool? agreed;
  final ValueChanged<bool?>? onChanged;

  const CheckoutTermsAgreementRow({
    super.key,
    this.agreed,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return Center(
      child: Text.rich(
        TextSpan(
          text: 'By placing order, you accept our ',
          style: TextStyle(
            fontSize: 11.5,
            color: textSec,
            fontWeight: FontWeight.w400,
            height: 1.35,
          ),
          children: [
            TextSpan(
              text: 'Store Terms, Guidelines & Policies',
              style: const TextStyle(
                fontSize: 11.5,
                color: Color.fromARGB(255, 0, 76, 255),
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
                decorationColor: Color.fromARGB(255, 0, 76, 255),
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () => StorePoliciesMenuSheet.show(context),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
