import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../providers/profile_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/section_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const List<String> _bloodGroups = <String>[
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _height;
  late final TextEditingController _address;
  late final TextEditingController _medical;
  String _bloodGroup = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final UserProfile profile = context.read<ProfileProvider>().profile;
    _name = TextEditingController(text: profile.fullName);
    _age = TextEditingController(text: profile.age);
    _height = TextEditingController(text: profile.height);
    _address = TextEditingController(text: profile.address);
    _medical = TextEditingController(text: profile.medicalInfo);
    _bloodGroup = profile.bloodGroup;
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _height.dispose();
    _address.dispose();
    _medical.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await context.read<ProfileProvider>().save(
          UserProfile(
            fullName: _name.text.trim(),
            age: _age.text.trim(),
            height: _height.text.trim(),
            bloodGroup: _bloodGroup,
            address: _address.text.trim(),
            medicalInfo: _medical.text.trim(),
          ),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Profile saved. It will be sent with every SOS.'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final UserProfile saved = context.watch<ProfileProvider>().profile;

    return Scaffold(
      backgroundColor: AppColors.blush,
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFFFF7A8B), AppColors.red],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white.withOpacity(0.22),
                    child: Text(
                      saved.fullName.trim().isEmpty
                          ? '?'
                          : saved.fullName.trim()[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          saved.fullName.trim().isEmpty
                              ? 'Your details'
                              : saved.fullName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          saved.isComplete
                              ? 'Sent automatically in every SOS SMS'
                              : 'Complete this so help knows who you are',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Personal details',
              subtitle: 'Included in the emergency SMS exactly as written here.',
              child: Column(
                children: <Widget>[
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Full name',
                      prefixIcon: Icon(Icons.person_outline, size: 19),
                    ),
                    validator: (String? value) {
                      if (value == null || value.trim().length < 2) {
                        return 'Please enter your full name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextFormField(
                          controller: _age,
                          keyboardType: TextInputType.number,
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Age',
                            suffixText: 'yrs',
                          ),
                          validator: (String? value) {
                            final int? age = int.tryParse(value ?? '');
                            if (age == null || age < 1 || age > 120) {
                              return 'Enter a valid age';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _height,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Height',
                            hintText: "5'4\"",
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _address,
                    minLines: 2,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Home address',
                      alignLabelWithHint: true,
                    ),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Address helps people reach you';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _medical,
                    minLines: 2,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Important medical information',
                      hintText: 'Allergies, conditions, medication...',
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Blood group',
              subtitle: 'Critical for anyone helping you on the spot.',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _bloodGroups.map((String group) {
                  final bool selected = _bloodGroup == group;
                  return ChoiceChip(
                    label: Text(group),
                    selected: selected,
                    onSelected: (_) => setState(
                      () => _bloodGroup = selected ? '' : group,
                    ),
                    selectedColor: AppColors.red,
                    backgroundColor: AppColors.blush,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppColors.ink,
                    ),
                    side: BorderSide(
                      color: selected ? AppColors.red : AppColors.line,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save profile'),
            ),
          ],
        ),
      ),
    );
  }
}
