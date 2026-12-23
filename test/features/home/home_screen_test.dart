import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/app/app.dart';
import 'package:tbd_shuttle_mobile/app/app_dependencies.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/state_views.dart';

final _now = DateTime.utc(2026, 12, 23, 6, 30);
DateTime _clock() => _now;

void main() {
  testWidgets('shows a loader, then the routes', (tester) async {
    final api = MockShuttleApi.reliable(clock: _clock);
    await tester.pumpWidget(
      TdbShuttleApp(
        dependencies: AppDependencies(api: api, clock: _clock),
      ),
    );

    expect(find.byType(LoadingView), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.byType(LoadingView), findsNothing);
    expect(find.text('NLK-PMB'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('^Nilakkal to Pamba, 22 kilometres')),
      findsOneWidget,
    );
  });

  testWidgets('shows an error with retry when the call fails', (tester) async {
    final api = MockShuttleApi.reliable(clock: _clock)..failureRate = 1;
    await tester.pumpWidget(
      TdbShuttleApp(
        dependencies: AppDependencies(api: api, clock: _clock),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining("Couldn't reach the server"), findsOneWidget);
    expect(find.text('NLK-PMB'), findsNothing);

    api.failureRate = 0;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.byType(LoadingView), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('NLK-PMB'), findsOneWidget);
  });
}
