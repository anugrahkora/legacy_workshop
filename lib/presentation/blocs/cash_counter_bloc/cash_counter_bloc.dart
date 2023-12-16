import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/cash_counter_bloc/cash_counter_event.dart';
import 'package:legacy_workshop/presentation/blocs/cash_counter_bloc/cash_counter_state.dart';

class CashCounterBloc extends Bloc<CashCounterEvent, CashCounterState> {
  CashCounterBloc(
    super.initialState,
  );
}
