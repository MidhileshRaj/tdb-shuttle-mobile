import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/core/presentation/failure_message.dart';
import 'package:tbd_shuttle_mobile/core/presentation/formatters.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/state_views.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/my_bookings_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/saved_phone_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/booking_validation_messages.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trips_bloc.dart';

/// The pilgrim's bookings, found by the mobile number they booked with, and
/// cancellation of the ones that haven't left yet. Times are in IST.
class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  static const Key phoneFieldKey = ValueKey('my-bookings-phone');
  static const Key lookupKey = ValueKey('my-bookings-lookup');
  static const Key confirmCancelKey = ValueKey('my-bookings-confirm-cancel');
  static const Key keepBookingKey = ValueKey('my-bookings-keep');

  static Key bookingKey(BookingId id) => ValueKey('booking-${id.value}');
  static Key cancelKey(BookingId id) => ValueKey('cancel-${id.value}');
  static Key blockerKey(BookingId id) => ValueKey('blocker-${id.value}');

  /// One-off message after a cancellation attempt.
  static String cancelMessage(CancelOutcome outcome) {
    final id = outcome.booking.id.value;
    final error = outcome.error;
    return switch (error) {
      null =>
        'Booking $id cancelled. '
            '${AppFormat.seats(outcome.booking.seats)} released.',
      TripDepartedFailure() =>
        "Booking $id can't be cancelled: the bus has already left.",
      BookingAlreadyCancelledFailure() => 'Booking $id was already cancelled.',
      // No answer: the cancellation may have gone through. Asking again is
      // safe, because cancelling twice leaves it cancelled.
      _ when error.outcomeUnknown =>
        "Couldn't confirm that booking $id was cancelled. "
            '${failureMessage(error)} It shows as booked; trying again is '
            'safe.',
      _ =>
        "Couldn't cancel booking $id. ${failureMessage(error)} "
            "It's still booked.",
    };
  }

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<MyBookingsBloc>();
    final saved = context.read<SavedPhoneBloc>().state.phone;
    final shown = bloc.state.phone ?? saved;
    _phone = TextEditingController(text: shown?.formatted ?? '');
    // A remembered number shows its bookings straight away.
    if (bloc.state.phone == null && saved != null) {
      bloc.add(MyBookingsRequested(saved));
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _lookUp() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final phone = PhoneNumber(_phone.text);
    _phone.text = phone.formatted;
    context.read<MyBookingsBloc>().add(MyBookingsRequested(phone));
    context.read<SavedPhoneBloc>().add(SavedPhoneUsed(phone));
  }

  Future<void> _refresh() {
    final done = Completer<void>();
    context.read<MyBookingsBloc>().add(
      MyBookingsRefreshRequested(completer: done),
    );
    return done.future;
  }

  void _onCancelOutcome(BuildContext context, MyBookingsState state) {
    final outcome = state.lastCancel!;
    if (outcome.succeeded) {
      // Released seats go back on sale: refresh the bus list if it shows
      // that bus.
      final trips = context.read<TripsBloc>();
      if (trips.state.trips.any((t) => t.id == outcome.booking.tripId)) {
        trips.add(const TripsRefreshRequested());
      }
    }
    final error = outcome.error;
    final canRetry =
        error != null && (error.isRetryable || error.outcomeUnknown);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(MyBookingsScreen.cancelMessage(outcome)),
          action: canRetry
              ? SnackBarAction(
                  label: 'Retry',
                  onPressed: () => context.read<MyBookingsBloc>().add(
                    BookingCancelRequested(outcome.booking.id),
                  ),
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MyBookingsBloc>().state;
    return BlocListener<MyBookingsBloc, MyBookingsState>(
      listenWhen: (previous, current) =>
          current.lastCancel != null &&
          current.lastCancel?.seq != previous.lastCancel?.seq,
      listener: _onCancelOutcome,
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: _refresh,
          notificationPredicate: (_) => state.phone != null,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar.medium(title: const Text('My bookings')),
              SliverPadding(
                // Room above the field for its floating label.
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: _PhoneLookup(
                    formKey: _formKey,
                    controller: _phone,
                    busy: state.status == MyBookingsStatus.loading,
                    onSubmit: _lookUp,
                  ),
                ),
              ),
              ..._content(context, state),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, MyBookingsState state) {
    Widget fill(Widget child) =>
        SliverFillRemaining(hasScrollBody: false, child: child);

    switch (state.status) {
      case MyBookingsStatus.initial:
        return [
          fill(
            const MessageView(
              icon: Icons.confirmation_number_outlined,
              title: 'Find your bookings',
              message:
                  'Enter the mobile number you booked with. '
                  'No account needed.',
            ),
          ),
        ];
      case MyBookingsStatus.loading:
        return [fill(const LoadingView(label: 'Loading your bookings'))];
      case MyBookingsStatus.failure:
        return [
          fill(
            ErrorView(
              error: state.error ?? 'Unknown error',
              onRetry: () => context.read<MyBookingsBloc>().add(
                const MyBookingsRefreshRequested(),
              ),
            ),
          ),
        ];
      case MyBookingsStatus.success when state.bookings.isEmpty:
        return [
          fill(
            MessageView(
              icon: Icons.event_busy_outlined,
              title: 'No bookings for ${state.phone?.formatted}',
              message: 'Bookings made with this number will appear here.',
            ),
          ),
        ];
      case MyBookingsStatus.success:
        final now = context.read<Clock>()();
        final upcoming = [
          for (final b in state.bookings)
            if (!b.hasDepartedAt(now)) b,
        ];
        // Most recent first.
        final past = [
          for (final b in state.bookings.reversed)
            if (b.hasDepartedAt(now)) b,
        ];
        return [
          if (upcoming.isNotEmpty)
            ..._section('Upcoming', upcoming, state, now),
          if (past.isNotEmpty) ..._section('Past', past, state, now),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ];
    }
  }

  List<Widget> _section(
    String title,
    List<Booking> bookings,
    MyBookingsState state,
    DateTime now,
  ) => [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      sliver: SliverToBoxAdapter(
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ),
    ),
    SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList.separated(
        itemCount: bookings.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) => _BookingCard(
          booking: bookings[i],
          now: now,
          cancelling: state.isCancelling(bookings[i].id),
        ),
      ),
    ),
  ];
}

class _PhoneLookup extends StatelessWidget {
  const _PhoneLookup({
    required this.formKey,
    required this.controller,
    required this.busy,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              key: MyBookingsScreen.phoneFieldKey,
              controller: controller,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.search,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\- ]')),
                LengthLimitingTextInputFormatter(16),
              ],
              decoration: const InputDecoration(
                labelText: 'Mobile number',
                hintText: '98765 43210',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) => BookingValidationMessages.phone(
                PhoneNumber.validate(v ?? ''),
              ),
              onFieldSubmitted: (_) => onSubmit(),
            ),
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: FilledButton(
              key: MyBookingsScreen.lookupKey,
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: busy ? null : onSubmit,
              child: const Text('Show'),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.now,
    required this.cancelling,
  });

  final Booking booking;
  final DateTime now;
  final bool cancelling;

  static String _when(Booking booking) {
    final day = AppFormat.dateLong(ServiceDate.ofInstant(booking.departure));
    return '$day · ${AppFormat.time(booking.departure)} IST';
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final bloc = context.read<MyBookingsBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _CancelDialog(booking: booking),
    );
    if (confirmed ?? false) bloc.add(BookingCancelRequested(booking.id));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final blocker = cancelling ? null : booking.cancellationBlockerAt(now);
    final departed = booking.hasDepartedAt(now);
    final muted = booking.isCancelled || departed;

    return Card(
      key: MyBookingsScreen.bookingKey(booking.id),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${booking.origin} → ${booking.destination}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: muted ? scheme.onSurfaceVariant : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  booking: booking,
                  departed: departed,
                  cancelling: cancelling,
                ),
              ],
            ),
            const SizedBox(height: 8),
            _Detail(icon: Icons.event_outlined, text: _when(booking)),
            _Detail(
              icon: Icons.event_seat_outlined,
              text:
                  '${AppFormat.seats(booking.seats)} · '
                  '${booking.passengerName.value}',
            ),
            _Detail(
              icon: Icons.confirmation_number_outlined,
              text: 'Booking ID ${booking.id.value}',
            ),
            if (blocker == CancellationBlocker.departed) ...[
              const SizedBox(height: 8),
              Row(
                key: MyBookingsScreen.blockerKey(booking.id),
                children: [
                  Icon(
                    Icons.lock_clock_outlined,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Can't be cancelled: this bus left at "
                      '${AppFormat.time(booking.departure)} IST.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            // Cancellable, or being cancelled (shown disabled).
            if (blocker == null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: OutlinedButton.icon(
                  key: MyBookingsScreen.cancelKey(booking.id),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: scheme.error,
                  ),
                  onPressed: cancelling ? null : () => _confirmCancel(context),
                  icon: cancelling
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.close_rounded),
                  label: Text(cancelling ? 'Cancelling…' : 'Cancel booking'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.booking,
    required this.departed,
    required this.cancelling,
  });

  final Booking booking;
  final bool departed;
  final bool cancelling;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (label, background, foreground) = switch (booking) {
      _ when cancelling => (
        'Cancelling',
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      Booking(isCancelled: true) => (
        'Cancelled',
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      _ when departed => (
        'Departed',
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      _ => ('Confirmed', scheme.primaryContainer, scheme.onPrimaryContainer),
    };
    return Semantics(
      label: 'Status: $label',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}

class _CancelDialog extends StatelessWidget {
  const _CancelDialog({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      icon: const Icon(Icons.event_busy_outlined),
      title: const Text('Cancel this booking?'),
      content: Text(
        '${AppFormat.seats(booking.seats)} from ${booking.origin} to '
        '${booking.destination}, ${_BookingCard._when(booking)}.\n\n'
        'The seats will be released for other pilgrims. This cannot be '
        'undone.',
      ),
      actions: [
        TextButton(
          key: MyBookingsScreen.keepBookingKey,
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep booking'),
        ),
        FilledButton(
          key: MyBookingsScreen.confirmCancelKey,
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Cancel booking'),
        ),
      ],
    );
  }
}
