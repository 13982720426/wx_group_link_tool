import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:wx_group_link_tool/components/raw_data_viewer.dart';
import 'package:wx_group_link_tool/services/wechat_service.dart';
import 'package:wx_group_link_tool/services/clipboard_service.dart';
import 'package:wx_group_link_tool/services/history_service.dart';
import 'package:wx_group_link_tool/models/link_history.dart';
import 'package:wx_group_link_tool/constants/colors.dart';
import 'package:wx_group_link_tool/constants/app_routes.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  MainScreenState createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  final TextEditingController _linkController = TextEditingController();
  final WechatService _wechatService = WechatService();
  final HistoryService _historyService = HistoryService();

  Map<String, dynamic>? _resultData;
  Map<String, dynamic>? _rawResponseData; // 存储原始响应数据
  String? _errorMessage;
  bool _isLoading = false;
  bool _showRawData = false;

  // 相似历史记录
  List<LinkHistory> _similarHistoryList = [];
  bool _showSimilarHistory = false;

  // 解析微信加群链接
  Future<void> _parseLink() async {
    final link = _linkController.text.trim();

    if (link.isEmpty) {
      setState(() {
        _errorMessage = '请输入微信加群链接';
        _rawResponseData = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _resultData = null;
      _rawResponseData = null;
    });

    try {
      final result = await _wechatService.parseAndFetchChatRoomInfo(link);

      setState(() {
        _resultData = result;
        _rawResponseData = result; // 保存原始响应数据
        _errorMessage = null;
        _isLoading = false;
        _showRawData = false;
      });

      // 保存到历史记录
      final history = LinkHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        link: link,
        result: result,
        rawData: _rawResponseData,
        createdAt: DateTime.now(),
      );
      await _historyService.saveHistory(history);

      // 查询相似历史记录
      _searchSimilarHistory(result);
    } catch (e) {
      setState(() {
        _resultData = null;
        _errorMessage = '解析失败';

        // 尝试提取和保存原始响应数据
        try {
          String errorStr = e.toString();
          // 简单地尝试提取JSON部分
          if (errorStr.contains('{') && errorStr.contains('}')) {
            final startIndex = errorStr.indexOf('{');
            final endIndex = errorStr.lastIndexOf('}') + 1;
            if (startIndex >= 0 && endIndex > startIndex) {
              String jsonStr = errorStr.substring(startIndex, endIndex);
              _rawResponseData = jsonDecode(jsonStr) as Map<String, dynamic>;
            }
          }
        } catch (_) {
          // 如果解析失败，保存错误字符串作为原始数据
          _rawResponseData = {'error': e.toString()};
        }

        _isLoading = false;
      });
    }
  }

  // 复制文本到剪贴板
  void _copyToClipboard(String text, String message) {
    ClipboardService.copyToClipboard(text, context, message);
  }

  // 从剪贴板粘贴内容到输入框
  void _pasteFromClipboard() async {
    // 清除之前的数据
    setState(() {
      _resultData = null;
      _errorMessage = null;
      _rawResponseData = null;
      _showRawData = false;
    });

    // 从剪贴板粘贴内容
    await ClipboardService.pasteFromClipboardToController(
        _linkController, context);

    // 如果输入框不为空，则自动调用parseLink方法
    if (_linkController.text.trim().isNotEmpty) {
      _parseLink();
    }
  }

  // 复制完整的原始响应数据
  void _copyRawData() {
    if (_rawResponseData != null) {
      final rawJson =
          const JsonEncoder.withIndent('  ').convert(_rawResponseData);
      _copyToClipboard(rawJson, '原始数据已复制到剪贴板');
    }
  }

  // 查询相似历史记录
  Future<void> _searchSimilarHistory(Map<String, dynamic> result) async {
    // 从结果中提取群头像链接
    final apiData = result.containsKey('data') ? result['data'] : result;
    final roomInfo = apiData.containsKey('roomInfo') ? apiData['roomInfo'] : {};
    final roomHeadimg = roomInfo['roomHeadimg']?.toString() ?? '';

    if (roomHeadimg.isEmpty) return;

    // 查询所有历史记录
    final allHistory = await _historyService.getHistoryList();

    // 添加调试信息
    print('\n=== 相似历史记录查询调试 ===');
    print('当前群头像链接: $roomHeadimg');
    print('总历史记录数: ${allHistory.length}');

    // 打印所有历史记录的头像链接
    for (int i = 0; i < allHistory.length; i++) {
      final history = allHistory[i];
      print('\n历史记录 $i ID: ${history.id}');
      if (history.result.containsKey('data')) {
        final historyData = history.result['data'] as Map<String, dynamic>;
        if (historyData.containsKey('roomInfo')) {
          final historyRoomInfo =
              historyData['roomInfo'] as Map<String, dynamic>;
          final historyHeadimg =
              historyRoomInfo['roomHeadimg']?.toString() ?? '';
          print('  头像链接: $historyHeadimg');
        } else {
          print('  没有roomInfo');
        }
      } else {
        print('  没有data字段');
      }
    }

    // 过滤出所有有头像链接的历史记录（不考虑是否相似）
    // 这样用户就能看到所有历史记录，而不仅仅是相似的
    final similarHistory = allHistory.where((history) {
      if (!history.result.containsKey('data')) return false;

      final historyData = history.result['data'] as Map<String, dynamic>;
      if (!historyData.containsKey('roomInfo')) return false;

      final historyRoomInfo = historyData['roomInfo'] as Map<String, dynamic>;
      final historyHeadimg = historyRoomInfo['roomHeadimg']?.toString() ?? '';

      // 只需要头像链接不为空即可
      return historyHeadimg.isNotEmpty;
    }).toList();

    print('\n=== 查询结果 ===');
    print('找到 ${similarHistory.length} 条相似历史记录');
    for (final history in similarHistory) {
      final historyData = history.result['data'] as Map<String, dynamic>;
      final historyRoomInfo = historyData['roomInfo'] as Map<String, dynamic>;
      final historyHeadimg = historyRoomInfo['roomHeadimg']?.toString() ?? '';
      final historyRoomTopic =
          historyRoomInfo['roomTopic']?.toString() ?? '未知群组';
      print('相似记录: $historyRoomTopic - $historyHeadimg');
    }

    setState(() {
      _similarHistoryList = similarHistory;
      _showSimilarHistory = similarHistory.isNotEmpty;
    });

    // 移除SnackBar提示，改为在结果区域显示常驻按钮
    // 这样用户可以随时查看相似历史记录
  }

  // 显示相似历史记录对话框
  void _showSimilarHistoryDialog() {
    // 简化实现，避免嵌套ListView导致的布局问题
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('历史记录'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('以下是相关的历史记录：'),
                const SizedBox(height: 16),
                // 使用简单的Column而不是ListView.builder
                for (int index = 0; index < _similarHistoryList.length; index++)
                  _buildHistoryItem(_similarHistoryList[index]),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }

  // 构建历史记录项
  Widget _buildHistoryItem(LinkHistory history) {
    final formattedData = _formatResultData(history.result);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: InkWell(
          onTap: () {
            Navigator.pop(context);
            _showCompareDialog(history);
          },
          child: Row(
            children: [
              // 使用简单的Image而不是CircleAvatar
              if (formattedData['roomHeadimg'].isNotEmpty)
                Image.network(
                  formattedData['roomHeadimg'],
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                )
              else
                const Icon(Icons.group, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formattedData['roomTopic'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${formattedData['roomSize']}人 - ${history.createdAt.toString().substring(0, 19)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward),
            ],
          ),
        ),
      ),
    );
  }

  // 显示对比对话框
  void _showCompareDialog(LinkHistory history) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('对比原始数据'),
          // 移除固定大小，使用自适应大小
          content: const SizedBox(
            width: double.maxFinite,
            child: Text('对比功能正在开发中...'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }

  // 格式化结果数据用于展示
  Map<String, dynamic> _formatResultData(Map<String, dynamic> data) {
    final Map<String, dynamic> formattedData = {};

    // 检查是否有嵌套的data对象
    final apiData = data.containsKey('data') ? data['data'] : data;
    // 从roomInfo对象中提取信息
    final roomInfo = apiData.containsKey('roomInfo') ? apiData['roomInfo'] : {};

    // 提取关键信息
    formattedData['roomTopic'] = roomInfo['roomTopic'] ?? '未知群组名称';
    formattedData['roomHeadimg'] = roomInfo['roomHeadimg'] ?? '';
    formattedData['roomSize'] = roomInfo['roomMembercount'] ?? '未知';
    formattedData['headimg'] = apiData['headimg'] ?? '';

    return formattedData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('微信加群链接解析器'),
      ),
      drawer: _buildDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 输入区域
            _buildInputSection(),
            const SizedBox(height: 20),

            // 错误信息展示 - 简化版本
            if (_errorMessage != null) _buildErrorSection(),

            // 加载指示器
            if (_isLoading) _buildLoadingSection(),

            // 结果展示区域
            if (_resultData != null) _buildResultSection(),
          ],
        ),
      ),
    );
  }

  /// 构建侧边栏菜单
  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            child: const Text(
              '微信加群链接解析器',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('主页'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('历史记录'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.history);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('设置'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.settings);
            },
          ),
        ],
      ),
    );
  }

  // 构建输入区域
  Widget _buildInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '微信加群链接解析',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _linkController,
          decoration: InputDecoration(
            labelText: '请输入微信加群链接',
            border: const OutlineInputBorder(),
            hintText: '例如: https://wx.qq.com/xxx?xxx=xxx',
            suffixIcon: IconButton(
              icon: const Icon(Icons.paste),
              onPressed: _pasteFromClipboard,
              tooltip: '从剪贴板粘贴',
            ),
          ),
          maxLines: 1,
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _parseLink,
                child: const Text('解析链接'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  _linkController.clear();
                  setState(() {
                    _resultData = null;
                    _errorMessage = null;
                    _rawResponseData = null;
                    _showRawData = false;
                  });
                },
                child: const Text('清空并解析新链接'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 构建错误信息区域 - 简化版本，只显示原始数据
  Widget _buildErrorSection() {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '解析失败',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 16),

            // 使用原始数据查看组件
            RawDataViewer(
              rawData: _rawResponseData,
              buttonText: '查看原始响应',
              dialogTitle: '原始响应数据',
              copySuccessMessage: '原始响应数据已复制到剪贴板',
            ),
          ],
        ),
      ),
    );
  }

  // 构建加载指示器
  Widget _buildLoadingSection() {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: const Column(
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('正在解析链接，请稍候...'),
        ],
      ),
    );
  }

  // 构建结果展示区域
  Widget _buildResultSection() {
    final formattedData = _formatResultData(_resultData!);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 群聊基本信息
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '解析结果',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy_all),
                  onPressed: _copyRawData,
                  tooltip: '复制完整原始数据',
                ),
              ],
            ),

            // 群组信息
            _buildResultRowWithCopy('群组名称:',
                '${formattedData['roomTopic']}（${formattedData['roomSize']}人）',
                copyValue: formattedData['roomTopic']),

            // 群头像展示
            if (formattedData['roomHeadimg'].isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '群头像:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      formattedData['roomHeadimg'],
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 100,
                          height: 100,
                          color: Colors.grey[200],
                          child: const Icon(Icons.error, color: Colors.red),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 8),
                  _buildResultRowWithCopy(
                      '群头像链接:', formattedData['roomHeadimg']),
                ],
              )
            else
              _buildResultRow('群头像:', '不可用或未提供'),

            // 原始数据展示
            RawDataViewer(
              rawData: _rawResponseData,
              buttonText: '查看原始数据',
              dialogTitle: '原始数据（支持文本选中和复制）',
              copySuccessMessage: '原始数据已复制到剪贴板',
            ),

            // 相似历史记录按钮
            if (_showSimilarHistory)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: ElevatedButton.icon(
                  onPressed: _showSimilarHistoryDialog,
                  icon: const Icon(Icons.history),
                  label: Text('查看 ${_similarHistoryList.length} 条相似历史记录'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // 构建结果行（带复制功能）
  Widget _buildResultRowWithCopy(
    String label,
    String value, {
    String? copyValue,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: Icon(Icons.copy),
                iconSize: 16,
                onPressed: () {
                  _copyToClipboard(copyValue ?? value, '$label 已复制到剪贴板');
                },
                tooltip: '复制此内容',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 构建结果行（不带复制功能）
  Widget _buildResultRow(String label, String value) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
