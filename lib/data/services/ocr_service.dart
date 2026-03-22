class OCRResult {
  final String text;
  final List<OCRStructuredData> structuredData;
  final double confidence;
  final DateTime timestamp;

  const OCRResult({
    required this.text,
    this.structuredData = const [],
    this.confidence = 0.0,
    required this.timestamp,
  });
}

class OCRStructuredData {
  final List<DateTime> dates;
  final List<String> amounts;
  final List<String> ticketNumbers;
  final List<String> names;
  final List<String> addresses;

  const OCRStructuredData({
    this.dates = const [],
    this.amounts = const [],
    this.ticketNumbers = const [],
    this.names = const [],
    this.addresses = const [],
  });
}

abstract class OCRService {
  Future<bool> isModelDownloaded();
  Future<void> downloadModel(void Function(double progress)? onProgress);
  Future<OCRResult> recognizeLocal(String imagePath);
  Future<OCRResult> recognizeCloud(String imagePath);
  Future<OCRResult> recognize(String imagePath, {bool preferLocal = true});
  Future<List<String>> recommendTags(String text);
  Future<OCRStructuredData> extractStructuredData(String text);
  String get modelVersion;
}

class OCRException implements Exception {
  final String message;
  final String? code;

  const OCRException(this.message, {this.code});

  @override
  String toString() => 'OCRException: $message';
}

class ModelDownloadException extends OCRException {
  const ModelDownloadException(super.message);
}

class RecognitionException extends OCRException {
  const RecognitionException(super.message);
}
