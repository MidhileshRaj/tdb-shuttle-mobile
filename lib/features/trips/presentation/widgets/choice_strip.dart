import 'package:flutter/material.dart';

/// A horizontally scrolling row of single-choice chips.
///
/// Height follows the content, so it grows with large system font sizes
/// instead of clipping. The selected chip is always scrolled into view, also
/// when the selection changes from outside (deep link, restore, back).
class ChoiceStrip<T> extends StatefulWidget {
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
  State<ChoiceStrip<T>> createState() => _ChoiceStripState<T>();
}

class _ChoiceStripState<T> extends State<ChoiceStrip<T>> {
  final _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _revealSelected(animate: false);
  }

  @override
  void didUpdateWidget(ChoiceStrip<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) _revealSelected(animate: true);
  }

  void _revealSelected({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _selectedKey.currentContext;
      if (!mounted || chip == null) return;
      Scrollable.ensureVisible(
        chip,
        alignment: 0.5,
        duration: animate ? const Duration(milliseconds: 250) : Duration.zero,
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final item in widget.items)
            Padding(
              key: item == widget.selected ? _selectedKey : null,
              padding: const EdgeInsets.only(right: 8),
              child: Semantics(
                label: widget.semanticsLabelOf?.call(item),
                child: ChoiceChip(
                  key: widget.keyOf?.call(item),
                  label: Text(widget.labelOf(item)),
                  selected: item == widget.selected,
                  onSelected: (_) => widget.onSelected(item),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
