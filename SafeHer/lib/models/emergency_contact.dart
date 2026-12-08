/// A phone number that is alerted when SOS is triggered.
///
/// [isFixed] contacts are the national helplines. They are pre-loaded,
/// always present and cannot be edited or deleted by the user.
class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    this.isFixed = false,
    this.label = '',
  });

  final String id;
  final String name;
  final String phone;
  final bool isFixed;
  final String label;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'phone': phone,
        'isFixed': isFixed,
        'label': label,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(
        id: (json['id'] as String?) ?? '',
        name: (json['name'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
        isFixed: (json['isFixed'] as bool?) ?? false,
        label: (json['label'] as String?) ?? '',
      );

  EmergencyContact copyWith({String? name, String? phone}) =>
      EmergencyContact(
        id: id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        isFixed: isFixed,
        label: label,
      );

  static const List<EmergencyContact> helplines = <EmergencyContact>[
    EmergencyContact(
        id: 'helpline-112',
        name: 'National Emergency',
        phone: '112',
        isFixed: true,
        label: 'All emergencies'),
    EmergencyContact(
        id: 'helpline-100',
        name: 'Police',
        phone: '100',
        isFixed: true,
        label: 'Police control room'),
    EmergencyContact(
        id: 'helpline-1091',
        name: 'Women Helpline',
        phone: '1091',
        isFixed: true,
        label: 'Women in distress'),
    EmergencyContact(
        id: 'helpline-181',
        name: 'Women Helpline (181)',
        phone: '181',
        isFixed: true,
        label: 'Women & child helpline'),
  ];
}
