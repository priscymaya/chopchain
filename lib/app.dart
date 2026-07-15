import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chopchain/core/services/storage_service.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_bloc.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_state.dart';
import 'package:chopchain/features/auth/presentation/screens/splash_screen.dart';
import 'package:chopchain/features/auth/presentation/screens/onboarding_slides_screen.dart';
import 'package:chopchain/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:chopchain/features/home/presentation/screens/chopchain_home_screen.dart';
import 'package:chopchain/core/theme/theme_cubit.dart';
import 'package:chopchain/core/theme/app_theme.dart';

class ChopChainApp extends StatefulWidget {
  const ChopChainApp({super.key});

  @override
  State<ChopChainApp> createState() => _ChopChainAppState();
}

class _ChopChainAppState extends State<ChopChainApp> {
  bool _isSplashComplete = false;
  bool _hasCompletedOnboarding = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    final db = RepositoryProvider.of<LocalDatabase>(context);
    final row = await (db.select(db.appSettings)
          ..where((s) => s.key.equals('has_completed_onboarding')))
        .getSingleOrNull();
    if (row != null && row.value == 'true') {
      if (mounted) {
        setState(() {
          _hasCompletedOnboarding = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state;

    return MaterialApp(
      title: 'ChopChain',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: !_isSplashComplete
          ? Theme(
              data: AppTheme.lightTheme,
              child: SplashScreen(
                onInitializationComplete: () {
                  setState(() => _isSplashComplete = true);
                },
              ),
            )
          : BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is Authenticated) {
                  return ChopChainHomeScreen(
                    role: state.user.role,
                    userId: state.user.id,
                  );
                }
                if (_hasCompletedOnboarding) {
                  return Theme(
                    data: AppTheme.lightTheme,
                    child: const OnboardingScreen(),
                  );
                }
                return Theme(
                  data: AppTheme.lightTheme,
                  child: OnboardingSlidesScreen(
                    onCompleted: () async {
                      final db = RepositoryProvider.of<LocalDatabase>(context);
                      await db.into(db.appSettings).insertOnConflictUpdate(
                        AppSettingsCompanion.insert(
                          key: 'has_completed_onboarding',
                          value: 'true',
                        ),
                      );
                      if (mounted) {
                        setState(() => _hasCompletedOnboarding = true);
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
