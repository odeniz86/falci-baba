import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/fal_focus.dart';
import '../models/relationship_status.dart';
import '../state/app_state.dart';
import '../widgets/coffee_background.dart';
import '../widgets/primary_cta.dart';

class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({super.key});

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _birthYear;
  late final TextEditingController _intention;
  FalFocus _focus = FalFocus.genel;
  RelationshipStatus _relationship = RelationshipStatus.alone;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppState>().profile;
    _name = TextEditingController(text: profile?.name ?? '');
    _birthYear = TextEditingController(
      text: profile?.birthYear?.toString() ?? '',
    );
    _intention = TextEditingController(text: profile?.intention ?? '');
    _focus = profile?.focus ?? FalFocus.genel;
    _relationship = profile?.relationship ?? RelationshipStatus.alone;
  }

  @override
  void dispose() {
    _name.dispose();
    _birthYear.dispose();
    _intention.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final yearText = _birthYear.text.trim();
    await context.read<AppState>().saveProfile(
          name: _name.text,
          birthYear: yearText.isEmpty ? null : int.tryParse(yearText),
          focus: _focus,
          intention: _intention.text,
          relationship: _relationship,
        );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fal bağlamı')),
      body: CoffeeBackground(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Adın ve tercihlerine göre falını daha samimi yazarız; sadece sana özel kalsın diye.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Adın'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Adını yaz' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _birthYear,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                decoration: const InputDecoration(
                  labelText: 'Doğum yılı (isteğe bağlı)',
                ),
              ),
              const SizedBox(height: 16),
              Text('İlişki durumum',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: RelationshipStatus.values.map((r) {
                  return ChoiceChip(
                    label: Text(r.label),
                    selected: _relationship == r,
                    onSelected: (_) => setState(() => _relationship = r),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text('Fal odağı', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: FalFocus.values.map((f) {
                  return ChoiceChip(
                    label: Text(f.label),
                    selected: _focus == f,
                    onSelected: (_) => setState(() => _focus = f),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _intention,
                maxLines: 3,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'Kısa niyet / soru (isteğe bağlı)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              PrimaryCta(
                label: 'Kaydet',
                icon: Icons.check_rounded,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
