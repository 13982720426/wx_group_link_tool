
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/link_history.dart';

/// 历史记录服务
class HistoryService {
  static const String _fileName = 'link_history.json';
  
  /// 获取历史记录文件路径
  Future<String> _getFilePath() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$_fileName';
  }
  
  /// 保存历史记录
  Future<void> saveHistory(LinkHistory history) async {
    try {
      final filePath = await _getFilePath();
      final file = File(filePath);
      
      List<LinkHistory> historyList = [];
      
      // 如果文件存在，读取现有历史记录
      if (await file.exists()) {
        final content = await file.readAsString();
        if (content.isNotEmpty) {
          final jsonList = jsonDecode(content) as List;
          historyList = jsonList
              .map((json) => LinkHistory.fromJson(json as Map<String, dynamic>))
              .toList();
        }
      }
      
      // 添加新的历史记录
      historyList.insert(0, history);
      
      // 限制历史记录数量，最多保存50条
      if (historyList.length > 50) {
        historyList = historyList.sublist(0, 50);
      }
      
      // 保存到文件
      final jsonString = jsonEncode(historyList.map((h) => h.toJson()).toList());
      await file.writeAsString(jsonString);
    } catch (e) {
      print('保存历史记录失败: $e');
    }
  }
  
  /// 获取所有历史记录
  Future<List<LinkHistory>> getHistoryList() async {
    try {
      final filePath = await _getFilePath();
      final file = File(filePath);
      
      if (await file.exists()) {
        final content = await file.readAsString();
        if (content.isNotEmpty) {
          final jsonList = jsonDecode(content) as List;
          return jsonList
              .map((json) => LinkHistory.fromJson(json as Map<String, dynamic>))
              .toList();
        }
      }
      
      return [];
    } catch (e) {
      print('获取历史记录失败: $e');
      return [];
    }
  }
  
  /// 删除指定历史记录
  Future<void> deleteHistory(String id) async {
    try {
      final filePath = await _getFilePath();
      final file = File(filePath);
      
      if (await file.exists()) {
        final content = await file.readAsString();
        if (content.isNotEmpty) {
          final jsonList = jsonDecode(content) as List;
          final historyList = jsonList
              .map((json) => LinkHistory.fromJson(json as Map<String, dynamic>))
              .toList();
          
          // 过滤掉要删除的历史记录
          final updatedList = historyList.where((h) => h.id != id).toList();
          
          // 保存到文件
          final jsonString = jsonEncode(updatedList.map((h) => h.toJson()).toList());
          await file.writeAsString(jsonString);
        }
      }
    } catch (e) {
      print('删除历史记录失败: $e');
    }
  }
  
  /// 清空所有历史记录
  Future<void> clearHistory() async {
    try {
      final filePath = await _getFilePath();
      final file = File(filePath);
      
      if (await file.exists()) {
        await file.writeAsString('[]');
      }
    } catch (e) {
      print('清空历史记录失败: $e');
    }
  }
}
