import 'package:flutter/material.dart';

/// A horizontally scrolling row of single-choice chips.
///
/// Height follows the content, so it grows with large system font sizes
/// instead of clipping.
class ChoiceStrip<T> extends StatelessWidget {
  const ChoiceStrip({
    super.key,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.semanticsLabelOf,
    this.keyOf,
  });

  final List<T> items;
  final T? selected;
  final String Function(T item) labelOf;
  final String Function(T item)? semanticsLabelOf;
  final Key Function(T item)? keyOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Semantics(
                label: semanticsLabelOf?.call(item),
                child: ChoiceChip(
                  key: keyOf?.call(item),
                  label: Text(labelOf(item)),
                  selected: item == selected,
                  onSelected: (_) => onSelected(item),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
