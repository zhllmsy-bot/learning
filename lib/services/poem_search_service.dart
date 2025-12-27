import 'package:flutter/foundation.dart';
import 'package:learn/database/database_helper.dart';

import '../models/article.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PoemSearchService {
  // 豆包API相关配置
  static const String _doubaoApiKey =
      '62f0940b-eaa8-40bc-8b59-0856a5daef1a'; // 替换为你的豆包API密钥
  static const String _doubaoApiUrl =
      'https://ark.cn-beijing.volces.com/api/v3/chat/completions';

  // 搜索古诗
  static Future<List<Article>> searchPoems(
    String keyword, {
    int limit = 5,
  }) async {
    try {
      // 调用豆包API搜索古诗
      final poemList = await _searchPoemsFromDoubao(keyword, limit);

      debugPrint('搜索古诗API返回结果: $poemList');

      // 转换为Article对象列表
      return poemList
          .map(
            (poemInfo) => Article(
              title: poemInfo['title'],
              content: poemInfo['content'],
              author: poemInfo['author'],
              type: ArticleType.poem,
              difficulty: 1, // 默认难度，可根据实际情况调整
              ageGroup: AgeGroup.primary, // 默认年龄组，可根据实际情况调整
              createdAt: DateTime.now(),
            ),
          )
          .toList();
    } catch (e) {
      // 使用GetX的日志工具替代print
      // Get.log('搜索古诗失败: $e');
      return [];
    }
  }

  // 调用豆包API搜索古诗
  static Future<List<Map<String, dynamic>>> _searchPoemsFromDoubao(
    String keyword,
    int limit,
  ) async {
    final response = await http.post(
      Uri.parse(_doubaoApiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_doubaoApiKey',
      },
      body: json.encode({
        'model': 'doubao-seed-1-6-251015', // 选择合适的豆包模型
        'messages': [
          {
            'role': 'user',
            'content':
                '请搜索古诗：$keyword，最多返回$limit首。返回格式必须为纯JSON数组，不要包含任何其他文字说明。每个元素包含title（标题）、author（作者）、content（内容）三个字段。\n\nJSON格式示例：\n[\n  {\n    "title": "静夜思",\n    "author": "李白",\n    "content": "床前明月光，疑是地上霜。举头望明月，低头思故乡。"\n  },\n  {\n    "title": "春晓",\n    "author": "孟浩然",\n    "content": "春眠不觉晓，处处闻啼鸟。夜来风雨声，花落知多少。"\n  }\n]',
          },
        ],
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      try {
        final responseData = json.decode(response.body);
        final content = responseData['choices'][0]['message']['content'];
        final decoded = json.decode(content) as List;
        return decoded.map((item) => item as Map<String, dynamic>).toList();
      } catch (e) {
        throw Exception('Failed to parse Doubao API response: $e');
      }
    } else {
      throw Exception('Failed to call Doubao API: ${response.statusCode}');
    }
  }

  // 搜索并存储唐诗三百首到本地数据库
  static Future<void> fetchAndStoreTangPoetry() async {
    try {
      // 调用豆包API获取唐诗三百首
      final tangPoetryList = await _getTangPoetryFromDoubao();

      // 将唐诗列表插入到数据库
      final dbHelper = DatabaseHelper.instance;

      // 先清空现有数据（可选，根据需求）
      // await dbHelper.deleteAllArticles();

      // 批量插入唐诗
      await dbHelper.batchInsertArticles(tangPoetryList);

      // 使用GetX的日志工具替代print
      // Get.log('唐诗三百首已成功写入本地数据库');
    } catch (e) {
      // 使用GetX的日志工具替代print
      // Get.log('写入数据库失败: $e');
      // 可以添加错误处理逻辑
    }
  }

  // 从豆包API获取唐诗三百首
  static Future<List<Article>> _getTangPoetryFromDoubao() async {
    final response = await http.post(
      Uri.parse(_doubaoApiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_doubaoApiKey',
      },
      body: json.encode({
        'model': 'doubao-pro', // 选择合适的豆包模型
        'messages': [
          {
            'role': 'user',
            'content':
                '请提供完整的唐诗三百首，每首诗包含标题、作者和内容。返回格式必须为纯JSON数组，不要包含任何其他文字说明。每个元素包含title（标题）、author（作者）、content（内容）三个字段。\n\nJSON格式示例：\n[\n  {\n    "title": "静夜思",\n    "author": "李白",\n    "content": "床前明月光，疑是地上霜。举头望明月，低头思故乡。"\n  },\n  {\n    "title": "春晓",\n    "author": "孟浩然",\n    "content": "春眠不觉晓，处处闻啼鸟。夜来风雨声，花落知多少。"\n  }\n]',
          },
        ],
        'temperature': 0.1, // 降低随机性，确保结果更准确
        'max_tokens': 8192, // 增加最大token数，确保能返回完整内容
      }),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      final content = responseData['choices'][0]['message']['content'];

      // 解析JSON内容
      final poetryList = json.decode(content) as List<dynamic>;

      // 转换为Article对象列表
      return poetryList
          .map(
            (poem) => Article(
              title: poem['title'],
              content: poem['content'],
              author: poem['author'],
              type: ArticleType.poem,
              difficulty: 2, // 默认难度为2
              ageGroup: AgeGroup.junior, // 默认适合初中
              createdAt: DateTime.now(),
            ),
          )
          .toList();
    } else {
      throw Exception('Failed to call Doubao API: ${response.statusCode}');
    }
  }
}
