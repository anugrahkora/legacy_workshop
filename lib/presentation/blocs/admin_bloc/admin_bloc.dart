import 'dart:async';
import 'dart:developer';

import 'package:disks_desktop/disks_desktop.dart';
import 'package:encrypt/encrypt.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_events.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_states.dart';
import 'package:legacy_workshop/utils/encrypt_decrypt.dart';
import 'package:printing/printing.dart';

class AdminBloc extends Bloc<AdminEvents, AdminState> {
  final PartsRepository partsRepository;
  final BillsRepository billsRepository;
  final EmployeeRepository employeeRepository;
  final PrefsRepo prefsRepo;
  final AdminRepository adminRepository;
  AdminBloc(
    super.initialState, {
    required this.partsRepository,
    required this.billsRepository,
    required this.prefsRepo,
    required this.employeeRepository,
    required this.adminRepository,
  }) {
    on<CheckConfigFileExistsEvent>(_checkConfigFileExists);
    on<CreateAdminPasswordEvent>(_createAdminPassword);
    on<UpdateAdminPasswordEvent>(_updateAdminPassword);
    on<GetAdminPasswordEvent>(_getAdminPassword);
    on<GetDrivesListEvent>(_getDrivesList);
    on<GetPrintersListEvent>(_getPrintersList);
    on<SetDefaultPrimaryDirectory>(_setDefaultPrimaryDir);
    on<SetDefaultBackupDirectory>(_setDefaultBackupDir);
    on<SetDefaultPrinter>(_setDefaultPrinter);
    on<SetConfigEvent>(_setConfig);
    on<GetDefaultPrimaryDirEvent>(_defaultPrimaryDirFetched);
    on<GetDefaultBackupDirEvent>(_defaultBackupDirFetched);
    on<GetDefaultPrinterEvent>(_defaultPrinterFetched);
    on<UpdatePrimaryDirectoryEvent>(_updatePrimaryDir);
    on<UpdateBackupDirectoryEvent>(_updateBackupDir);
    on<UpdateDefaultPrinterEvent>(_updateDefaultPrinter);
  }

  FutureOr<void> _createAdminPassword(
      CreateAdminPasswordEvent event, Emitter<AdminState> emit) async {
    final repository = DisksRepository();
    List<Disk> disks = [];

    try {
      emit(AdminLoadingState(true));
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await adminRepository
          .createAdminPassword(
        event.password,
        path,
      )
          .then((success) {
        if (success) {
          emit(AdminPasswordCreatedState());
        } else {
          emit(
            AdminErrorState("Failed To Create Password"),
          );
        }
      });
    } catch (e) {
      emit(AdminErrorState(e.toString()));
    }
  }

  FutureOr<void> _updateAdminPassword(
      UpdateAdminPasswordEvent event, Emitter<AdminState> emit) async {
    try {
      emit(AdminPasswordUpdateLoadingState(true));
      final repository = DisksRepository();
      List<Disk> disks = [];

      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await adminRepository
          .updateAdminPassword(event.password, path)
          .then((success) async {
        if (success) {
          await Future.delayed(const Duration(seconds: 1));
          emit(AdminPasswordUpdatedState());
        }
      });
    } catch (e) {
      emit(AdminErrorState(e.toString()));
    }
    emit(AdminPasswordUpdateLoadingState(false));
  }

  FutureOr<void> _getAdminPassword(
      GetAdminPasswordEvent event, Emitter<AdminState> emit) async {
    try {
      emit(AdminLoadingState(true));
      final repository = DisksRepository();
      List<Disk> disks = [];

      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await adminRepository.getAdminPassword(path).then((password) {
        if (password != null) {
       
          Encrypted encrypted = encrypt(securityKey, event.adminPassword);
         
       
          if (encrypted.base64 == password) {
            emit(AdminPasswordState(isValid: true));
          } else {
            emit(AdminPasswordState(isValid: false));
          }
        }
      });
    } catch (e) {
      emit(AdminErrorState(e.toString()));
    }
    emit(AdminLoadingState(false));
  }

  _checkConfigFileExists(
    CheckConfigFileExistsEvent event,
    Emitter<AdminState> emit,
  ) async {
    try {
      emit(AdminLoadingState(true));
      final repository = DisksRepository();
      List<Disk> disks = [];

      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await adminRepository.checkIfConfigExists(path).then((exists) {
        if (exists) {
          emit(ConfigFileExitsState());
        } else {
          emit(ConfigFileNotExitsState());
        }
      });
    } catch (e) {
      emit(AdminErrorState(e.toString()));
    }
    emit(AdminLoadingState(false));
  }

  FutureOr<void> _getDrivesList(
    GetDrivesListEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoadingState(true));
    final repository = DisksRepository();
    List<Disk> disks = [];
    List<Mountpoint> drives = [];

    disks = await repository.query;
    if (disks.isNotEmpty) {
      for (var disk in disks) {
        drives.addAll(disk.mountpoints);
      }

      emit(DrivesListFetchedState(drives: drives));
    }
    emit(AdminLoadingState(false));
  }

  FutureOr<void> _setDefaultPrimaryDir(
      SetDefaultPrimaryDirectory event, Emitter<AdminState> emit) async {
    emit(SetPrimaryDirLoadingState(true));
    try {
      final repository = DisksRepository();
      List<Disk> disks = [];
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;

      await adminRepository
          .setDefaultPrimaryDir(
        event.dir,
        path,
      )
          .then((success) {
        if (success) {
          emit(DefaultPrimaryDirectorySetState(dir: event.dir));
        }
      });
    } catch (e) {
      log(e.toString());
      emit(
        AdminErrorState('Failed'),
      );
    }
    emit(SetPrimaryDirLoadingState(false));
  }

  FutureOr<void> _setDefaultBackupDir(
      SetDefaultBackupDirectory event, Emitter<AdminState> emit) async {
    emit(SetBackupDirLoadingState(true));
    try {
      final repository = DisksRepository();
      List<Disk> disks = [];
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;

      await adminRepository
          .setDefaultBackupDir(
        event.dir,
        path,
      )
          .then((success) {
        if (success) {
          emit(DefaultBackupDirectorySetState(dir: event.dir));
        }
      });
    } catch (e) {
      log(e.toString());
      emit(
        AdminErrorState('Failed'),
      );
    }
    emit(SetBackupDirLoadingState(false));
  }

  FutureOr<void> _getPrintersList(
      GetPrintersListEvent event, Emitter<AdminState> emit) async {
    emit(AdminLoadingState(true));
    try {
      await Printing.listPrinters().then((printers) {
        emit(PrinterListFetchedState(printers: printers));
      });
    } catch (e) {
      emit(AdminErrorState('Failed To Fetch Printers'));
    }
  }

  FutureOr<void> _setDefaultPrinter(
      SetDefaultPrinter event, Emitter<AdminState> emit) async {
    emit(SetPrinterLoadingState(true));
    try {
      final repository = DisksRepository();
      List<Disk> disks = [];
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;

      await adminRepository
          .setDefaultPrinterDir(
        event.printer,
        path,
      )
          .then((success) {
        if (success) {
          emit(DefaultPrinterSetState(printer: event.printer));
        }
      });
    } catch (e) {
      log(e.toString());
      emit(
        AdminErrorState('Failed'),
      );
    }
    emit(SetPrinterLoadingState(false));
  }

  FutureOr<void> _setConfig(
    SetConfigEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(ConfigureLoadingState(true));
    final repository = DisksRepository();
    List<Disk> disks = [];

    disks = await repository.query;
    final path = disks.last.mountpoints.first.path;
    try {
      await adminRepository.setConfig(event.config, path).then((success) async {
        if (success) {
          await Future.delayed(const Duration(seconds: 1));
          emit(ConfigurationSetState());
        } else {
          emit(
            AdminErrorState('Failed to setup'),
          );
        }
      });
    } catch (e) {
      log(e.toString());
      emit(
        AdminErrorState('Failed'),
      );
    }
    emit(ConfigureLoadingState(false));
  }

  FutureOr<void> _defaultPrimaryDirFetched(
    GetDefaultPrimaryDirEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoadingState(true));
    try {
      final repository = DisksRepository();
      List<Disk> disks = [];

      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await adminRepository.getDefaultPrimaryDir(path).then((dir) async {
        if (dir != null) {
          emit(DefaultPrimaryDirFetchedState(dir: dir));
        } else {
          emit(
            AdminErrorState('Failed to Fetch Primary Directory'),
          );
        }
      });
    } catch (e) {
      log(e.toString());
      emit(
        AdminErrorState('Failed'),
      );
    }
    emit(AdminLoadingState(false));
  }

  FutureOr<void> _defaultBackupDirFetched(
    GetDefaultBackupDirEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoadingState(true));
    try {
      final repository = DisksRepository();
      List<Disk> disks = [];

      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await adminRepository.getDefaultBackupDir(path).then((dir) async {
        if (dir != null) {
          emit(DefaultBackupDirFetchedState(dir: dir));
        } else {
          emit(
            AdminErrorState('Failed to Fetch Backup Directory'),
          );
        }
      });
    } catch (e) {
      log(e.toString());
      emit(
        AdminErrorState('Failed'),
      );
    }
    emit(AdminLoadingState(false));
  }

  FutureOr<void> _defaultPrinterFetched(
    GetDefaultPrinterEvent event,
    Emitter<AdminState> emit,
  ) async {
    try {
      final repository = DisksRepository();
      List<Disk> disks = [];

      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await adminRepository.getDefaultPrinterDir(path).then((dir) async {
        if (dir != null) {
          emit(DefaultPrinterFetchedState(dir: dir));
        } else {
          emit(
            AdminErrorState('Failed to Fetch Printer'),
          );
        }
      });
    } catch (e) {
      emit(
        AdminErrorState('Failed'),
      );
    }
    emit(AdminLoadingState(false));
  }

  FutureOr<void> _updatePrimaryDir(
    UpdatePrimaryDirectoryEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoadingState(true));
    final repository = DisksRepository();
    List<Disk> disks = [];

    disks = await repository.query;
    final path = disks.last.mountpoints.first.path;
    try {
      await adminRepository
          .updatePrimaryDir(event.dir, path)
          .then((success) async {
        if (success) {
          await Future.delayed(const Duration(seconds: 1));
          add(GetDrivesListEvent());
          add(GetDefaultPrimaryDirEvent());
          emit(PrimaryDirUpdatedState());
        } else {
          emit(
            AdminErrorState('Failed to Update Primary Dir'),
          );
        }
      });
    } catch (e) {
      log(e.toString());
      emit(
        AdminErrorState('Failed'),
      );
    }
    emit(AdminLoadingState(false));
  }

  FutureOr<void> _updateBackupDir(
    UpdateBackupDirectoryEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoadingState(true));
    final repository = DisksRepository();
    List<Disk> disks = [];

    disks = await repository.query;
    final path = disks.last.mountpoints.first.path;
    try {
      await adminRepository
          .updateBackupDir(event.dir, path)
          .then((success) async {
        if (success) {
          await Future.delayed(const Duration(seconds: 1));
          add(GetDrivesListEvent());
          add(GetDefaultBackupDirEvent());
          emit(BackupDirUpdatedState());
        } else {
          emit(
            AdminErrorState('Failed to Update Backup Dir'),
          );
        }
      });
    } catch (e) {
      log(e.toString());
      emit(
        AdminErrorState('Failed'),
      );
    }
    emit(AdminLoadingState(false));
  }

  FutureOr<void> _updateDefaultPrinter(
      UpdateDefaultPrinterEvent event, Emitter<AdminState> emit) async {
    emit(AdminLoadingState(true));
    final repository = DisksRepository();
    List<Disk> disks = [];

    disks = await repository.query;
    final path = disks.last.mountpoints.first.path;
    try {
      await adminRepository
          .updateDefaultPrinterDir(event.dir, path)
          .then((success) async {
        if (success) {
          await Future.delayed(const Duration(seconds: 1));
          add(GetDrivesListEvent());
          add(GetDefaultBackupDirEvent());
          emit(DefaultPrinterUpdatedState());
        } else {
          emit(
            AdminErrorState('Failed to Update Default Printer'),
          );
        }
      });
    } catch (e) {
      log(e.toString());
      emit(
        AdminErrorState('Failed'),
      );
    }
    emit(AdminLoadingState(false));
  }
}
