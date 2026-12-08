import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/emergency_contact.dart';
import '../providers/contacts_provider.dart';
import '../services/call_service.dart';
import '../theme/app_theme.dart';
import '../widgets/section_card.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  Future<void> _addContact(BuildContext context) async {
    final ContactsProvider provider = context.read<ContactsProvider>();
    if (!provider.canAddMore) {
      _snack(context, 'You can save up to 5 personal contacts.');
      return;
    }
    final _ContactDraft? draft = await showDialog<_ContactDraft>(
      context: context,
      builder: (BuildContext ctx) => const _ContactDialog(
        title: 'Add emergency contact',
        actionLabel: 'Add contact',
      ),
    );
    if (draft == null) return;
    await provider.addContact(name: draft.name, phone: draft.phone);
    if (context.mounted) _snack(context, '${draft.name} added.');
  }

  Future<void> _editContact(
      BuildContext context, EmergencyContact contact) async {
    final _ContactDraft? draft = await showDialog<_ContactDraft>(
      context: context,
      builder: (BuildContext ctx) => _ContactDialog(
        title: 'Edit contact',
        actionLabel: 'Save changes',
        initialName: contact.name,
        initialPhone: contact.phone,
      ),
    );
    if (draft == null) return;
    await context
        .read<ContactsProvider>()
        .updateContact(contact, draft.name, draft.phone);
  }

  Future<void> _deleteContact(
      BuildContext context, EmergencyContact contact) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Remove contact?'),
        content: Text(
          '${contact.name} will no longer receive your SOS messages.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await context.read<ContactsProvider>().removeContact(contact);
    if (context.mounted) _snack(context, '${contact.name} removed.');
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ContactsProvider provider = context.watch<ContactsProvider>();

    return Scaffold(
      backgroundColor: AppColors.blush,
      appBar: AppBar(
        title: const Text(
          'Emergency Contacts',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: <Widget>[
          SectionCard(
            title: 'Who gets the SOS',
            subtitle: 'The SMS goes to your personal contacts. Helplines are '
                'always listed so you can call them in one tap.',
            child: Row(
              children: <Widget>[
                _CountChip(
                  value: '${provider.personalContacts.length}',
                  label: 'of ${ContactsProvider.maxPersonalContacts} saved',
                ),
                const SizedBox(width: 10),
                _CountChip(
                  value: '${provider.helplines.length}',
                  label: 'helplines',
                ),
                const Spacer(),
                Icon(
                  provider.canAddMore
                      ? Icons.check_circle_rounded
                      : Icons.info_rounded,
                  size: 18,
                  color: provider.canAddMore
                      ? AppColors.success
                      : AppColors.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _SectionLabel('Helplines (always available)'),
          const SizedBox(height: 8),
          ...provider.helplines.map(
            (EmergencyContact contact) => _ContactTile(
              contact: contact,
              onTap: () => _callContact(context, contact),
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel(
            'My contacts (${provider.personalContacts.length}/'
            '${ContactsProvider.maxPersonalContacts})',
          ),
          const SizedBox(height: 8),
          if (provider.personalContacts.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: const Column(
                children: <Widget>[
                  Icon(Icons.person_add_alt_1_rounded,
                      size: 26, color: AppColors.red),
                  SizedBox(height: 8),
                  Text(
                    'No personal contacts yet',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Add a family member or friend. Up to 5 numbers get the '
                    'SOS SMS, and the first one is called automatically.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11.5, color: AppColors.muted, height: 1.4),
                  ),
                ],
              ),
            )
          else
            ...provider.personalContacts.map(
              (EmergencyContact contact) => _ContactTile(
                contact: contact,
                onTap: () => _callContact(context, contact),
                onEdit: () => _editContact(context, contact),
                onDelete: () => _deleteContact(context, contact),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: provider.canAddMore ? () => _addContact(context) : null,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(
              provider.canAddMore
                  ? 'Add contact (${provider.remainingSlots} left)'
                  : 'Maximum 5 contacts reached',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _callContact(
      BuildContext context, EmergencyContact contact) async {
    try {
      await CallService.directCall(contact.phone);
    } catch (e) {
      if (context.mounted) _snack(context, 'Could not call: $e');
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: AppColors.muted,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: AppColors.red,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.contact,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final EmergencyContact contact;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: contact.isFixed ? AppColors.blush : AppColors.softPink,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              contact.isFixed ? Icons.local_police_rounded : Icons.person,
              size: 18,
              color: contact.isFixed ? AppColors.muted : AppColors.red,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        contact.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (contact.isFixed) ...<Widget>[
                      const SizedBox(width: 6),
                      const Icon(Icons.lock_rounded,
                          size: 12, color: AppColors.muted),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  contact.label.isEmpty
                      ? contact.phone
                      : '${contact.phone}  ·  ${contact.label}',
                  style: const TextStyle(
                      fontSize: 11.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onTap,
            icon: const Icon(Icons.call_rounded, size: 18),
            color: AppColors.red,
            tooltip: 'Call ${contact.name}',
          ),
          if (onEdit != null)
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 17),
              color: AppColors.muted,
              tooltip: 'Edit',
            ),
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              color: AppColors.deepRed,
              tooltip: 'Remove',
            ),
        ],
      ),
    );
  }
}

class _ContactDraft {
  const _ContactDraft({required this.name, required this.phone});

  final String name;
  final String phone;
}

class _ContactDialog extends StatefulWidget {
  const _ContactDialog({
    required this.title,
    required this.actionLabel,
    this.initialName = '',
    this.initialPhone = '',
  });

  final String title;
  final String actionLabel;
  final String initialName;
  final String initialPhone;

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.initialName);
  late final TextEditingController _phone =
      TextEditingController(text: widget.initialPhone);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _ContactDraft(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        widget.title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (String? v) => (v == null || v.trim().isEmpty)
                  ? 'Enter a name'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: '+91 98765 43210',
              ),
              validator: (String? v) {
                final String value = (v ?? '').trim();
                if (value.isEmpty) return 'Enter a phone number';
                if (!RegExp(r'^[+]?[0-9 \-]{3,16}$').hasMatch(value)) {
                  return 'Digits only, with an optional + prefix';
                }
                if (value.replaceAll(RegExp(r'[^0-9]'), '').length < 3) {
                  return 'Number is too short';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _submit, child: Text(widget.actionLabel)),
      ],
    );
  }
}
