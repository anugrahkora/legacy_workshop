import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/reports_bloc/reports_event.dart';

class ReportsBloc extends Bloc<ReportsEvent, ReportsEvent> {
  final PartsRepository partsRepository;
  final BillsRepository billsRepository;
  final EmployeeRepository employeeRepository;
  final PrefsRepo prefsRepo;
  
  ReportsBloc(super.initialState,
      {required this.partsRepository,
      required this.billsRepository,
      required this.prefsRepo,
      required this.employeeRepository,}) {
  
  }
 
}