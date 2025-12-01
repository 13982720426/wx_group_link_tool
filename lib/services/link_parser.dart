class WechatLinkParser {
  // 从微信加群链接中提取ticket和exportkey参数
  static Map<String, String> extractParams(String link) {
    final Map<String, String> params = {};

    // 处理链接格式标准化
    String normalizedLink = link.trim();

    // 检查并处理可能的转义字符
    if (normalizedLink.contains('\\')) {
      normalizedLink = normalizedLink.replaceAll('\\', '');
    }

    // 从链接中提取URL参数部分
    final int queryStart = normalizedLink.indexOf('?');
    if (queryStart != -1) {
      final queryParams = normalizedLink.substring(queryStart + 1);

      // 分割参数
      final paramPairs = queryParams.split('&');

      for (final pair in paramPairs) {
        final parts = pair.split('=');
        if (parts.length == 2) {
          params[parts[0]] = Uri.decodeComponent(parts[1]);
        }
      }
    }

    // 如果标准参数提取失败，尝试其他方式提取
    if (params['ticket'] == null || params['exportkey'] == null) {
      // 方式1：尝试直接从URL中查找ticket部分
      final RegExp ticketRegex = RegExp(r'ticket=([^&\s]+)');
      final ticketMatch = ticketRegex.firstMatch(normalizedLink);
      if (ticketMatch != null &&
          ticketMatch.groupCount > 0 &&
          ticketMatch.group(1) != null) {
        params['ticket'] = ticketMatch.group(1)!;
      }

      // 方式2：尝试直接从URL中查找exportkey部分
      final RegExp keyRegex = RegExp(r'exportkey=([^&\s]+)');
      final keyMatch = keyRegex.firstMatch(normalizedLink);
      if (keyMatch != null &&
          keyMatch.groupCount > 0 &&
          keyMatch.group(1) != null) {
        params['exportkey'] = keyMatch.group(1)!;
      }

      // 方式3：处理特殊格式，如短链接跳转后的格式
      if (params['ticket'] == null) {
        final RegExp ticketRegexAlt = RegExp(r'ticket/([^/\s]+)');
        final ticketMatchAlt = ticketRegexAlt.firstMatch(normalizedLink);
        if (ticketMatchAlt != null &&
            ticketMatchAlt.groupCount > 0 &&
            ticketMatchAlt.group(1) != null) {
          params['ticket'] = ticketMatchAlt.group(1)!;
        }
      }
    }

    return params;
  }

  // 验证参数是否有效
  static bool validateParams(Map<String, String> params) {
    return params.containsKey('ticket') &&
        params.containsKey('exportkey') &&
        params['ticket']?.isNotEmpty == true &&
        params['exportkey']?.isNotEmpty == true;
  }

  // 格式化微信加群链接
  static String formatWechatLink(String link) {
    // 移除末尾可能的空白字符
    String formatted = link.trim();

    // 如果链接没有协议，添加https://
    if (!formatted.startsWith('http://') && !formatted.startsWith('https://')) {
      formatted = 'https://$formatted';
    }

    return formatted;
  }

  // 检查是否可能是微信加群链接
  static bool isPossibleWechatGroupLink(String link) {
    final String lowerLink = link.toLowerCase();

    // 常见的微信加群链接关键词
    final List<String> keywords = [
      'wx.qq.com',
      'weixin.qq.com',
      'group',
      'chatroom',
      'joinchat',
      'ticket',
      'invite'
    ];

    // 如果链接包含任何一个关键词，则认为可能是微信加群链接
    for (final keyword in keywords) {
      if (lowerLink.contains(keyword)) {
        return true;
      }
    }

    return false;
  }
}
