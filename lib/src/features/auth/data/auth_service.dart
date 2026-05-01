import '../../../core/storage/secure_session_storage.dart';
import 'auth_models.dart';

class AuthService {
  AuthService(this._storage);

  static const String testOtp = '123456';

  final SecureSessionStorage _storage;

  String _activeOtp = '';
  DateTime? _otpExpiresAt;

  Future<DriverSession?> restoreSession() async {
    final raw = await _storage.read();
    if (raw == null) return null;
    final session = DriverSession.fromJson(raw);
    if (!session.rememberMe) return null;
    return session;
  }

  Future<void> saveSession(DriverSession session) async {
    await _storage.save(session.toJson());
  }

  Future<void> logout() async {
    await _storage.clear();
  }

  String generateOtp() {
    _activeOtp = testOtp;
    _otpExpiresAt = DateTime.now().add(const Duration(minutes: 10));
    return _activeOtp;
  }

  bool verifyOtp(String otp) {
    if (_otpExpiresAt == null || DateTime.now().isAfter(_otpExpiresAt!)) {
      return false;
    }
    return otp == _activeOtp;
  }

  DateTime? get otpExpiresAt => _otpExpiresAt;
}
