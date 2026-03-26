import 'package:flutter/material.dart';

import 'models/mock_data.dart';
import 'services/slack_webhook_service.dart';
import 'services/virtue_point_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'views/login_view.dart';
import 'views/root_shell.dart';

class KamakuraConnectApp extends StatefulWidget {
  const KamakuraConnectApp({super.key});

  @override
  State<KamakuraConnectApp> createState() => _KamakuraConnectAppState();
}

class _KamakuraConnectAppState extends State<KamakuraConnectApp> {
  late final AppState appState;

  @override
  void initState() {
    super.initState();
    appState = AppState(
      currentUser: MockData.users.first,
      members: MockData.users,
      shops: MockData.shops,
      dailyQuest: MockData.dailyQuest,
      slackService: const SlackWebhookService(),
      virtueService: const VirtuePointService(),
    );
  }

  @override
  void dispose() {
    appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kamakura Connect',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      home: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          if (appState.isAuthenticated) {
            return RootShell(appState: appState);
          }
          return LoginView(appState: appState);
        },
      ),
    );
  }
}
