import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/locale_support.dart';
import '../../core/providers/app_providers.dart';

class ProfileFormScreen extends ConsumerStatefulWidget {
  const ProfileFormScreen({super.key, this.profileId});

  final String? profileId;

  @override
  ConsumerState<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends ConsumerState<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  String _role = 'older_adult';
  String? _ageBracket = '60_69';
  String _preferredLocale = AppLocaleCodes.english;
  bool _largeTextEnabled = true;
  bool _initialized = false;
  bool _isSaving = false;

  bool get _isEditing => widget.profileId != null;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    if (_isEditing) {
      final existing = await ref
          .read(profileRepositoryProvider)
          .getProfileById(widget.profileId!);
      if (existing != null && mounted) {
        setState(() {
          _nameController.text = existing.displayName;
          _role = existing.role;
          _ageBracket = existing.ageBracket;
          _preferredLocale = existing.preferredLocale;
          _largeTextEnabled = existing.largeTextEnabled;
          _initialized = true;
        });
        return;
      }
    }

    if (mounted) {
      setState(() {
        _preferredLocale = ref.read(localeProvider).languageCode;
        _largeTextEnabled = ref.read(largeTextProvider);
        _initialized = true;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(profileRepositoryProvider);

    try {
      final name = _nameController.text.trim();
      if (_isEditing) {
        await repo.updateProfile(
          id: widget.profileId!,
          displayName: name,
          role: _role,
          ageBracket: _ageBracket,
          preferredLocale: _preferredLocale,
          largeTextEnabled: _largeTextEnabled,
        );
        if (ref.read(activeProfileIdProvider) == widget.profileId) {
          await ref.read(localeProvider.notifier).setLocale(_preferredLocale);
          await ref
              .read(largeTextProvider.notifier)
              .setEnabled(_largeTextEnabled);
        }
      } else {
        final newId = const Uuid().v4();
        await repo.createProfile(
          id: newId,
          displayName: name,
          role: _role,
          ageBracket: _ageBracket,
          preferredLocale: _preferredLocale,
          largeTextEnabled: _largeTextEnabled,
        );
        await ref.read(activeProfileIdProvider.notifier).selectProfile(newId);
        await ref.read(localeProvider.notifier).setLocale(_preferredLocale);
        await ref
            .read(largeTextProvider.notifier)
            .setEnabled(_largeTextEnabled);
      }

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.profileSavedMessage)));
        context.pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final roles = [
      (code: 'older_adult', label: l10n.roleOlderAdult),
      (code: 'caregiver', label: l10n.roleCaregiver),
      (code: 'researcher', label: l10n.roleResearcher),
    ];

    final ageBrackets = [
      (code: null, label: l10n.ageBracketNotSpecified),
      (code: 'under_60', label: l10n.ageBracketUnder60),
      (code: '60_69', label: l10n.ageBracket60To69),
      (code: '70_79', label: l10n.ageBracket70To79),
      (code: '80_plus', label: l10n.ageBracket80Plus),
    ];

    final languages = [
      (code: AppLocaleCodes.english, label: l10n.languageEnglish),
      (code: AppLocaleCodes.urdu, label: l10n.languageUrdu),
      (code: AppLocaleCodes.sindhi, label: l10n.languageSindhi),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editProfileTitle : l10n.newProfileTitle),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child:
                !_initialized
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.profileNameLabel,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _nameController,
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                hintText: l10n.profileNameHint,
                              ),
                              validator: (value) {
                                final trimmed = value?.trim() ?? '';
                                if (trimmed.length < 2) {
                                  return l10n.profileNameRequired;
                                }
                                if (trimmed.length > 40) {
                                  return l10n.profileNameTooLong;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            Text(
                              l10n.profileRoleLabel,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final item in roles)
                                  ChoiceChip(
                                    label: Text(item.label),
                                    selected: _role == item.code,
                                    selectedColor:
                                        YaadashtColors.primaryContainer,
                                    onSelected:
                                        (_) => setState(() => _role = item.code),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Text(
                              l10n.profileAgeBracketLabel,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final item in ageBrackets)
                                  ChoiceChip(
                                    label: Text(item.label),
                                    selected: _ageBracket == item.code,
                                    selectedColor:
                                        YaadashtColors.primaryContainer,
                                    onSelected:
                                        (_) => setState(
                                          () => _ageBracket = item.code,
                                        ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Text(
                              l10n.profileLanguageLabel,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final item in languages)
                                  ChoiceChip(
                                    label: Text(item.label),
                                    selected: _preferredLocale == item.code,
                                    selectedColor:
                                        YaadashtColors.primaryContainer,
                                    onSelected:
                                        (_) => setState(
                                          () => _preferredLocale = item.code,
                                        ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Card(
                              child: SwitchListTile(
                                title: Text(
                                  l10n.profileLargeTextLabel,
                                  style: theme.textTheme.titleMedium,
                                ),
                                subtitle: Text(
                                  l10n.profileLargeTextHint,
                                  style: theme.textTheme.bodyMedium,
                                ),
                                value: _largeTextEnabled,
                                onChanged:
                                    (value) => setState(
                                      () => _largeTextEnabled = value,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: _isSaving ? null : _save,
                              icon: const Icon(Icons.save_rounded),
                              label: Text(l10n.saveAction),
                            ),
                          ],
                        ),
                      ),
                    ),
          ),
        ),
      ),
    );
  }
}
