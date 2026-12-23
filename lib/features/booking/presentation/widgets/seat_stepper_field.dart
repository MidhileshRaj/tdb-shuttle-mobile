import 'package:flutter/material.dart';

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
           final enabled = field.widget.enabled;

           void set(int next) {
             field.didChange(next);
             onChanged(next);
           }

           return InputDecorator(
             decoration: InputDecoration(
               labelText: 'Number of seats',
               helperText: max > 0
                   ? 'Up to $max on this bus'
                   : 'No seats left on this bus',
               errorText: field.errorText,
               enabled: enabled,
               contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
             ),
             child: Row(
               children: [
                 IconButton.filledTonal(
                   key: decrementKey,
                   tooltip: 'Fewer seats',
                   onPressed: enabled && value > 1
                       ? () => set(value - 1)
                       : null,
                   icon: const Icon(Icons.remove_rounded),
                 ),
                 Expanded(
                   child: Text(
                     '$value',
                     key: valueKey,
                     textAlign: TextAlign.center,
                     style: theme.textTheme.headlineSmall,
                   ),
                 ),
                 IconButton.filledTonal(
                   key: incrementKey,
                   tooltip: 'More seats',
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
