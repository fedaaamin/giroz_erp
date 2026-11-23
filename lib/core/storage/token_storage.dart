import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// JWT + refresh token store (secure disk + in-memory cache).
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ?? const FlutterSecureStorage(aOptions: AndroidOptions());

  static const _accessKey = 'hr_access_token';
  static const _refreshKey = 'hr_refresh_token';
  static const _expiresKey = 'hr_token_expires_at';
  static const _companyKey = 'hr_company_id';
  static const _baseUrlKey = 'hr_base_url';

  final FlutterSecureStorage _storage;
  String? _accessToken;
  String? _refreshToken;
  DateTime? _expiresAt;
  String? _companyId;
  String? _baseUrl;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  DateTime? get expiresAt => _expiresAt;
  String? get companyId => _companyId;
  String? get baseUrl => _baseUrl;
  bool get hasToken => (_accessToken ?? '').isNotEmpty;

  /// Missing expiry stays valid so demo sessions without `ExpiresAt` still restore.
  bool get isExpired {
    final at = _expiresAt;
    if (at == null) return false;
    return DateTime.now().isAfter(at);
  }

  Future<void> load() async {
    _accessToken = await _storage.read(key: _accessKey);
    _refreshToken = await _storage.read(key: _refreshKey);
    final expiresRaw = await _storage.read(key: _expiresKey);
    _expiresAt = expiresRaw == null ? null : DateTime.tryParse(expiresRaw);
    _companyId = await _storage.read(key: _companyKey);
    _baseUrl = await _storage.read(key: _baseUrlKey);
  }

  Future<void> save({
    required String accessToken,
    String? refreshToken,
    DateTime? expiresAt,
    String? companyId,
    String? baseUrl,
    bool persist = true,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _expiresAt = expiresAt;
    if (companyId != null && companyId.isNotEmpty) {
      _companyId = companyId;
    }
    if (baseUrl != null && baseUrl.isNotEmpty) {
      _baseUrl = _normalize(baseUrl);
    }

    if (!persist) return;

    await _storage.write(key: _accessKey, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshKey, value: refreshToken);
    }
    if (expiresAt != null) {
      await _storage.write(
        key: _expiresKey,
        value: expiresAt.toIso8601String(),
      );
    }
    if (_companyId != null && _companyId!.isNotEmpty) {
      await _storage.write(key: _companyKey, value: _companyId);
    }
    if (_baseUrl != null && _baseUrl!.isNotEmpty) {
      await _storage.write(key: _baseUrlKey, value: _baseUrl);
    }
  }

  /// Keep CompanyId in memory (and optionally persist) without touching tokens.
  Future<void> setCompanyId(String companyId, {bool persist = false}) async {
    if (companyId.isEmpty) return;
    _companyId = companyId;
    if (persist) {
      await _storage.write(key: _companyKey, value: companyId);
    }
  }

  Future<void> setBaseUrl(String baseUrl, {bool persist = true}) async {
    if (baseUrl.isEmpty) return;
    _baseUrl = _normalize(baseUrl);
    if (persist) {
      await _storage.write(key: _baseUrlKey, value: _baseUrl);
    }
  }

  String _normalize(String url) {
    final trimmed = url.trim();
    return trimmed.endsWith('/') ? trimmed : '$trimmed/';
  }

  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    _expiresAt = null;
    _companyId = null;
    _baseUrl = null;
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _expiresKey);
    await _storage.delete(key: _companyKey);
    await _storage.delete(key: _baseUrlKey);
  }
}
