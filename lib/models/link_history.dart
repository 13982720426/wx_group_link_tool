
import 'package:flutter/foundation.dart';

/// 链接历史记录模型
class LinkHistory {
  /// 唯一标识符
  final String id;
  
  /// 微信加群链接
  final String link;
  
  /// 解析结果
  final Map<String, dynamic> result;
  
  /// 原始数据
  final Map<String, dynamic>? rawData;
  
  /// 创建时间
  final DateTime createdAt;
  
  /// 构造函数
  LinkHistory({
    required this.id,
    required this.link,
    required this.result,
    this.rawData,
    required this.createdAt,
  });
  
  /// 从JSON创建实例
  factory LinkHistory.fromJson(Map<String, dynamic> json) {
    return LinkHistory(
      id: json['id'] as String,
      link: json['link'] as String,
      result: Map<String, dynamic>.from(json['result'] as Map),
      rawData: json.containsKey('rawData') && json['rawData'] != null 
          ? Map<String, dynamic>.from(json['rawData'] as Map) 
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
  
  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'link': link,
      'result': result,
      'rawData': rawData,
      'createdAt': createdAt.toIso8601String(),
    };
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LinkHistory &&
        other.id == id &&
        other.link == link &&
        mapEquals(other.result, result) &&
        other.createdAt == createdAt;
  }
  
  @override
  int get hashCode {
    return id.hashCode ^ link.hashCode ^ result.hashCode ^ createdAt.hashCode;
  }
}
