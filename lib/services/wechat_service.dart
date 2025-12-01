import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/link_parser.dart';

class WechatService {
  static const String apiUrl =
      'https://szsupport.weixin.qq.com/cgi-bin/mmchatroom-bin/addchatroombyinvite/getChatRoomInfoByInvite';

  // 使用专门的链接解析器解析微信加群链接
  Map<String, String> parseWechatLink(String link) {
    // 格式化链接，确保有效性
    final formattedLink = WechatLinkParser.formatWechatLink(link);

    // 使用专门的解析器提取参数
    return WechatLinkParser.extractParams(formattedLink);
  }

  // 调用微信API获取群聊信息
  Future<Map<String, dynamic>> fetchChatRoomInfo(
      String ticket, String exportkey) async {
    try {
      // 使用Uri.encodeComponent正确编码参数
      final encodedTicket = Uri.encodeComponent(ticket);
      final encodedExportKey = Uri.encodeComponent(exportkey);

      // 构建请求URL
      final url = Uri.parse(
          '$apiUrl?ticket=$encodedTicket&exportkey=$encodedExportKey');

      print('请求URL: $url');

      // 设置请求头，与原Node.js代码保持一致
      final headers = {
        'Accept': 'application/json, text/plain, */*',
        'Accept-Encoding': 'gzip, deflate, br',
        'Accept-Language': 'zh-CN,zh;q=0.9',
        'Connection': 'keep-alive',
        'Cookie': 'pgv_pvi=1234567890; pgv_si=s8765432109',
        'Host': 'szsupport.weixin.qq.com',
        'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/96.0.4664.110 Safari/537.36',
      };

      // 发送GET请求
      final response = await http.get(url, headers: headers);

      // 检查响应状态
      print('响应状态码: ${response.statusCode}');
      // 安全地打印响应体，避免RangeError
      final responseBody = response.body;
      print(
          '响应体: ${responseBody.length > 200 ? responseBody.substring(0, 200) : responseBody}${responseBody.length > 200 ? '...' : ''}');

      // 尝试解析JSON响应
      Map<String, dynamic> jsonData;
      try {
        jsonData = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        print('JSON解析错误: $e');
        // 将整个响应作为字符串包装在异常中，以便UI层可以获取和显示
        throw Exception('响应: ${response.body}');
      }

      // 检查响应是否包含错误信息，无论状态码如何
      if ((jsonData.containsKey('errCode') && jsonData['errCode'] != 0) ||
          jsonData.containsKey('error')) {
        print('API错误响应: $jsonData');
        // 将完整的JSON数据作为字符串包装在异常中，以便UI层可以获取和显示
        throw Exception('响应: ${jsonEncode(jsonData)}');
      }

      return jsonData;
    } catch (e) {
      print('Error fetching chat room info: $e');
      // 直接抛出异常，确保原始错误信息能够传递给调用者
      rethrow;
    }
  }

  // 完整的解析流程：解析链接 + 获取群聊信息
  Future<Map<String, dynamic>> parseAndFetchChatRoomInfo(String link) async {
    // 验证是否可能是微信加群链接
    if (!WechatLinkParser.isPossibleWechatGroupLink(link)) {
      throw Exception('这似乎不是一个微信加群链接，请检查链接格式');
    }

    // 解析链接获取参数
    final params = parseWechatLink(link);

    // 验证参数有效性
    if (!WechatLinkParser.validateParams(params)) {
      throw Exception('无法从链接中提取必要的参数(ticket或exportkey缺失)');
    }

    // 调用API获取群聊信息并直接返回结果
    // 现在fetchChatRoomInfo会处理所有错误情况并抛出异常，这里不需要额外处理
    return await fetchChatRoomInfo(params['ticket']!, params['exportkey']!);
  }
}
