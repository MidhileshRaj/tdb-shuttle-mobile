import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tbd_shuttle_mobile/app/routes.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/presentation/failure_message.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/state_views.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/passenger_name.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/seat_count.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/booking_submit_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/my_bookings_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/saved_phone_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/booking_validation_messages.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/widgets/seat_stepper_field.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/widgets/trip_summary_card.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/routes_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_query.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/widgets/trip_tile.dart';

abstract final class BookingFormKeys {
  static const Key name = ValueKey('booking-name');
  static const Key phone = ValueKey('booking-phone');
  static const Key seatsDecrement = ValueKey('booking-seats-decrement');
  static const Key seatsIncrement = ValueKey('booking-seats-increment');
  static const Key seatsValue = ValueKey('booking-seats-value');
  static const Key submit = ValueKey('booking-submit');
  static const Key error = ValueKey('booking-error');
}

/// Shows the booking form for the trip identified in the URL, loading that
/// day's trips first when they are not already on hand (e.g. opened by link).
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.query, required this.tripId});

  final TripQuery query;
  final TripId tripId;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  @override
  void initState() {
    super.initState();
    final trips = context.read<TripsBloc>();
    if (trips.state.query != widget.query) {
      trips.add(TripsRequested(widget.query));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TripsBloc>().state;
    final l10n = context.l10n;
    final matches = state.query == widget.query;
    final trip = matches
        ? state.trips.where((t) => t.id == widget.tripId).firstOrNull
        : null;

    final Widget body;
    if (trip != null) {
      body = _BookingForm(query: widget.query, trip: trip);
    } else if (!matches ||
        state.status == TripsStatus.loading ||
        state.status == TripsStatus.initial) {
      body = LoadingView(label: l10n.loadingBus);
    } else if (state.status == TripsStatus.failure) {
      body = ErrorView(
        error: state.error ?? 'Unknown error',
        onRetry: () =>
            context.read<TripsBloc>().add(const TripsRefreshRequested()),
      );
    } else {
      body = MessageView(
        icon: Icons.search_off_rounded,
        title: l10n.busNotFoundTitle,
        message: l10n.busNotFoundMessage,
      );
    }

    // Leaving mid-request would hide its outcome from the pilgrim, who might
    // then book again. Back (system or app bar) waits until it's answered.
    final submitting = context.select(
      (BookingSubmitBloc bloc) => bloc.state.isSubmitting,
    );
    return PopScope(
      canPop: !submitting,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.bookingWait)));
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.bookSeatsTitle)),
        body: SafeArea(child: body),
      ),
    );
  }
}

class _BookingForm extends StatefulWidget {
  const _BookingForm({required this.query, required this.trip});

  final TripQuery query;
  final Trip trip;

  @override
  State<_BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<_BookingForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _nameFocus = FocusNode(debugLabel: 'name');
  final _phoneFocus = FocusNode(debugLabel: 'phone');
  int _seats = 1;
  bool _attempted = false;

  @override
  void initState() {
    super.initState();
    // The number kept on this phone (Settings > Your mobile number).
    final saved = context.read<SavedPhoneBloc>().state.phone;
    if (saved != null) _phone.text = saved.formatted;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _nameFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _attempted = true);
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      // Take the pilgrim (and the screen reader) to the first field to fix;
      // its error is read with it.
      if (PassengerName.validate(_name.text) != null) {
        _nameFocus.requestFocus();
      } else if (PhoneNumber.validate(_phone.text) != null) {
        _phoneFocus.requestFocus();
      }
      return;
    }

    context.read<BookingSubmitBloc>().add(
      BookingSubmitted(
        BookingRequest(
          tripId: widget.trip.id,
          passengerName: PassengerName(_name.text),
          phone: PhoneNumber(_phone.text),
          seats: SeatCount(_seats),
        ),
      ),
    );
  }

  void _onSubmitStateChanged(BuildContext context, BookingSubmitState state) {
    switch (state) {
      case BookingSubmitState(
        status: BookingSubmitStatus.success,
        :final booking?,
      ):
        context.read<TripsBloc>().add(
          TripSeatsBooked(booking.tripId, booking.seats),
        );
        context.read<SavedPhoneBloc>().add(SavedPhoneUsed(booking.phone));
        context.read<MyBookingsBloc>().add(MyBookingsBookingAdded(booking));
        final format = context.format;
        final message = context.l10n.bookedMessage(
          format.seats(booking.seats),
          format.time(booking.departure),
          booking.id.value,
        );
        if (context.canPop()) {
          // The bus list shows the result once it has focused the bus.
          context.pop(message);
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
          context.go(AppRoutes.home);
        }
      case BookingSubmitState(
            status: BookingSubmitStatus.failure,
            :final error?,
          )
          when error is! NetworkFailure:
        // The server rejected it (seats sold at the counter, bus left):
        // refresh silently so the form shows the real numbers.
        context.read<TripsBloc>().add(const TripsRefreshRequested());
      default:
        break;
    }
  }

  /// What happened, and whether booking again is safe.
  static String _errorText(AppLocalizations l10n, Failure error) =>
      switch (error) {
        // The server answered: it already holds this booking, so say where
        // it is.
        BookingAlreadyPlacedFailure() => failureMessage(l10n, error),
        // No answer: the booking may have gone through. Retrying re-sends the
        // same request id, so it can't book twice.
        _ when error.outcomeUnknown => l10n.errorKeptRetrySafe(
          failureMessage(l10n, error),
        ),
        _ => l10n.errorKept(failureMessage(l10n, error)),
      };

  @override
  Widget build(BuildContext context) {
    final submission = context.watch<BookingSubmitBloc>().state;
    final submitting = submission.isSubmitting;
    final now = context.read<Clock>()();
    final trip = widget.trip;
    final availability = trip.availabilityAt(now);
    final maxSeats = trip.maxBookableSeats(
      now,
      perBookingLimit: SeatCount.maxPerBooking,
    );
    final route = context
        .watch<RoutesBloc>()
        .state
        .dataOrNull
        ?.where((r) => r.id == trip.routeId)
        .firstOrNull;
    final error = submission.status == BookingSubmitStatus.failure
        ? submission.error
        : null;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final format = context.format;

    return BlocListener<BookingSubmitBloc, BookingSubmitState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onSubmitStateChanged,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: _attempted
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TripSummaryCard(
                  trip: trip,
                  route: route,
                  dateLabel: format.dateShort(widget.query.date),
                ),
                if (availability != TripAvailability.available) ...[
                  const SizedBox(height: 12),
                  _Notice(
                    icon: Icons.block_rounded,
                    text: availability == TripAvailability.departed
                        ? l10n.busDepartedNotice
                        : l10n.busFullNotice,
                  ),
                ],
                const SizedBox(height: 24),
                Text(l10n.pilgrimDetails, style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                TextFormField(
                  key: BookingFormKeys.name,
                  controller: _name,
                  focusNode: _nameFocus,
                  enabled: !submitting,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  maxLength: PassengerName.maxLength,
                  decoration: InputDecoration(
                    labelText: l10n.fullName,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    counterText: '',
                  ),
                  validator: (v) => BookingValidationMessages.name(
                    l10n,
                    PassengerName.validate(v ?? ''),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: BookingFormKeys.phone,
                  controller: _phone,
                  focusNode: _phoneFocus,
                  enabled: !submitting,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\- ]')),
                    LengthLimitingTextInputFormatter(16),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.mobileNumber,
                    hintText: '98765 43210',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    helperText: l10n.phoneHelper,
                  ),
                  validator: (v) => BookingValidationMessages.phone(
                    l10n,
                    PhoneNumber.validate(v ?? ''),
                  ),
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 16),
                SeatStepperField(
                  initialValue: _seats,
                  max: maxSeats,
                  enabled: !submitting && maxSeats > 0,
                  decrementKey: BookingFormKeys.seatsDecrement,
                  incrementKey: BookingFormKeys.seatsIncrement,
                  valueKey: BookingFormKeys.seatsValue,
                  onChanged: (v) => setState(() => _seats = v),
                  validator: (v) => BookingValidationMessages.seats(
                    l10n,
                    SeatCount.validate(v, available: maxSeats),
                    max: maxSeats,
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 16),
                  _Notice(
                    key: BookingFormKeys.error,
                    icon: Icons.error_outline_rounded,
                    text: _errorText(l10n, error),
                    isError: true,
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  key: BookingFormKeys.submit,
                  onPressed: submitting || maxSeats == 0 ? null : _submit,
                  child: submitting
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(l10n.bookingInProgress),
                          ],
                        )
                      : Text(
                          maxSeats == 0
                              ? TripTile.statusLabel(l10n, trip, now)
                              : l10n.bookSeatsButton(format.seats(_seats)),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    super.key,
    required this.icon,
    required this.text,
    this.isError = false,
  });

  final IconData icon;
  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = isError
        ? scheme.errorContainer
        : scheme.surfaceContainerHighest;
    final foreground = isError
        ? scheme.onErrorContainer
        : scheme.onSurfaceVariant;
    return Semantics(
      liveRegion: isError,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: foreground),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text, style: TextStyle(color: foreground)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
