import 'package:flutter/material.dart';

/// 主题模式枚举
enum ThemeModeOption {
  light('浅色主题'),
  dark('深色主题'),
  system('跟随系统');

  final String label;
  const ThemeModeOption(this.label);
}

/// 主题状态管理类
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode themeMode) {
    _themeMode = themeMode;
    notifyListeners();
    print('切换主题模式: $themeMode');
  }
}

/// 设置页面
class SettingsScreen extends StatefulWidget {
  final ThemeProvider themeProvider;

  const SettingsScreen({super.key, required this.themeProvider});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ThemeModeOption _selectedThemeMode;

  @override
  void initState() {
    super.initState();
    // 初始化选中的主题模式
    _selectedThemeMode = _mapThemeModeToOption(widget.themeProvider.themeMode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: ListView(
        children: [
          _buildSectionTitle('外观设置'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '主题模式',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 主题模式选项
                  for (final option in ThemeModeOption.values)
                    RadioListTile<ThemeModeOption>(
                      title: Text(option.label),
                      value: option,
                      groupValue: _selectedThemeMode,
                      onChanged: (value) {
                        setState(() {
                          _selectedThemeMode = value!;
                          // 应用主题设置
                          _applyTheme(value);
                        });
                      },
                    ),
                ],
              ),
            ),
          ),
          _buildSectionTitle('关于'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '微信加群链接解析器',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '版本: 1.0.0',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('用于解析微信加群链接，获取群聊信息。'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建章节标题
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16,
        right: 16,
        top: 24,
        bottom: 8,
      ),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  /// 应用主题设置
  void _applyTheme(ThemeModeOption option) {
    ThemeMode themeMode = _mapOptionToThemeMode(option);
    widget.themeProvider.setThemeMode(themeMode);
  }

  /// 将ThemeMode转换为ThemeModeOption
  ThemeModeOption _mapThemeModeToOption(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.light:
        return ThemeModeOption.light;
      case ThemeMode.dark:
        return ThemeModeOption.dark;
      case ThemeMode.system:
        return ThemeModeOption.system;
    }
  }

  /// 将ThemeModeOption转换为ThemeMode
  ThemeMode _mapOptionToThemeMode(ThemeModeOption option) {
    switch (option) {
      case ThemeModeOption.light:
        return ThemeMode.light;
      case ThemeModeOption.dark:
        return ThemeMode.dark;
      case ThemeModeOption.system:
        return ThemeMode.system;
    }
  }
}
