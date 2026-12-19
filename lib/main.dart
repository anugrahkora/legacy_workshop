import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/dependency_injection/dependency_injection.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_states.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_state.dart';
import 'package:legacy_workshop/presentation/blocs/cash_counter_bloc/cash_counter_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/cash_counter_bloc/cash_counter_state.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_state.dart';
import 'package:legacy_workshop/presentation/blocs/employee_bloc/employee_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/employee_bloc/employee_states.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_state.dart';
import 'package:legacy_workshop/presentation/blocs/settings_bloc/settings_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/settings_bloc/settings_state.dart';

import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:window_manager/window_manager.dart';

final getIt = GetIt.instance;
void main() async {
  sqfliteFfiInit();
  WidgetsFlutterBinding.ensureInitialized();

  await DependencyInjector.setupDependencies();
  await getIt.allReady();

  if (Platform.isWindows) {
    await windowManager.ensureInitialized();

    WindowOptions windowOptions = const WindowOptions(
      title: appName,
      titleBarStyle: TitleBarStyle.normal,
      minimumSize: Size(1400, 800),
      center: true,
    );

    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<EmployeeBloc>(
          create: (_) => EmployeeBloc(
            EmployeeInitialState(),
            employeeRepository: getIt<EmployeeRepository>(),
            prefsRepo: getIt<PrefsRepo>(),
          ),
        ),
        BlocProvider<BillsBloc>(
          create: (_) => BillsBloc(
            BillsInitialState(),
            partsRepository: getIt<PartsRepository>(),
            billsRepository: getIt<BillsRepository>(),
            employeeRepository: getIt<EmployeeRepository>(),
            prefsRepo: getIt<PrefsRepo>(),
            adminRepository: getIt<AdminRepository>(),
          ),
        ),
        BlocProvider<SettingsBloc>(
          create: (_) => SettingsBloc(
            SettingsInitialState(),
            partsRepository: getIt<PartsRepository>(),
            billsRepository: getIt<BillsRepository>(),
            employeeRepository: getIt<EmployeeRepository>(),
            prefsRepo: getIt<PrefsRepo>(),
          ),
        ),
        BlocProvider<AdminBloc>(
          create: (_) => AdminBloc(
            AdminInitialState(),
            partsRepository: getIt<PartsRepository>(),
            billsRepository: getIt<BillsRepository>(),
            employeeRepository: getIt<EmployeeRepository>(),
            prefsRepo: getIt<PrefsRepo>(),
            adminRepository: getIt<AdminRepository>(),
          ),
        ),
        BlocProvider<PartsBloc>(
          create: (_) => PartsBloc(
            PartsInitialState(),
            partsRepository: getIt<PartsRepository>(),
            prefsRepo: getIt<PrefsRepo>(),
            adminRepository: getIt<AdminRepository>(),
          ),
        ),
        BlocProvider<CashCounterBloc>(
          create: (_) => CashCounterBloc(
            CashCounterInitialState(),
            partsRepository: getIt<PartsRepository>(),
            billsRepository: getIt<BillsRepository>(),
            employeeRepository: getIt<EmployeeRepository>(),
            prefsRepo: getIt<PrefsRepo>(),
            adminRepository: getIt<AdminRepository>(),
          ),
        ),
        BlocProvider<DashBoardBloc>(
          create: (_) => DashBoardBloc(
            DashBoardInitialState(),
            partsRepository: getIt<PartsRepository>(),
            billsRepository: getIt<BillsRepository>(),
            employeeRepository: getIt<EmployeeRepository>(),
            prefsRepo: getIt<PrefsRepo>(),
            adminRepository: getIt<AdminRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        routes: AppRoutes.routes,
        initialRoute: AppRoutes.home,
        theme: ThemeData.light().copyWith(
            scrollbarTheme: const ScrollbarThemeData().copyWith(
          thumbColor: MaterialStateProperty.all(Colors.grey[500]),
        )),
      ),
    );
  }
}
