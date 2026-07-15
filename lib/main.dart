import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chopchain/core/services/storage_service.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_bloc.dart';
import 'package:chopchain/features/auth/presentation/controller/auth_event.dart';
import 'package:chopchain/features/home/presentation/controller/catalog/catalog_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/catalog/catalog_event.dart';
import 'package:chopchain/features/home/presentation/controller/order/order_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_bloc.dart';
import 'package:chopchain/features/home/presentation/controller/driver/driver_event.dart';
import 'package:chopchain/core/theme/theme_cubit.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final localDatabase = LocalDatabase();

  runApp(
    RepositoryProvider<LocalDatabase>.value(
      value: localDatabase,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (context) => ThemeCubit()),
          BlocProvider<AuthBloc>(
            create: (context) =>
                AuthBloc(database: localDatabase)..add(AppStarted()),
          ),
          BlocProvider<CatalogBloc>(
            create: (context) =>
                CatalogBloc(database: localDatabase)..add(LoadCatalog()),
          ),
          BlocProvider<OrderBloc>(
            create: (context) => OrderBloc(database: localDatabase),
          ),
          BlocProvider<DriverBloc>(
            create: (context) =>
                DriverBloc(database: localDatabase)
                  ..add(LoadAvailableDeliveries()),
          ),
        ],
        child: const ChopChainApp(),
      ),
    ),
  );
}
