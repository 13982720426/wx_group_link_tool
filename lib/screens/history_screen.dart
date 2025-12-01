import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wx_group_link_tool/widgets/raw_data_viewer.dart';
import 'package:wx_group_link_tool/models/link_history.dart';
import 'package:wx_group_link_tool/services/history_service.dart';
import 'package:wx_group_link_tool/constants/colors.dart';

/// 历史记录页面
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

/// 搜索类型枚举
enum SearchType {
  fuzzy('模糊搜索'),
  exact('精准搜索');

  final String label;
  const SearchType(this.label);
}

class _HistoryScreenState extends State<HistoryScreen> {
  final HistoryService _historyService = HistoryService();
  final TextEditingController _searchController = TextEditingController();
  List<LinkHistory> _historyList = [];
  List<LinkHistory> _filteredHistoryList = [];
  bool _isLoading = false;
  SearchType _searchType = SearchType.fuzzy;

  // 多选状态管理
  Map<String, bool> _selectedItems = {};
  bool _selectAll = false;
  bool _selectAllIndeterminate = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _searchController.addListener(_filterHistory);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// 初始化选中状态
  void _initSelectedItems() {
    setState(() {
      _selectedItems = {};
      for (final history in _filteredHistoryList) {
        _selectedItems[history.id] = false;
      }
      _selectAll = false;
      _selectAllIndeterminate = false;
    });
  }

  /// 切换单个项目的选中状态
  void _toggleItemSelection(String id) {
    setState(() {
      _selectedItems[id] = !(_selectedItems[id] ?? false);
      _updateSelectAllState();
    });
  }

  /// 切换全选状态
  void _toggleSelectAll() {
    setState(() {
      final newState = !_selectAll;
      _selectAll = newState;
      _selectAllIndeterminate = false;

      for (final id in _selectedItems.keys) {
        _selectedItems[id] = newState;
      }
    });
  }

  /// 更新全选状态
  void _updateSelectAllState() {
    final selectedCount =
        _selectedItems.values.where((selected) => selected).length;
    final totalCount = _selectedItems.length;

    setState(() {
      if (selectedCount == 0) {
        _selectAll = false;
        _selectAllIndeterminate = false;
      } else if (selectedCount == totalCount) {
        _selectAll = true;
        _selectAllIndeterminate = false;
      } else {
        _selectAll = false;
        _selectAllIndeterminate = true;
      }
    });
  }

  /// 从剪贴板粘贴到搜索框
  Future<void> _pasteFromClipboard() async {
    final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
    if (clipboardData?.text != null) {
      setState(() {
        _searchController.text = clipboardData!.text!;
        _filterHistory();
      });
    }
  }

  /// 获取选中的项目
  List<LinkHistory> _getSelectedItems() {
    return _filteredHistoryList
        .where((history) => _selectedItems[history.id] ?? false)
        .toList();
  }

  /// 清除选中的项目
  Future<void> _clearSelectedItems() async {
    final selectedItems = _getSelectedItems();
    if (selectedItems.isEmpty) {
      // 如果没有选中项，显示提示
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请先选择要清除的历史记录')),
        );
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('清除选中的历史记录'),
        content: Text('确定要清除选中的 ${selectedItems.length} 条历史记录吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      for (final history in selectedItems) {
        await _historyService.deleteHistory(history.id);
      }
      await _loadHistory();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已清除 ${selectedItems.length} 条历史记录')),
        );
      }
    }
  }

  /// 加载历史记录
  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
    });

    final historyList = await _historyService.getHistoryList();
    setState(() {
      _historyList = historyList;
      _filteredHistoryList = historyList;
      _isLoading = false;
    });

    // 初始化选中状态
    _initSelectedItems();
  }

  /// 过滤历史记录
  void _filterHistory() {
    final searchTerm = _searchController.text.toLowerCase();
    if (searchTerm.isEmpty) {
      setState(() {
        _filteredHistoryList = _historyList;
      });
    } else {
      setState(() {
        _filteredHistoryList = _historyList.where((history) {
          // 检查群链接
          if (_matchSearchTerm(history.link, searchTerm)) {
            return true;
          }

          // 检查解析结果中的群名称和群头像链接
          if (history.result.containsKey('data')) {
            final data = history.result['data'] as Map<String, dynamic>;
            if (data.containsKey('roomInfo')) {
              final roomInfo = data['roomInfo'] as Map<String, dynamic>;
              // 检查群名称
              final roomName = roomInfo['roomTopic']?.toString() ?? '';
              if (_matchSearchTerm(roomName, searchTerm)) {
                return true;
              }
              // 检查群头像链接
              final roomHeadimg = roomInfo['roomHeadimg']?.toString() ?? '';
              if (_matchSearchTerm(roomHeadimg, searchTerm)) {
                return true;
              }
            }
          }
          return false;
        }).toList();
      });
    }

    // 初始化选中状态
    _initSelectedItems();
  }

  /// 匹配搜索词
  bool _matchSearchTerm(String text, String searchTerm) {
    if (_searchType == SearchType.exact) {
      return text.toLowerCase() == searchTerm;
    } else {
      return text.toLowerCase().contains(searchTerm);
    }
  }

  /// 构建高亮文本
  Widget _buildHighlightText(String text, String searchTerm) {
    if (searchTerm.isEmpty) {
      return Text(text,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold));
    }

    final lowerText = text.toLowerCase();
    final lowerSearchTerm = searchTerm.toLowerCase();
    final matches = <TextRange>[];

    // 查找所有匹配项
    int startIndex = 0;
    while (startIndex < lowerText.length) {
      final matchIndex = lowerText.indexOf(lowerSearchTerm, startIndex);
      if (matchIndex == -1) break;
      matches.add(TextRange(
          start: matchIndex, end: matchIndex + lowerSearchTerm.length));
      startIndex = matchIndex + lowerSearchTerm.length;
    }

    if (matches.isEmpty) {
      return Text(text,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold));
    }

    // 构建带有高亮的文本
    final children = <TextSpan>[];
    int lastEnd = 0;

    for (final match in matches) {
      if (match.start > lastEnd) {
        children.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ));
      }

      children.add(TextSpan(
        text: text.substring(match.start, match.end),
        style: const TextStyle(
          fontSize: 13,
          backgroundColor: Colors.orange,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ));

      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      children.add(TextSpan(
        text: text.substring(lastEnd),
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
      ));
    }

    return RichText(text: TextSpan(children: children));
  }

  /// 删除单条历史记录
  Future<void> _deleteHistory(String id) async {
    await _historyService.deleteHistory(id);
    _loadHistory();
  }

  /// 清空所有历史记录
  Future<void> _clearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清空历史记录'),
        content: const Text('确定要清空所有历史记录吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.errorColor,
            ),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _historyService.clearHistory();
      _loadHistory();
    }
  }

  /// 复制文本到剪贴板
  Future<void> _copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已复制到剪贴板')),
      );
    }
  }

  /// 格式化日期时间
  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('历史记录'),
        actions: [
          // 清除选中项按钮
          IconButton(
            onPressed: _clearSelectedItems,
            icon: const Icon(Icons.delete),
            tooltip: '清除选中项',
          ),
          IconButton(
            onPressed: _clearHistory,
            icon: const Icon(Icons.delete_sweep),
            tooltip: '清空所有历史记录',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 搜索框和搜索类型切换
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: '搜索群名称、群链接或群头像链接',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 粘贴按钮
                              IconButton(
                                icon: const Icon(Icons.paste),
                                onPressed: _pasteFromClipboard,
                                tooltip: '从剪贴板粘贴',
                              ),
                              // 清除按钮
                              if (_searchController.text.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    setState(() {
                                      _searchController.clear();
                                      _filterHistory();
                                    });
                                  },
                                  tooltip: '清除搜索',
                                ),
                            ],
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // 搜索类型切换和全选
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // 全选/取消全选
                          Row(
                            children: [
                              Checkbox(
                                value: _selectAll,
                                tristate: true,
                                onChanged: (value) => _toggleSelectAll(),
                              ),
                              const Text('全选', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                          // 搜索类型切换
                          Row(
                            children: [
                              const Text('搜索类型:',
                                  style: TextStyle(fontSize: 12)),
                              const SizedBox(width: 8),
                              ToggleButtons(
                                isSelected: [
                                  _searchType == SearchType.fuzzy,
                                  _searchType == SearchType.exact,
                                ],
                                onPressed: (index) {
                                  setState(() {
                                    _searchType = index == 0
                                        ? SearchType.fuzzy
                                        : SearchType.exact;
                                    _filterHistory();
                                  });
                                },
                                children: SearchType.values
                                    .map((type) => Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 4),
                                          child: Text(type.label,
                                              style: const TextStyle(
                                                  fontSize: 12)),
                                        ))
                                    .toList(),
                                borderRadius: BorderRadius.circular(4),
                                selectedColor: Colors.white,
                                fillColor: Theme.of(context).primaryColor,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.color,
                                constraints:
                                    const BoxConstraints(minHeight: 32),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // 历史记录列表
                Expanded(
                  child: _filteredHistoryList.isEmpty
                      ? const Center(child: Text('暂无历史记录'))
                      : ListView.builder(
                          itemCount: _filteredHistoryList.length,
                          itemBuilder: (context, index) {
                            final history = _filteredHistoryList[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // 顶部栏：复选框、链接和删除按钮
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        // 复选框
                                        Checkbox(
                                          value: _selectedItems[history.id] ??
                                              false,
                                          onChanged: (value) =>
                                              _toggleItemSelection(history.id),
                                        ),
                                        // 链接
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () =>
                                                _copyToClipboard(history.link),
                                            child: Text(
                                              history.link,
                                              style: const TextStyle(
                                                decoration:
                                                    TextDecoration.underline,
                                                fontSize: 13,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                        // 删除按钮
                                        IconButton(
                                          onPressed: () =>
                                              _deleteHistory(history.id),
                                          icon: const Icon(Icons.delete),
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error,
                                          iconSize: 18,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    // 主要内容：左侧头像和群信息，右侧链接
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // 左侧：头像和群信息
                                        _buildLeftSection(history),

                                        const SizedBox(width: 12),

                                        // 右侧：链接信息
                                        Expanded(
                                          child: _buildRightSection(history),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 8),

                                    // 底部：时间和原始数据按钮
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _formatDateTime(history.createdAt),
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.color,
                                            fontSize: 11,
                                          ),
                                        ),
                                        if (history.rawData != null)
                                          RawDataViewer(
                                            rawData: history.rawData,
                                            buttonText: '查看原始数据',
                                            dialogTitle: '原始数据',
                                            copySuccessMessage: '原始数据已复制到剪贴板',
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  /// 构建左侧部分：头像和群信息
  Widget _buildLeftSection(LinkHistory history) {
    final hasData = history.result.containsKey('data');
    final data = hasData ? history.result['data'] as Map<String, dynamic> : {};
    final roomInfo = data.containsKey('roomInfo')
        ? data['roomInfo'] as Map<String, dynamic>
        : {};

    final roomName = roomInfo['roomTopic'] ?? '未知群组';
    final roomSize = roomInfo['roomMembercount'] ?? '未知';
    final roomHeadimg = roomInfo['roomHeadimg'] as String?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 群头像
        if (roomHeadimg != null && roomHeadimg.isNotEmpty)
          GestureDetector(
            onTap: () => _copyToClipboard(roomHeadimg),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: NetworkImage(roomHeadimg),
                  fit: BoxFit.cover,
                ),
                border:
                    Border.all(color: Theme.of(context).dividerColor, width: 1),
              ),
              child: Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(8),
                      topLeft: Radius.circular(8),
                    ),
                  ),
                  child: const Icon(
                    Icons.image,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          )
        else
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Theme.of(context).dividerColor,
              border:
                  Border.all(color: Theme.of(context).dividerColor, width: 1),
            ),
            child: const Icon(Icons.group, size: 50),
          ),

        const SizedBox(height: 8),

        // 群名称和人数
        SizedBox(
          width: 100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildHighlightText(
                roomName,
                _searchController.text,
              ),
              Text(
                '($roomSize人)',
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 构建右侧部分：链接信息
  Widget _buildRightSection(LinkHistory history) {
    final hasData = history.result.containsKey('data');
    final data = hasData ? history.result['data'] as Map<String, dynamic> : {};
    final roomInfo = data.containsKey('roomInfo')
        ? data['roomInfo'] as Map<String, dynamic>
        : {};

    final roomHeadimg = roomInfo['roomHeadimg'] as String?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 群链接
        _buildLinkItem('群链接', history.link),

        const SizedBox(height: 8),

        // 群头像链接
        if (roomHeadimg != null && roomHeadimg.isNotEmpty)
          _buildLinkItem('头像链接', roomHeadimg),

        // 解析失败时显示提示
        if (!hasData)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              '解析结果不可用',
              style: TextStyle(fontSize: 13, color: Colors.red),
            ),
          ),
      ],
    );
  }

  /// 构建链接项
  Widget _buildLinkItem(String label, String link) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () => _copyToClipboard(link),
          child: _buildHighlightText(link, _searchController.text),
        ),
      ],
    );
  }
}
