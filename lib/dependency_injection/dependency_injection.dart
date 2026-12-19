import 'package:get_it/get_it.dart';
import 'package:disks_desktop/disks_desktop.dart';
import 'package:legacy_workshop/data/data_source/admin/admin_api_impl.dart';
import 'package:legacy_workshop/data/data_source/bills/bills_api_impl.dart';
import 'package:legacy_workshop/data/data_source/employee/employee_api_impl.dart';
import 'package:legacy_workshop/data/data_source/parts/parts_api_impl.dart';
import 'package:legacy_workshop/data/network/network_util.dart';
import 'package:legacy_workshop/data/repository/admin/admin_repo_impl.dart';
import 'package:legacy_workshop/data/repository/bills/bills_repository_impl.dart';
import 'package:legacy_workshop/data/repository/employee/employee_repo_impl.dart';
import 'package:legacy_workshop/data/repository/local_prefs_repo/local_prefs_repo.dart';
import 'package:legacy_workshop/data/repository/parts/parts_repository_impl.dart';
import 'package:legacy_workshop/data/shared_prefs/shared_prefs.dart';
import 'package:legacy_workshop/domain/api/admin_api/admin_api.dart';
import 'package:legacy_workshop/domain/api/bills_api/bills_api.dart';
import 'package:legacy_workshop/domain/api/employee_api/employee_api.dart';
import 'package:legacy_workshop/domain/api/parts_api/parts_api.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';

final getIt = GetIt.instance;

class DependencyInjector {

  static Future<void> setupDependencies() async {
    getIt.registerSingletonAsync<AppSharedPrefs>(() async {
      return AppSharedPrefs.getInstance();
    });
    //we will declare the dependency injections here
    getIt.registerLazySingleton<PrefsRepo>(
      () => LocalPrefsRepoImpl(
        appPrefs: getIt<AppSharedPrefs>(),
      ),
    );

     getIt.registerLazySingleton<AdminApi>(
      () => AdminApiImpl(),
    );
    getIt.registerLazySingleton<AdminRepository>(
      () => AdminRepositoryImpl(adminApi: getIt<AdminApi>()),
    );
    getIt.registerLazySingleton<NetworkUtil>(
      () => NetworkUtil(),
    );
    getIt.registerLazySingleton<DisksRepository>(
      () => DisksRepository(),
    );

    
    getIt.registerLazySingleton<PartsApi>(
      () => PartsApiImpl(repository: getIt<DisksRepository>(),
      adminRepository: getIt<AdminRepository>(),
      ),
    );
    getIt.registerLazySingleton<PartsRepository>(
      () => PartsRepositoryImpl(partsApiImpl: getIt<PartsApi>()),
    );
    getIt.registerLazySingleton<EmployeeApi>(
      () => EmployeeApiImpl(),
    );
    getIt.registerLazySingleton<EmployeeRepository>(
      () => EmployeeRepoImpl(employeeApi: getIt<EmployeeApi>()),
    );
    getIt.registerLazySingleton<BillsApi>(
      () => BillsApiImpl(
        adminRepository: getIt<AdminRepository>(),
      ),
    );
    getIt.registerLazySingleton<BillsRepository>(
      () => BillsRepositoryImpl(billsApi: getIt<BillsApi>()),
    );
   
  }}