import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/auth/data/models/user.dart';
import 'package:giroz_erp/features/profile/data/models/profile_password_change.dart';
import 'package:giroz_erp/features/profile/data/models/profile_personal_update.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';

class ProfileRepository {
  ProfileRepository(this._client);

  final ApiClient _client;

  /// Login still notifies profile storage. The page reads `GET /api/profile`.
  void syncFromAuth(User _) {}

  Future<UserProfile> getProfile() async {
    final res = await _client.get<Map<String, dynamic>>(ApiConfig.profile);
    final payload = ApiEnvelope.payload(_envelope(res.data));
    if (payload is! Map) {
      throw const ApiException(message: 'Empty profile response');
    }
    return UserProfile.fromJson(Map<String, dynamic>.from(payload));
  }

  Future<void> updatePersonal(ProfilePersonalUpdate update) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.profile,
      data: update.toJson(),
    );
    _envelope(res.data);
  }

  Future<void> changePassword(ProfilePasswordChange change) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.changePassword,
      data: change.toJson(),
    );
    _envelope(res.data);
  }

  Future<void> logout() async {}
}

Map<String, dynamic> _envelope(Map<String, dynamic>? body) {
  if (body == null) {
    throw const ApiException(message: 'Empty profile response');
  }
  final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
  if (!ApiEnvelope.isSuccess(envelope)) {
    throw ApiException(
      message: ApiEnvelope.messageOf(envelope, 'Empty profile response'),
    );
  }
  return envelope;
}
