import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/preferences_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._prefs);

  final PreferencesService _prefs;
  UserProfile _profile = const UserProfile();

  UserProfile get profile => _profile;

  void load() {
    final Map<String, dynamic>? json = _prefs.getJson(PreferencesService.kProfile);
    if (json != null) {
      _profile = UserProfile.fromJson(json);
      notifyListeners();
    }
  }

  Future<void> save(UserProfile profile) async {
    _profile = profile;
    await _prefs.setJson(PreferencesService.kProfile, profile.toJson());
    notifyListeners();
  }
}
