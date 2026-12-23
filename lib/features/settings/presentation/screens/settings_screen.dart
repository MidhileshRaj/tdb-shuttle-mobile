import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/saved_phone.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/saved_phone_bloc.dart';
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

  static const String systemSettingsFailed =
      "Couldn't open your phone's settings. Open them from the phone's "
      'Settings app instead.';

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          current.systemSettingsFailures > previous.systemSettingsFailures,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(systemSettingsFailed))),
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar.medium(title: const Text('Settings')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.list(
                children: const [
                  _Section(title: 'Appearance', child: _ThemeSelector()),
                  _Section(
                    title: 'Your mobile number',
                    child: _SavedPhoneSettings(),
                  ),
                  _Section(title: 'Permissions', child: _Permissions()),
                  _Section(title: 'About', child: _About()),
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

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context) {
    final theme = context.select((SettingsBloc b) => b.state.theme);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Theme', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Dark saves battery at night; System follows your phone.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemePreference>(
              key: SettingsScreen.themeSelectorKey,
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ThemePreference.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemePreference.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemePreference.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Dark'),
                ),
              ],
              selected: {theme},
              onSelectionChanged: (selection) => context
                  .read<SettingsBloc>()
                  .add(ThemePreferenceChanged(selection.single)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedPhoneSettings extends StatelessWidget {
  const _SavedPhoneSettings();

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<SavedPhoneBloc>().state;
    final phone = saved.phone;
    return Column(
      children: [
        SwitchListTile(
          key: SettingsScreen.rememberPhoneKey,
          secondary: const Icon(Icons.phone_android_outlined),
          title: const Text('Remember my mobile number'),
          subtitle: const Text(
            'Fills in the booking form and My bookings. Kept only on this '
            'phone; turning this off forgets it.',
          ),
          value: saved.remember,
          onChanged: (value) => context.read<SavedPhoneBloc>().add(
            SavedPhoneRememberChanged(value),
          ),
        ),
        if (phone != null) ...[
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.pin_outlined),
            title: const Text('Saved number'),
            subtitle: Text(phone.formatted),
            trailing: TextButton(
              key: SettingsScreen.forgetPhoneKey,
              onPressed: () => _forget(context, saved),
              child: const Text('Forget'),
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
          content: Text(
            '${saved.phone!.formatted} was removed from this phone.',
          ),
        ),
      );
  }
}

class _Permissions extends StatelessWidget {
  const _Permissions();

  static const _unused = [
    (Icons.location_off_outlined, 'Location'),
    (Icons.no_photography_outlined, 'Camera'),
    (Icons.contacts_outlined, 'Contacts'),
    (Icons.notifications_off_outlined, 'Notifications'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        const ListTile(
          leading: Icon(Icons.verified_user_outlined),
          title: Text('No permissions needed'),
          subtitle: Text(
            "TDB Shuttle doesn't ask to use anything on your phone. Booking "
            'needs only your name and mobile number, which you type in.',
          ),
        ),
        for (final (icon, name) in _unused)
          MergeSemantics(
            child: ListTile(
              dense: true,
              leading: Icon(icon, color: theme.colorScheme.onSurfaceVariant),
              title: Text(name),
              trailing: Text(
                'Not used',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        const Divider(height: 1),
        ListTile(
          key: SettingsScreen.systemSettingsKey,
          leading: const Icon(Icons.settings_applications_outlined),
          title: const Text('Open phone settings for this app'),
          subtitle: const Text('Review permissions, storage and more'),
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
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.info_outline_rounded),
          title: const Text('Version'),
          subtitle: Text(info?.label ?? 'Unknown'),
        ),
        const ListTile(
          leading: Icon(Icons.schedule_rounded),
          title: Text('Times'),
          subtitle: Text(
            'All departure times are in IST (India Standard Time), '
            'whatever time zone your phone is set to.',
          ),
        ),
        const ListTile(
          leading: Icon(Icons.no_accounts_outlined),
          title: Text('No account needed'),
          subtitle: Text(
            'Your bookings are found by the mobile number used to book.',
          ),
        ),
        ListTile(
          key: SettingsScreen.licencesKey,
          leading: const Icon(Icons.description_outlined),
          title: const Text('Open-source licences'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'TDB Shuttle',
            applicationVersion: info?.label,
          ),
        ),
      ],
    );
  }
}
