import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tbd_shuttle_mobile/app/routes.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/presentation/failure_message.dart';
import 'package:tbd_shuttle_mobile/core/presentation/formatters.dart';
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

  /// Shown when back is pressed while a booking is being confirmed.
  static const waitMessage =
      'Confirming your booking. Please wait a moment before going back.';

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
      body = const LoadingView(label: 'Loading bus');
    } else if (state.status == TripsStatus.failure) {
      body = ErrorView(
        error: state.error ?? 'Unknown error',
        onRetry: () =>
            context.read<TripsBloc>().add(const TripsRefreshRequested()),
      );
    } else {
      body = const MessageView(
        icon: Icons.search_off_rounded,
        title: 'Bus not found',
        message: 'This departure is no longer listed. Pick another bus.',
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
          ..showSnackBar(
            const SnackBar(content: Text(BookingScreen.waitMessage)),
          );
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Book seats')),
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
    super.dispose();
  }

  void _submit() {
    setState(() => _attempted = true);
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Booked ${AppFormat.seats(booking.seats)} on the '
              '${AppFormat.time(booking.departure)} bus. '
              'Booking ID ${booking.id.value}',
            ),
          ),
        );
        if (context.canPop()) {
          context.pop();
        } else {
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
  static String _errorText(Failure error) => switch (error) {
    // The server answered: it already holds this booking, so say where it is.
    BookingAlreadyPlacedFailure() => failureMessage(error),
    // No answer: the booking may have gone through. Retrying re-sends the
    // same request id, so it can't book twice.
    _ when error.outcomeUnknown =>
      '${failureMessage(error)} Your details are kept, and trying again '
          "won't book you twice.",
    _ => '${failureMessage(error)} Your details are kept.',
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
                  dateLabel: AppFormat.dateShort(widget.query.date),
                ),
                if (availability != TripAvailability.available) ...[
                  const SizedBox(height: 12),
                  _Notice(
                    icon: Icons.block_rounded,
                    text: availability == TripAvailability.departed
                        ? 'This bus has already departed and can no longer be booked.'
                        : 'This bus is full. Please choose another departure.',
                  ),
                ],
                const SizedBox(height: 24),
                Text('Pilgrim details', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                TextFormField(
                  key: BookingFormKeys.name,
                  controller: _name,
                  enabled: !submitting,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  maxLength: PassengerName.maxLength,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                    counterText: '',
                  ),
                  validator: (v) => BookingValidationMessages.name(
                    PassengerName.validate(v ?? ''),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: BookingFormKeys.phone,
                  controller: _phone,
                  enabled: !submitting,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\- ]')),
                    LengthLimitingTextInputFormatter(16),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Mobile number',
                    hintText: '98765 43210',
                    prefixIcon: Icon(Icons.phone_outlined),
                    helperText: 'Used to find your bookings later',
                  ),
                  validator: (v) => BookingValidationMessages.phone(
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
                    SeatCount.validate(v, available: maxSeats),
                    max: maxSeats,
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 16),
                  _Notice(
                    key: BookingFormKeys.error,
                    icon: Icons.error_outline_rounded,
                    text: _errorText(error),
                    isError: true,
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  key: BookingFormKeys.submit,
                  onPressed: submitting || maxSeats == 0 ? null : _submit,
                  child: submitting
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text('Booking…'),
                          ],
                        )
                      : Text(
                          maxSeats == 0
                              ? TripTile.statusLabel(trip, now)
                              : 'Book ${AppFormat.seats(_seats)}',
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
