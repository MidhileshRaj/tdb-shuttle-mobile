import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/app/app.dart';
import 'package:tbd_shuttle_mobile/app/app_dependencies.dart';
import 'package:tbd_shuttle_mobile/core/presentation/bloc/app_bloc_observer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = const AppBlocObserver();
  final dependencies = await AppDependencies.mock();
  runApp(TdbShuttleApp(dependencies: dependencies));
}
