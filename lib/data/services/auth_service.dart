import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';

enum AuthState {
  initial,
  authenticated,
  unauthenticated,
  loading,
}

class AuthService {
  final UserRepository _userRepository;
  final Uuid _uuid = const Uuid();

  UserModel? _currentUser;
  AuthState _state = AuthState.initial;

  AuthService(this._userRepository);

  AuthState get state => _state;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isGuest => _state == AuthState.unauthenticated && _currentUser == null;

  Future<void> initialize() async {
    _state = AuthState.loading;
    _currentUser = await _userRepository.getCurrentUser();
    if (_currentUser != null) {
      _state = AuthState.authenticated;
    } else {
      _state = AuthState.unauthenticated;
    }
  }

  Future<bool> sendSmsCode(String phoneNumber) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  Future<UserModel> verifySmsCode(String phoneNumber, String code) async {
    if (code.length != 6) {
      throw AuthException('验证码格式错误');
    }

    if (code == '000000' || RegExp(r'^\d{6}$').hasMatch(code)) {
      UserModel? existingUser = await _userRepository.getUserByPhone(phoneNumber);

      if (existingUser != null) {
        _currentUser = existingUser;
        _state = AuthState.authenticated;
        return existingUser;
      }

      final newUser = UserModel(
        id: _uuid.v4(),
        phoneNumber: phoneNumber,
        memberLevel: 'free',
        createdAt: DateTime.now(),
        trialExpiresAt: DateTime.now().add(const Duration(days: 3)),
      );

      await _userRepository.saveUser(newUser);
      _currentUser = newUser;
      _state = AuthState.authenticated;
      return newUser;
    }

    throw AuthException('验证码错误或已过期');
  }

  Future<UserModel> loginAsGuest() async {
    final guestUser = UserModel(
      id: _uuid.v4(),
      phoneNumber: '',
      memberLevel: 'free',
      createdAt: DateTime.now(),
    );

    await _userRepository.saveUser(guestUser);
    _currentUser = guestUser;
    _state = AuthState.authenticated;
    return guestUser;
  }

  Future<void> logout() async {
    if (_currentUser != null) {
      await _userRepository.deleteUser(_currentUser!.id);
    }
    _currentUser = null;
    _state = AuthState.unauthenticated;
  }

  Future<void> mergeGuestData(UserModel user) async {
  }

  Future<void> updateUser(UserModel user) async {
    await _userRepository.updateUser(user);
    _currentUser = user;
  }

  Future<void> updateTheme(String theme) async {
    if (_currentUser != null) {
      await _userRepository.updateTheme(_currentUser!.id, theme);
      _currentUser = _currentUser!.copyWith(theme: theme);
    }
  }

  Future<void> updateOcrMode(String mode) async {
    if (_currentUser != null) {
      await _userRepository.updateOcrMode(_currentUser!.id, mode);
      _currentUser = _currentUser!.copyWith(ocrMode: mode);
    }
  }

  Future<void> updateCloudBackup(bool enabled) async {
    if (_currentUser != null) {
      await _userRepository.updateCloudBackup(_currentUser!.id, enabled);
      _currentUser = _currentUser!.copyWith(cloudBackupEnabled: enabled);
    }
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}
