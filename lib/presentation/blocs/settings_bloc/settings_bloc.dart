import 'dart:async';

import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/settings_bloc/settings_event.dart';
import 'package:legacy_workshop/presentation/blocs/settings_bloc/settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final PartsRepository partsRepository;
  final BillsRepository billsRepository;
  final EmployeeRepository employeeRepository;
  final PrefsRepo prefsRepo;
  
  SettingsBloc(super.initialState,
      {required this.partsRepository,
      required this.billsRepository,
      required this.prefsRepo,
      required this.employeeRepository,}) {
    on<GetDrivesListEvent>(_getDrivesList);
    on<GetDefaultPrimaryDirectory>(_getDefaultPrimaryDirectory);
    on<SetDefaultPrimaryDirectory>(_setDefaultPrimaryDir);
  }
 

  FutureOr<void> _getDrivesList(GetDrivesListEvent event, Emitter<SettingsState> emit)async {
    final repository = DisksRepository();
    List<Disk> disks = [];
  List<Mountpoint> drives=[];

    disks = await repository.query;
    if(disks.isNotEmpty){
for (var disk in disks) {
  drives.addAll(disk.mountpoints); 

}

emit(DrivesListFetchedState(drives: drives));
    }

  }

  FutureOr<void> _getDefaultPrimaryDirectory(GetDefaultPrimaryDirectory event, Emitter<SettingsState> emit,) async{
    final dir=prefsRepo.getPrimaryDirectory();

    emit(DefaultPrimaryDirectoryFetchedState(defaultPrimaryDirectoryPath: dir));

    
    
  }

  FutureOr<void> _setDefaultPrimaryDir(SetDefaultPrimaryDirectory event, Emitter<SettingsState> emit,) async{
    emit(SettingsLoadingState(true));
    final success=await prefsRepo.setPrimaryDirectory(event.dir);
    if(success){
      emit(DefaultPrimaryDirectorySetState());
    }else{
      emit(SettingsErrorState(message: 'Failed To Set Default Primary Directory'));
    }
  }
}