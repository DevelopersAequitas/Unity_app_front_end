import 'package:flutter/material.dart';
import '../../../../core/services/deep_link_service.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/globe_background.dart';
import '../../../../core/widgets/peers_logo.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../widgets/welcome_action_section.dart';
import '../widgets/welcome_content.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PushNotificationService.instance.onAppReadyForNavigation();
      DeepLinkService.instance.onAppReadyForNavigation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.lightBackground,
      body: ResponsiveContainer(
        child: Stack(
          children: [
            const Positioned.fill(child: GlobeBackground(bottomOffset: 70)),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: constraints.maxHeight < 680 ? 16 : 28,
                              ),
                              const PeersLogo(iconSize: 58, showText: false),
                              const SizedBox(height: 8),
                              const WelcomeContent(),
                              const Spacer(),
                              Padding(
                                padding: EdgeInsets.only(
                                  top: 16,
                                  bottom: constraints.maxHeight < 680 ? 16 : 24,
                                ),
                                child: const WelcomeActionSection(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
