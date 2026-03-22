import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

abstract class PrivacyBoxService {
  Future<bool> isEnabled();
  Future<void> enable(String password);
  Future<void> disable();
  Future<bool> verifyPassword(String password);
  Future<bool> hasPassword();
  Future<String> encryptImage(String imagePath);
  Future<String> decryptImage(String encryptedPath);
  Future<void> setAntiScreenshot(bool enabled);
  Future<bool> isAntiScreenshotEnabled();
}

class PrivacyBoxServiceImpl implements PrivacyBoxService {
  String? _passwordHash;
  bool _antiScreenshotEnabled = false;

  @override
  Future<bool> isEnabled() async {
    return _passwordHash != null;
  }

  @override
  Future<void> enable(String password) async {
    if (password.length < 6) {
      throw PrivacyBoxException('密码长度至少为 6 位');
    }
    _passwordHash = _hashPassword(password);
  }

  @override
  Future<void> disable() async {
    _passwordHash = null;
    _antiScreenshotEnabled = false;
  }

  @override
  Future<bool> verifyPassword(String password) async {
    if (_passwordHash == null) return true;
    return _hashPassword(password) == _passwordHash;
  }

  @override
  Future<bool> hasPassword() async {
    return _passwordHash != null;
  }

  @override
  Future<String> encryptImage(String imagePath) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw PrivacyBoxException('图片文件不存在');
    }

    final bytes = await file.readAsBytes();
    final encrypted = _simpleEncrypt(bytes, _passwordHash ?? 'default');

    final encryptedPath = '${imagePath}.encrypted';
    final encryptedFile = File(encryptedPath);
    await encryptedFile.writeAsBytes(encrypted);

    return encryptedPath;
  }

  @override
  Future<String> decryptImage(String encryptedPath) async {
    final file = File(encryptedPath);
    if (!await file.exists()) {
      throw PrivacyBoxException('加密文件不存在');
    }

    final encrypted = await file.readAsBytes();
    final decrypted = _simpleDecrypt(encrypted, _passwordHash ?? 'default');

    final decryptedPath = encryptedPath.replaceAll('.encrypted', '.decrypted');
    final decryptedFile = File(decryptedPath);
    await decryptedFile.writeAsBytes(decrypted);

    return decryptedPath;
  }

  @override
  Future<void> setAntiScreenshot(bool enabled) async {
    _antiScreenshotEnabled = enabled;
  }

  @override
  Future<bool> isAntiScreenshotEnabled() async {
    return _antiScreenshotEnabled;
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Uint8List _simpleEncrypt(Uint8List data, String key) {
    final keyBytes = utf8.encode(key);
    final keyHash = sha256.convert(keyBytes).bytes;
    final result = Uint8List(data.length);
    for (var i = 0; i < data.length; i++) {
      result[i] = data[i] ^ keyHash[i % keyHash.length];
    }
    return result;
  }

  Uint8List _simpleDecrypt(Uint8List data, String key) {
    return _simpleEncrypt(data, key);
  }
}

class PrivacyBoxException implements Exception {
  final String message;
  const PrivacyBoxException(this.message);

  @override
  String toString() => message;
}
