import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_event.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_state.dart';
import 'package:chopchain/core/services/storage_service.dart';

// Key used in the AppSettings table to track which user is currently
// the active session.
const String _kCurrentUserKey = 'current_user_id';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LocalDatabase database;

  AuthBloc({required this.database}) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<RegisterUserRequested>(_onRegisterUserRequested);
    on<SignOutRequested>(_onSignOutRequested);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    // Look up who the ACTIVE session belongs to, instead of just
    // grabbing the first row ever inserted into Users.
    final sessionRow = await (database.select(
      database.appSettings,
    )..where((s) => s.key.equals(_kCurrentUserKey))).getSingleOrNull();

    if (sessionRow != null) {
      final user = await (database.select(
        database.users,
      )..where((u) => u.id.equals(sessionRow.value))).getSingleOrNull();

      if (user != null) {
        emit(Authenticated(user));
        return;
      }
    }

    emit(Unauthenticated());
  }

  Future<void> _onRegisterUserRequested(
    RegisterUserRequested event,
    Emitter<AuthState> emit,
  ) async {
    final companion = UsersCompanion.insert(
      id: event.id,
      name: event.name,
      phone: event.phone,
      role: event.role,
    );

    // insertOnConflictUpdate instead of insert(): the OTP "log back in"
    // flow re-sends an EXISTING user's id. Plain insert() throws a
    // primary-key conflict in that case — this was likely crashing
    // returning users silently.
    await database.into(database.users).insertOnConflictUpdate(companion);

    if (event.role == 'driver') {
      await database
          .into(database.drivers)
          .insertOnConflictUpdate(
            DriversCompanion.insert(id: event.id, name: event.name),
          );
    }

    // Mark this user as the active session so AppStarted picks them
    // back up correctly next launch.
    await database
        .into(database.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(key: _kCurrentUserKey, value: event.id),
        );

    // Fetch the SPECIFIC user we just registered/logged in as — not
    // "whatever happens to be first in the table."
    final user = await (database.select(
      database.users,
    )..where((u) => u.id.equals(event.id))).getSingle();

    emit(Authenticated(user));
  }

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Only clear the active session marker. This used to delete every
    // row in the Users table, wiping ALL registered accounts on
    // sign-out — every chop bar, supplier, and driver account.
    await (database.delete(
      database.appSettings,
    )..where((s) => s.key.equals(_kCurrentUserKey))).go();

    emit(Unauthenticated());
  }
}
