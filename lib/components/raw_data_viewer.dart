import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 原始数据查看组件 - 弹窗形式
class RawDataViewer extends StatelessWidget {
  /// 原始数据
  final Map<String, dynamic>? rawData;

  /// 按钮文本
  final String buttonText;

  /// 弹窗标题
  final String dialogTitle;

  /// 复制成功提示消息
  final String copySuccessMessage;

  /// 构造函数
  const RawDataViewer({
    super.key,
    required this.rawData,
    this.buttonText = '查看原始数据',
    this.dialogTitle = '原始数据',
    this.copySuccessMessage = '原始数据已复制到剪贴板',
  });

  @override
  Widget build(BuildContext context) {
    if (rawData == null) {
      return const SizedBox.shrink();
    }

    return TextButton(
      onPressed: () => _showRawDataDialog(context),
      child: Text(buttonText),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(fontSize: 12),
      ),
    );
  }

  /// 显示原始数据对话框
  void _showRawDataDialog(BuildContext context) {
    final rawJson = JsonEncoder.withIndent('  ').convert(rawData);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(dialogTitle),
          content: SingleChildScrollView(
            child: SelectableText(
              rawJson,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              enableInteractiveSelection: true,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('关闭'),
            ),
            TextButton(
              onPressed: () {
                _copyToClipboard(rawJson, context);
                Navigator.pop(context);
              },
              child: const Text('复制'),
            ),
          ],
          scrollable: true,
          insetPadding: const EdgeInsets.all(16),
          contentPadding: const EdgeInsets.all(16),
          actionsPadding: const EdgeInsets.all(16),
        );
      },
    );
  }

  /// 复制原始数据到剪贴板
  void _copyToClipboard(String rawJson, BuildContext context) {
    Clipboard.setData(ClipboardData(text: rawJson)).then((_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(copySuccessMessage)),
        );
      }
    });
  }
}
