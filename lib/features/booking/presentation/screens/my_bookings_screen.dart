import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/core/presentation/failure_message.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/core/presentation/theme/app_palette.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/large_text.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/state_views.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/my_bookings_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/saved_phone_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/booking_validation_messages.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/widgets/language_menu_button.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trips_bloc.dart';

/// The pilgrim's bookings, found by the mobile number they booked with, and
/// cancellation of the ones that haven't left yet. Times are in IST.
class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  static const Key phoneFieldKey = ValueKey('my-bookings-phone');
  static const Key lookupKey = ValueKey('my-bookings-lookup');
  static const Key summaryKey = ValueKey('my-bookings-summary');
  static const Key confirmCancelKey = ValueKey('my-bookings-confirm-cancel');
  static const Key keepBookingKey = ValueKey('my-bookings-keep');

  static Key bookingKey(BookingId id) => ValueKey('booking-${id.value}');
  static Key cancelKey(BookingId id) => ValueKey('cancel-${id.value}');
  static Key blockerKey(BookingId id) => ValueKey('blocker-${id.value}');

  /// One-off message after a cancellation attempt.
  static String cancelMessage(AppLocalizations l10n, CancelOutcome outcome) {
    final id = outcome.booking.id.value;
    final error = outcome.error;
    return switch (error) {
      null => l10n.cancelSucceeded(id, l10n.seats(outcome.booking.seats)),
      TripDepartedFailure() => l10n.cancelDeparted(id),
      BookingAlreadyCancelledFailure() => l10n.cancelAlready(id),
      // No answer: the cancellation may have gone through. Asking again is
      // safe, because cancelling twice leaves it cancelled.
      _ when error.outcomeUnknown => l10n.cancelUnknown(
        id,
        failureMessage(l10n, error),
      ),
      _ => l10n.cancelFailed(id, failureMessage(l10n, error)),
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
          content: Text(MyBookingsScreen.cancelMessage(context.l10n, outcome)),
          action: canRetry
              ? SnackBarAction(
                  label: context.l10n.retry,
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
              SliverAppBar.medium(
                title: Text(context.l10n.myBookingsTitle),
                actions: const [LanguageMenuButton()],
              ),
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
    final l10n = context.l10n;

    switch (state.status) {
      case MyBookingsStatus.initial:
        return [
          fill(
            MessageView(
              icon: Icons.confirmation_number_outlined,
              title: l10n.findBookingsTitle,
              message: l10n.findBookingsMessage,
            ),
          ),
        ];
      case MyBookingsStatus.loading:
        return [fill(LoadingView(label: l10n.loadingBookings))];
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
            // Read out as soon as the lookup answers.
            Semantics(
              liveRegion: true,
              container: true,
              child: MessageView(
                icon: Icons.event_busy_outlined,
                title: l10n.noBookingsTitle(state.phone?.formatted ?? ''),
                message: l10n.noBookingsMessage,
              ),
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
          // Read out as soon as the lookup answers, so a screen reader
          // user knows the list below has changed.
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                key: MyBookingsScreen.summaryKey,
                liveRegion: true,
                container: true,
                child: Text(
                  l10n.bookingsFound(state.bookings.length),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          if (upcoming.isNotEmpty)
            ..._section(l10n.upcoming, upcoming, state, now),
          if (past.isNotEmpty) ..._section(l10n.past, past, state, now),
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
    final l10n = context.l10n;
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
              decoration: InputDecoration(
                labelText: l10n.mobileNumber,
                hintText: '98765 43210',
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
              validator: (v) => BookingValidationMessages.phone(
                l10n,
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
              child: Text(
                l10n.showBookings,
                semanticsLabel: l10n.showBookingsSemantics,
              ),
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

  static String _when(BuildContext context, Booking booking) {
    final format = context.format;
    return context.l10n.bookingWhen(
      format.dateLong(ServiceDate.ofInstant(booking.departure)),
      format.timeIst(booking.departure),
    );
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
    final l10n = context.l10n;
    final format = context.format;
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
            LayoutBuilder(
              builder: (context, constraints) {
                final route = Text(
                  l10n.routeName(booking.origin, booking.destination),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: muted ? scheme.onSurfaceVariant : null,
                  ),
                );
                final status = _StatusChip(
                  booking: booking,
                  departed: departed,
                  cancelling: cancelling,
                );
                // With large text the status goes under the route.
                if (!fitsSideBySide(
                  context,
                  constraints.maxWidth,
                  baseWidth: 260,
                )) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [route, const SizedBox(height: 8), status],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: route),
                    const SizedBox(width: 8),
                    status,
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            _Detail(icon: Icons.event_outlined, text: _when(context, booking)),
            _Detail(
              icon: Icons.event_seat_outlined,
              text: l10n.bookingSeatsPassenger(
                format.seats(booking.seats),
                booking.passengerName.value,
              ),
            ),
            _Detail(
              icon: Icons.confirmation_number_outlined,
              text: l10n.bookingIdLabel(booking.id.value),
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
                      l10n.cannotCancelDeparted(
                        format.timeIst(booking.departure),
                      ),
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
                  label: cancelling
                      ? Text(l10n.cancelling)
                      : Text(
                          l10n.cancelBooking,
                          semanticsLabel: l10n.cancelBookingSemantics(
                            booking.id.value,
                          ),
                        ),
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
    final status = StatusColors.of(context);
    final l10n = context.l10n;
    final (label, colors, icon) = switch (booking) {
      _ when cancelling => (
        l10n.statusCancelling,
        status.fewLeft,
        Icons.hourglass_top_rounded,
      ),
      Booking(isCancelled: true) => (
        l10n.statusCancelled,
        status.full,
        Icons.cancel_outlined,
      ),
      _ when departed => (
        l10n.statusDeparted,
        status.departed,
        Icons.history_rounded,
      ),
      _ => (
        l10n.statusConfirmed,
        status.available,
        Icons.check_circle_outline_rounded,
      ),
    };
    return Semantics(
      label: l10n.statusSemantics(label),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.background,
          shape: const StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: colors.foreground),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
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
    final l10n = context.l10n;
    return AlertDialog(
      icon: const Icon(Icons.event_busy_outlined),
      title: Text(l10n.cancelDialogTitle),
      content: Text(
        l10n.cancelDialogBody(
          context.format.seats(booking.seats),
          booking.origin,
          booking.destination,
          _BookingCard._when(context, booking),
        ),
      ),
      actions: [
        TextButton(
          key: MyBookingsScreen.keepBookingKey,
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.keepBooking),
        ),
        FilledButton(
          key: MyBookingsScreen.confirmCancelKey,
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.cancelBooking),
        ),
      ],
    );
  }
}
