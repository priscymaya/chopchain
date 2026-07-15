import 'package:chopchain/core/services/storage_service.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_bloc.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_event.dart';
import 'package:chopchain/core/theme/theme_cubit.dart';
import 'package:chopchain/app.dart';
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows onboarding placeholder when no user is authenticated', (
    WidgetTester tester,
  ) async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(() async => database.close());

    await tester.pumpWidget(
      RepositoryProvider<LocalDatabase>.value(
        value: database,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
            BlocProvider<AuthBloc>(
              create: (_) => AuthBloc(database: database)..add(AppStarted()),
            ),
          ],
          child: const ChopChainApp(),
        ),
      ),
    );

    // Wait for the splash screen initialization timer to complete (2200ms)
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pumpAndSettle();

    expect(find.text('Wholesale Made Easy'), findsOneWidget);
  });
}

