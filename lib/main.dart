import 'package:flutter/material.dart';
import 'package:wx_group_link_tool/screens/main_screen.dart';
import 'package:wx_group_link_tool/screens/history_screen.dart';
import 'package:wx_group_link_tool/screens/settings_screen.dart';
import 'package:wx_group_link_tool/constants/app_theme.dart';
import 'package:wx_group_link_tool/constants/app_routes.dart';

void main() {
  runApp(const WeChatGroupParserApp());
}

class WeChatGroupParserApp extends StatefulWidget {
  const WeChatGroupParserApp({super.key});

  @override
  State<WeChatGroupParserApp> createState() => _WeChatGroupParserAppState();
}

class _WeChatGroupParserAppState extends State<WeChatGroupParserApp> {
  final ThemeProvider _themeProvider = ThemeProvider();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeProvider,
      builder: (context, child) {
        return MaterialApp(
          title: '微信加群链接解析器',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _themeProvider.themeMode,
          initialRoute: AppRoutes.home,
          routes: {
            AppRoutes.home: (context) => const MainScreen(),
            AppRoutes.history: (context) => const HistoryScreen(),
            AppRoutes.settings: (context) => SettingsScreen(
                  themeProvider: _themeProvider,
                ),
          },
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
