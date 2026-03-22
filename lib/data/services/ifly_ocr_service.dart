import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import '../services/ocr_service.dart';

class IFLYOCRService implements OCRService {
  final String _appId;
  final String _apiKey;
  final String _apiSecret;
  final String _ocrUrl;
  final bool _isEnabled;

  IFLYOCRService({
    required String appId,
    required String apiKey,
    required String apiSecret,
    String? ocrUrl,
  })  : _appId = appId,
        _apiKey = apiKey,
        _apiSecret = apiSecret,
        _ocrUrl = ocrUrl ?? 'https://api.xf-yun.com/ocr/api',
        _isEnabled = appId.isNotEmpty && apiKey.isNotEmpty && apiSecret.isNotEmpty;

  factory IFLYOCRService.fromEnv() {
    return IFLYOCRService(
      appId: const String.fromEnvironment('IFLYTEC_APP_ID', defaultValue: ''),
      apiKey: const String.fromEnvironment('IFLYTEC_API_KEY', defaultValue: ''),
      apiSecret: const String.fromEnvironment('IFLYTEC_API_SECRET', defaultValue: ''),
    );
  }

  @override
  Future<bool> isModelDownloaded() async {
    return _isEnabled;
  }

  @override
  Future<void> downloadModel(void Function(double)? onProgress) async {
    onProgress?.call(1.0);
  }

  @override
  Future<OCRResult> recognizeLocal(String imagePath) async {
    throw UnimplementedError('讯飞 OCR 是云端服务，请使用 recognizeCloud 方法');
  }

  @override
  Future<OCRResult> recognizeCloud(String imagePath) async {
    if (!_isEnabled) {
      throw const RecognitionException('讯飞 OCR 未配置，请检查环境变量');
    }

    final file = File(imagePath);
    if (!await file.exists()) {
      throw const RecognitionException('图片文件不存在');
    }

    try {
      final imageBytes = await file.readAsBytes();
      final base64Image = base64Encode(imageBytes);
      
      final result = await _sendRequest(base64Image);
      return _parseResult(result);
    } catch (e) {
      throw RecognitionException('讯飞 OCR 识别失败: $e');
    }
  }

  @override
  Future<OCRResult> recognize(String imagePath, {bool preferLocal = true}) async {
    return recognizeCloud(imagePath);
  }

  @override
  Future<List<String>> recommendTags(String text) async {
    return MockOCRService().recommendTags(text);
  }

  @override
  Future<OCRStructuredData> extractStructuredData(String text) async {
    return MockOCRService().extractStructuredData(text);
  }

  @override
  String get modelVersion => 'iflytek_cloud_v1.0';

  Future<Map<String, dynamic>> _sendRequest(String base64Image) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final params = _generateAuthParams(timestamp);
    
    final body = json.encode({
      'image': base64Image,
      'configure': {
        'templateSign': '',
        'selector': 'ALL',
      },
    });

    final HttpClient client = HttpClient();
    final uri = Uri.parse(_ocrUrl);
    final request = await client.postUrl(uri);

    request.headers.set('Content-Type', 'application/json');
    request.headers.set('X-App-Id', _appId);
    request.headers.set('X-Timestamp', timestamp);
    request.headers.set('X-Param-Sign', params['sign']!);

    request.write(body);
    
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    
    return json.decode(responseBody) as Map<String, dynamic>;
  }

  Map<String, String> _generateAuthParams(String timestamp) {
    final paramStr = json.encode({
      'app_id': _appId,
      'timestamp': timestamp,
    });
    
    final paramBase64 = base64Encode(utf8.encode(paramStr));
    
    final signStr = '$_appId$timestamp${utf8.encode(_apiSecret)}';
    final signDigest = md5.convert(utf8.encode(signStr));
    final sign = base64Encode(signDigest.bytes);
    
    return {
      'param': paramBase64,
      'sign': sign,
    };
  }

  OCRResult _parseResult(Map<String, dynamic> result) {
    final text = _extractText(result);
    final structuredData = _extractStructuredInfo(text);
    
    return OCRResult(
      text: text,
      structuredData: [structuredData],
      confidence: 0.95,
      timestamp: DateTime.now(),
    );
  }

  String _extractText(Map<String, dynamic> result) {
    final StringBuffer sb = StringBuffer();
    
    if (result['data'] != null) {
      final data = result['data'] as Map<String, dynamic>;
      if (data['text_regions'] != null) {
        final regions = data['text_regions'] as List;
        for (final region in regions) {
          if (region['lines'] != null) {
            final lines = region['lines'] as List;
            for (final line in lines) {
              if (line['text'] != null) {
                sb.writeln(line['text']);
              }
            }
          }
        }
      }
    }
    
    return sb.toString().trim();
  }

  OCRStructuredData _extractStructuredInfo(String text) {
    final dates = <DateTime>[];
    final amounts = <String>[];
    final ticketNumbers = <String>[];

    final dateRegex = RegExp(r'(\d{4}[-/年]\d{1,2}[-/月]\d{1,2})');
    for (final match in dateRegex.allMatches(text)) {
      try {
        final dateStr = match.group(0)!;
        dates.add(DateTime.parse(dateStr.replaceAll(RegExp(r'[-/年]'), '-')));
      } catch (_) {}
    }

    final amountRegex = RegExp(r'[¥￥]\s*(\d+(?:\.\d{2})?)|RMB\s*(\d+(?:\.\d{2})?)|\$\s*(\d+(?:\.\d{2})?)$');
    for (final match in amountRegex.allMatches(text)) {
      amounts.add(match.group(0)!);
    }

    final ticketRegex = RegExp(r'[A-Z]{2,}\d{6,}');
    for (final match in ticketRegex.allMatches(text)) {
      ticketNumbers.add(match.group(0)!);
    }

    return OCRStructuredData(
      dates: dates,
      amounts: amounts,
      ticketNumbers: ticketNumbers,
    );
  }
}
