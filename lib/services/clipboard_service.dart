import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class ClipboardService {
  // 复制文本到剪贴板
  static Future<void> copyToClipboard(
      String text, BuildContext context, String successMessage) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) {
        _showSuccessMessage(context, successMessage);
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorMessage(context, '复制失败: ${e.toString()}');
      }
    }
  }

  // 从剪贴板读取文本
  static Future<String> getFromClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      return data?.text ?? '';
    } catch (e) {
      print('读取剪贴板失败: $e');
      return '';
    }
  }

  // 检查剪贴板内容是否可能是微信加群链接
  static Future<bool> checkClipboardForWechatLink() async {
    final text = await getFromClipboard();
    return _isPossibleWechatGroupLink(text);
  }

  // 获取并粘贴剪贴板内容到控制器
  static Future<void> pasteFromClipboardToController(
      TextEditingController controller, BuildContext context) async {
    final text = await getFromClipboard();
    if (text.isNotEmpty) {
      controller.text = text;
      if (context.mounted) {
        _showSuccessMessage(context, '已从剪贴板粘贴内容');
      }
    } else {
      if (context.mounted) {
        _showErrorMessage(context, '剪贴板为空');
      }
    }
  }

  // 显示成功消息
  static void _showSuccessMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  // 显示错误消息
  static void _showErrorMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 3),
      ),
    );
  }

  // 检查是否可能是微信加群链接
  static bool _isPossibleWechatGroupLink(String text) {
    if (text.isEmpty) return false;

    final String lowerText = text.toLowerCase();

    // 常见的微信加群链接关键词
    final List<String> keywords = [
      'wx.qq.com',
      'weixin.qq.com',
      'group',
      'chatroom',
      'joinchat',
      'ticket',
      'invite',
      '邀请你加入群聊'
    ];

    // 如果文本包含任何一个关键词，则认为可能是微信加群链接
    for (final keyword in keywords) {
      if (lowerText.contains(keyword)) {
        return true;
      }
    }

    return false;
  }
}
