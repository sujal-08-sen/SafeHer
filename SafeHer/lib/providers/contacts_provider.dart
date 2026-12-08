import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/emergency_contact.dart';
import '../services/preferences_service.dart';

class ContactsProvider extends ChangeNotifier {
  ContactsProvider(this._prefs);

  static const int maxPersonalContacts = 5;

  final PreferencesService _prefs;
  List<EmergencyContact> _personal = <EmergencyContact>[];

  /// Pre-loaded helplines first, then the user's own contacts.
  List<EmergencyContact> get helplines => EmergencyContact.helplines;

  List<EmergencyContact> get personalContacts => List.unmodifiable(_personal);

  List<EmergencyContact> get allContacts =>
      <EmergencyContact>[...EmergencyContact.helplines, ..._personal];

  bool get canAddMore => _personal.length < maxPersonalContacts;

  int get remainingSlots => maxPersonalContacts - _personal.length;

  void load() {
    final Map<String, dynamic>? json =
        _prefs.getJson(PreferencesService.kContacts);
    final List<dynamic>? list = json == null ? null : json['personal'] as List<dynamic>?;
    if (list != null) {
      _personal = list
          .whereType<Map<String, dynamic>>()
          .map(EmergencyContact.fromJson)
          .toList();
      notifyListeners();
    }
  }

  Future<void> _persist() => _prefs.setJson(
        PreferencesService.kContacts,
        <String, dynamic>{'personal': _personal.map((c) => c.toJson()).toList()},
      );

  Future<bool> addContact({required String name, required String phone}) async {
    if (!canAddMore) return false;
    _personal = <EmergencyContact>[
      ..._personal,
      EmergencyContact(
        id: 'c-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(999)}',
        name: name.trim(),
        phone: phone.trim(),
      ),
    ];
    await _persist();
    notifyListeners();
    return true;
  }

  Future<void> updateContact(
      EmergencyContact contact, String name, String phone) async {
    if (contact.isFixed) return;
    _personal = _personal
        .map((c) => c.id == contact.id
            ? c.copyWith(name: name.trim(), phone: phone.trim())
            : c)
        .toList();
    await _persist();
    notifyListeners();
  }

  Future<void> removeContact(EmergencyContact contact) async {
    if (contact.isFixed) return;
    _personal = _personal.where((c) => c.id != contact.id).toList();
    await _persist();
    notifyListeners();
  }
}
