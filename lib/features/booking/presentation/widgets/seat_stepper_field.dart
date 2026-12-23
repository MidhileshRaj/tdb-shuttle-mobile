import 'package:flutter/material.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';

/// Seat count picker bounded to `1..max`. The buttons can't go past the
/// bounds, and the validator still catches a value that became too large
/// because seats were sold meanwhile.
class SeatStepperField extends FormField<int> {
  SeatStepperField({
    super.key,
    required int super.initialValue,
    required int max,
    required ValueChanged<int> onChanged,
    super.validator,
    super.enabled,
    Key? decrementKey,
    Key? incrementKey,
    Key? valueKey,
  }) : super(
         builder: (field) {
           final value = field.value ?? 1;
           final theme = Theme.of(field.context);
           final l10n = field.context.l10n;
           final enabled = field.widget.enabled;

           void set(int next) {
             field.didChange(next);
             onChanged(next);
           }

           return InputDecorator(
             decoration: InputDecoration(
               labelText: l10n.seatsLabel,
               helperText: max > 0
                   ? l10n.seatsHelper(max)
                   : l10n.seatsHelperNone,
               errorText: field.errorText,
               enabled: enabled,
               contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
             ),
             child: Row(
               children: [
                 IconButton.filledTonal(
                   key: decrementKey,
                   tooltip: l10n.fewerSeats,
                   onPressed: enabled && value > 1
                       ? () => set(value - 1)
                       : null,
                   icon: const Icon(Icons.remove_rounded),
                 ),
                 Expanded(
                   // Screen readers hear the new count after each tap.
                   child: Semantics(
                     container: true,
                     liveRegion: true,
                     label: l10n.seatsSelected(l10n.seats(value)),
                     excludeSemantics: true,
                     child: Text(
                       '$value',
                       key: valueKey,
                       textAlign: TextAlign.center,
                       style: theme.textTheme.headlineSmall,
                     ),
                   ),
                 ),
                 IconButton.filledTonal(
                   key: incrementKey,
                   tooltip: l10n.moreSeats,
                   onPressed: enabled && value < max
                       ? () => set(value + 1)
                       : null,
                   icon: const Icon(Icons.add_rounded),
                 ),
               ],
             ),
           );
         },
       );
}
