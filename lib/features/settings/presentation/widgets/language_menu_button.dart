import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/language_locale.dart';

/// The language switch in each tab's top bar: the same remembered choice as
/// Settings > Language, one tap away.
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  static const Key buttonKey = ValueKey('app-bar-language');
  static Key optionKey(LanguagePreference language) =>
      ValueKey('app-bar-language-${language.name}');

  @override
  Widget build(BuildContext context) {
    final language = context.select((SettingsBloc b) => b.state.language);
    final l10n = context.l10n;
    return PopupMenuButton<LanguagePreference>(
      key: buttonKey,
      tooltip: l10n.languageMenuTooltip(language.label(l10n)),
      icon: const Icon(Icons.translate_rounded),
      initialValue: language,
      onSelected: (value) =>
          context.read<SettingsBloc>().add(LanguagePreferenceChanged(value)),
      itemBuilder: (context) => [
        for (final option in LanguagePreference.values)
          CheckedPopupMenuItem(
            key: optionKey(option),
            value: option,
            checked: option == language,
            // Each language name is spoken in its own language.
            child: Text(option.label(l10n), locale: option.locale),
          ),
      ],
    );
  }
}
