import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';

/// Number of selectable days: today plus the following 6 (IST).
const int bookingWindowDays = 7;

/// What the pilgrim has picked. [routeId] is null until routes are known.
final class TripSearch extends Equatable {
  const TripSearch({required this.date, this.routeId});

  final RouteId? routeId;
  final ServiceDate date;

  @override
  List<Object?> get props => [routeId, date];
}

/// Holds the route and date selection of the trip search screen.
class TripSearchCubit extends Cubit<TripSearch> {
  TripSearchCubit({required this.today}) : super(TripSearch(date: today));

  /// Today's IST service date, fixed when the cubit is created.
  final ServiceDate today;

  List<ServiceDate> get selectableDates => [
    for (var i = 0; i < bookingWindowDays; i++) today.addDays(i),
  ];

  void selectRoute(RouteId routeId) =>
      emit(TripSearch(routeId: routeId, date: state.date));

  /// Dates outside the booking window are ignored.
  void selectDate(ServiceDate date) {
    if (date.isBefore(today) || today.daysUntil(date) >= bookingWindowDays) {
      return;
    }
    emit(TripSearch(routeId: state.routeId, date: date));
  }
}
