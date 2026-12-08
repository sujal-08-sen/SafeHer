import 'package:geolocator/geolocator.dart';

import '../models/user_profile.dart';
import '../utils/date_labels.dart';
import 'location_service.dart';

class EmergencyMessageBuilder {
  const EmergencyMessageBuilder._();

  /// The exact SMS body. Empty profile fields are skipped so the message
  /// never says "Name: " with nothing after it.
  static String build({
    required UserProfile profile,
    Position? position,
  }) {
    final String time = DateLabels.dateTime(DateTime.now());
    final List<String> lines = <String>[
      'SAFEHER SOS ALERT',
      'I am in danger. Please help me immediately!',
      '',
      if (profile.fullName.trim().isNotEmpty)
        'Name: ${profile.fullName.trim()}',
      if (profile.age.trim().isNotEmpty) 'Age: ${profile.age.trim()}',
      if (profile.height.trim().isNotEmpty)
        'Height: ${profile.height.trim()}',
      if (profile.bloodGroup.trim().isNotEmpty)
        'Blood Group: ${profile.bloodGroup.trim()}',
      if (profile.address.trim().isNotEmpty)
        'Address: ${profile.address.trim()}',
      if (profile.medicalInfo.trim().isNotEmpty)
        'Medical Info: ${profile.medicalInfo.trim()}',
      '',
      'Live Location: ${position == null ? 'Unavailable' : LocationService.mapsLink(position)}',
      'Time: $time',
      '',
      'Sent automatically by the SafeHer app.',
    ];
    return lines.join('\n');
  }
}
