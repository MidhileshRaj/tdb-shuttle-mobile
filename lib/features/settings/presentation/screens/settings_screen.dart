import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/large_text.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/saved_phone.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/saved_phone_bloc.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/bloc/settings_bloc.dart';

/// App preferences for a pilgrim without an account: theme, the mobile
/// number kept on the phone, permissions, and information about the app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const Key themeSelectorKey = ValueKey('settings-theme');
  static const Key rememberPhoneKey = ValueKey('settings-remember-phone');
  static const Key forgetPhoneKey = ValueKey('settings-forget-phone');
  static const Key systemSettingsKey = ValueKey('settings-open-system');
  static const Key licencesKey = ValueKey('settings-licences');

  static Key languageKey(LanguagePreference language) =>
      ValueKey('settings-language-${language.name}');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          current.systemSettingsFailures > previous.systemSettingsFailures,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.systemSettingsFailed)),
        ),
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar.medium(title: Text(l10n.settingsTitle)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.list(
                children: [
                  _Section(
                    title: l10n.languageTitle,
                    child: const _LanguageSelector(),
                  ),
                  _Section(
                    title: l10n.sectionAppearance,
                    child: const _ThemeSelector(),
                  ),
                  _Section(
                    title: l10n.sectionPhone,
                    child: const _SavedPhoneSettings(),
                  ),
                  _Section(
                    title: l10n.sectionPermissions,
                    child: const _Permissions(),
                  ),
                  _Section(title: l10n.sectionAbout, child: const _About()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          Card(child: child),
        ],
      ),
    );
  }
}

/// English, Malayalam, or the phone's language. Each option is written in
/// its own language, so it can be found whichever language is showing.
class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector();

  @override
  Widget build(BuildContext context) {
    final language = context.select((SettingsBloc b) => b.state.language);
    final l10n = context.l10n;
    final options = [
      (LanguagePreference.system, l10n.languageSystem),
      (LanguagePreference.english, l10n.languageEnglish),
      (LanguagePreference.malayalam, l10n.languageMalayalam),
    ];
    return RadioGroup<LanguagePreference>(
      groupValue: language,
      onChanged: (value) {
        if (value != null) {
          context.read<SettingsBloc>().add(LanguagePreferenceChanged(value));
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              l10n.languageHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          for (final (value, label) in options)
            RadioListTile<LanguagePreference>(
              key: SettingsScreen.languageKey(value),
              value: value,
              title: Text(
                label,
                // Each language name is spoken in its own language.
                locale: switch (value) {
                  LanguagePreference.english => const Locale('en'),
                  LanguagePreference.malayalam => const Locale('ml'),
                  LanguagePreference.system => null,
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context) {
    final theme = context.select((SettingsBloc b) => b.state.theme);
    final l10n = context.l10n;
    final options = [
      (
        ThemePreference.system,
        Icons.brightness_auto_outlined,
        l10n.themeSystem,
      ),
      (ThemePreference.light, Icons.light_mode_outlined, l10n.themeLight),
      (ThemePreference.dark, Icons.dark_mode_outlined, l10n.themeDark),
    ];
    void choose(ThemePreference value) =>
        context.read<SettingsBloc>().add(ThemePreferenceChanged(value));

    return LayoutBuilder(
      builder: (context, constraints) {
        final header = Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.themeTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.themeHelp,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );

        // Three segments in one row clip their labels at large text sizes,
        // so the choices are listed one per line instead.
        if (!fitsSideBySide(context, constraints.maxWidth, baseWidth: 320)) {
          return RadioGroup<ThemePreference>(
            key: SettingsScreen.themeSelectorKey,
            groupValue: theme,
            onChanged: (value) {
              if (value != null) choose(value);
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                const SizedBox(height: 4),
                for (final (value, icon, label) in options)
                  RadioListTile<ThemePreference>(
                    value: value,
                    title: Text(label),
                    secondary: Icon(icon),
                  ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: SegmentedButton<ThemePreference>(
                key: SettingsScreen.themeSelectorKey,
                showSelectedIcon: false,
                segments: [
                  for (final (value, icon, label) in options)
                    ButtonSegment(
                      value: value,
                      icon: Icon(icon),
                      label: Text(label),
                    ),
                ],
                selected: {theme},
                onSelectionChanged: (selection) => choose(selection.single),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SavedPhoneSettings extends StatelessWidget {
  const _SavedPhoneSettings();

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<SavedPhoneBloc>().state;
    final phone = saved.phone;
    final l10n = context.l10n;
    return Column(
      children: [
        SwitchListTile(
          key: SettingsScreen.rememberPhoneKey,
          secondary: const Icon(Icons.phone_android_outlined),
          title: Text(l10n.rememberPhone),
          subtitle: Text(l10n.rememberPhoneHelp),
          value: saved.remember,
          onChanged: (value) => context.read<SavedPhoneBloc>().add(
            SavedPhoneRememberChanged(value),
          ),
        ),
        if (phone != null) ...[
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.pin_outlined),
            title: Text(l10n.savedNumber),
            subtitle: Text(phone.formatted),
            trailing: TextButton(
              key: SettingsScreen.forgetPhoneKey,
              onPressed: () => _forget(context, saved),
              child: Text(l10n.forget, semanticsLabel: l10n.forgetSemantics),
            ),
          ),
        ],
      ],
    );
  }

  void _forget(BuildContext context, SavedPhone saved) {
    context.read<SavedPhoneBloc>().add(const SavedPhoneForgotten());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.phoneForgotten(saved.phone!.formatted)),
        ),
      );
  }
}

class _Permissions extends StatelessWidget {
  const _Permissions();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final unused = [
      (Icons.location_off_outlined, l10n.permissionLocation),
      (Icons.no_photography_outlined, l10n.permissionCamera),
      (Icons.contacts_outlined, l10n.permissionContacts),
      (Icons.notifications_off_outlined, l10n.permissionNotifications),
    ];
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.verified_user_outlined),
          title: Text(l10n.noPermissionsTitle),
          subtitle: Text(l10n.noPermissionsMessage),
        ),
        for (final (icon, name) in unused)
          LayoutBuilder(
            builder: (context, constraints) {
              final notUsed = Text(
                l10n.notUsed,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              );
              // With large text "Not used" goes under the name.
              final beside = fitsSideBySide(
                context,
                constraints.maxWidth,
                baseWidth: 300,
              );
              return MergeSemantics(
                child: ListTile(
                  dense: true,
                  leading: Icon(
                    icon,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  title: Text(name),
                  subtitle: beside ? null : notUsed,
                  trailing: beside ? notUsed : null,
                ),
              );
            },
          ),
        const Divider(height: 1),
        ListTile(
          key: SettingsScreen.systemSettingsKey,
          leading: const Icon(Icons.settings_applications_outlined),
          title: Text(l10n.openPhoneSettings),
          subtitle: Text(l10n.openPhoneSettingsHelp),
          trailing: const Icon(Icons.open_in_new_rounded),
          onTap: () =>
              context.read<SettingsBloc>().add(const SystemSettingsRequested()),
        ),
      ],
    );
  }
}

class _About extends StatelessWidget {
  const _About();

  @override
  Widget build(BuildContext context) {
    final info = context.select((SettingsBloc b) => b.state.appInfo);
    final l10n = context.l10n;
    final version = switch (info) {
      null => null,
      _ when info.buildNumber.isEmpty => info.version,
      _ => l10n.versionLabel(info.version, info.buildNumber),
    };
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.info_outline_rounded),
          title: Text(l10n.version),
          subtitle: Text(version ?? l10n.versionUnknown),
        ),
        ListTile(
          leading: const Icon(Icons.schedule_rounded),
          title: Text(l10n.timesTitle),
          subtitle: Text(l10n.timesMessage),
        ),
        ListTile(
          leading: const Icon(Icons.no_accounts_outlined),
          title: Text(l10n.noAccountTitle),
          subtitle: Text(l10n.noAccountMessage),
        ),
        ListTile(
          key: SettingsScreen.licencesKey,
          leading: const Icon(Icons.description_outlined),
          title: Text(l10n.licences),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showLicensePage(
            context: context,
            applicationName: l10n.appTitle,
            applicationVersion: version,
          ),
        ),
      ],
    );
  }
}
