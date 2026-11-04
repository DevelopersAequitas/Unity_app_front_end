import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';

class CircleRequestDetailAddSheet extends StatelessWidget {
  final VoidCallback onPickAppPeer;
  final VoidCallback onPickContact;
  final VoidCallback onManual;

  const CircleRequestDetailAddSheet({
    super.key,
    required this.onPickAppPeer,
    required this.onPickContact,
    required this.onManual,
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onPickAppPeer,
    required VoidCallback onPickContact,
    required VoidCallback onManual,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => CircleRequestDetailAddSheet(
        onPickAppPeer: () {
          Navigator.pop(ctx);
          onPickAppPeer();
        },
        onPickContact: () {
          Navigator.pop(ctx);
          onPickContact();
        },
        onManual: () {
          Navigator.pop(ctx);
          onManual();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Add More Recommended Peers',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            // const SizedBox(height: 12),
            // ListTile(
            //   leading: const Icon(
            //     Icons.person_search_rounded,
            //     color: AppColor.primaryBlue,
            //   ),
            //   title: const Text('Pick App Peer'),
            //   subtitle: const Text('Select a peer registered on Unity'),
            //   shape: RoundedRectangleBorder(
            //     borderRadius: BorderRadius.circular(10),
            //   ),
            //   onTap: onPickAppPeer,
            // ),
            ListTile(
              leading: const Icon(
                Icons.contacts_rounded,
                color: AppColor.primaryPink,
              ),
              title: const Text('Pick from Contacts'),
              subtitle: const Text('Choose a contact from your phone'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              onTap: onPickContact,
            ),
            ListTile(
              leading: const Icon(
                Icons.add_circle_outline_rounded,
                color: AppColor.primaryPink,
              ),
              title: const Text('Enter Manually'),
              subtitle: const Text('Type peer details directly'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              onTap: onManual,
            ),
          ],
        ),
      ),
    );
  }
}
