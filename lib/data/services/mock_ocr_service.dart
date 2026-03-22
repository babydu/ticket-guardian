import 'dart:io';
import 'ocr_service.dart';

class MockOCRService implements OCRService {
  bool _modelDownloaded = true;
  final String _modelVersion = '1.0.0';

  @override
  Future<bool> isModelDownloaded() async {
    return _modelDownloaded;
  }

  @override
  Future<void> downloadModel(void Function(double progress)? onProgress) async {
    for (int i = 0; i <= 100; i += 20) {
      await Future.delayed(const Duration(milliseconds: 200));
      onProgress?.call(i / 100);
    }
    _modelDownloaded = true;
  }

  @override
  Future<OCRResult> recognizeLocal(String imagePath) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw const RecognitionException('图片文件不存在');
    }

    await Future.delayed(const Duration(seconds: 1));

    final mockResults = [
      '北京故宫博物院\n门票\n成人票 ¥60\n参观日期：2024年01月15日\n订单号：PP123456789',
      '中华人民共和国机动车驾驶证\n姓名：张三\n证号：110101199001011234\n准驾车型：C1',
      '增值税电子普通发票\n发票代码：144031900110\n发票号码：12345678\n金额：¥299.00\n开票日期：2024年01月20日',
      '火车票\n出发站：北京南\n到达站：上海虹桥\n日期：2024年02月10日\n车次：G1\n座位：05车 012A',
    ];

    final selectedResult = mockResults[DateTime.now().second % mockResults.length];
    final structuredData = await extractStructuredData(selectedResult);

    return OCRResult(
      text: selectedResult,
      structuredData: [structuredData],
      confidence: 0.92,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<OCRResult> recognizeCloud(String imagePath) async {
    await Future.delayed(const Duration(seconds: 2));

    return OCRResult(
      text: '【云端识别】\n\n这是一张票据图片的 OCR 识别结果。\n云端识别提供更高的识别精度，\n适合复杂场景下的文字提取。\n\n识别时间：${DateTime.now().toString().substring(0, 19)}',
      structuredData: [],
      confidence: 0.97,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<OCRResult> recognize(String imagePath, {bool preferLocal = true}) async {
    if (preferLocal && _modelDownloaded) {
      try {
        return await recognizeLocal(imagePath);
      } catch (e) {
        return await recognizeCloud(imagePath);
      }
    } else {
      try {
        return await recognizeCloud(imagePath);
      } catch (e) {
        if (_modelDownloaded) {
          return await recognizeLocal(imagePath);
        }
        rethrow;
      }
    }
  }

  @override
  Future<List<String>> recommendTags(String text) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final tags = <String>[];
    final lowerText = text.toLowerCase();

    final tagKeywords = {
      '景区': ['景区', '博物院', '公园', '博物馆', '展览馆', 'tourist', 'park', 'museum'],
      '门票': ['门票', '票价', '入园', '参观', 'ticket', 'admission'],
      '发票': ['发票', '增值税', '开票', '发票代码', '发票号码', 'invoice'],
      '火车票': ['火车票', '高铁', '动车', '出发站', '到达站', '座位', 'train', 'railway'],
      '机票': ['航班', '登机牌', '机', 'flight', 'airline'],
      '身份证': ['身份证', '居民身份证', '证号', '出生', '性别', '民族', 'id card'],
      '驾驶证': ['驾驶证', '准驾', '驾照', 'driving license'],
      '银行卡': ['银行卡', '信用卡', '借记卡', 'bank card'],
      '社保卡': ['社保', '医保', '社会保障'],
      '收据': ['收据', '收款', 'receipt'],
      '会员卡': ['会员', 'VIP', '积分', 'member'],
      '购物小票': ['小票', '收款', '交易', 'receipt'],
    };

    for (final entry in tagKeywords.entries) {
      for (final keyword in entry.value) {
        if (lowerText.contains(keyword)) {
          if (!tags.contains(entry.key)) {
            tags.add(entry.key);
          }
          break;
        }
      }
    }

    if (RegExp(r'\d{4}[-/年]\d{1,2}[-/月]\d{1,2}').hasMatch(text)) {
      tags.add('含日期');
    }
    if (RegExp(r'[¥$￥]\s*\d+(\.\d{2})?').hasMatch(text)) {
      tags.add('含金额');
    }
    if (RegExp(r'\d{6,}').hasMatch(text)) {
      tags.add('含编号');
    }
    if (RegExp(r'[\u4e00-\u9fa5]{2,4}(街|路|巷|号|楼|层|室|中心|大厦|广场|超市|店)').hasMatch(text)) {
      tags.add('含地址');
    }
    if (RegExp(r'1[3-9]\d{9}').hasMatch(text)) {
      tags.add('含电话');
    }

    return tags;
  }

  @override
  Future<OCRStructuredData> extractStructuredData(String text) async {
    await Future.delayed(const Duration(milliseconds: 100));

    final dates = <DateTime>[];
    final amounts = <String>[];
    final ticketNumbers = <String>[];

    final datePatterns = [
      RegExp(r'(\d{4})[-/年](\d{1,2})[-/月](\d{1,2})'),
      RegExp(r'(\d{4})(\d{2})(\d{2})'),
    ];

    for (final pattern in datePatterns) {
      for (final match in pattern.allMatches(text)) {
        try {
          final dateStr = match.group(0)!;
          if (dateStr.length == 8) {
            final year = int.parse(dateStr.substring(0, 4));
            final month = int.parse(dateStr.substring(4, 6));
            final day = int.parse(dateStr.substring(6, 8));
            dates.add(DateTime(year, month, day));
          } else {
            final parts = dateStr.replaceAll(RegExp(r'[-/年]'), '').replaceAll('月', '').replaceAll('日', '');
            if (parts.length >= 8) {
              final year = int.parse(parts.substring(0, 4));
              final month = int.parse(parts.substring(4, 6));
              final day = int.parse(parts.substring(6, 8));
              dates.add(DateTime(year, month, day));
            }
          }
        } catch (e) {
        }
      }
    }

    final amountPatterns = [
      RegExp(r'[¥￥]\s*(\d+(?:\.\d{2})?)'),
      RegExp(r'RMB\s*(\d+(?:\.\d{2})?)'),
      RegExp(r'\$\s*(\d+(?:\.\d{2})?)'),
    ];

    for (final pattern in amountPatterns) {
      for (final match in pattern.allMatches(text)) {
        final amount = match.group(0)!;
        if (!amounts.contains(amount)) {
          amounts.add(amount);
        }
      }
    }

    final ticketPatterns = [
      RegExp(r'[A-Z]{2,}\d{6,}'),
      RegExp(r'\d{12,}'),
    ];

    for (final pattern in ticketPatterns) {
      for (final match in pattern.allMatches(text)) {
        final ticket = match.group(0)!;
        if (!ticketNumbers.contains(ticket)) {
          ticketNumbers.add(ticket);
        }
      }
    }

    return OCRStructuredData(
      dates: dates,
      amounts: amounts,
      ticketNumbers: ticketNumbers,
    );
  }

  @override
  String get modelVersion => _modelVersion;
}
