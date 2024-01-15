import 'dart:async';
import 'dart:developer';
import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_event.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_state.dart';

class PartsBloc extends Bloc<PartsEvent, PartsState> {
  final PartsRepository partsRepository;
  final PrefsRepo prefsRepo;
  PartsBloc(super.initialState,
      {required this.partsRepository, required this.prefsRepo}) {
    on<FetchPartsListEvent>(_fetchPartsList);

    on<AddNewPartEvent>(_addNewPart);
    on<CheckIfItemExists>(_checkIfItemExists);
    on<UpdateItemEvent>(_updateItem);
    on<FetchLowStockItemsListEvent>(_fetchLowStockItems);
  }
  final repository = DisksRepository();
  List<Disk> disks = [];
  FutureOr<void> _fetchPartsList(
      FetchPartsListEvent event, Emitter<PartsState> emit) async {
    emit(PartsLoadingState(true));
    try {
      await partsRepository
          .getItems('path')
          .then((parts) => emit(PartsListFetchedState(parts: parts)));
    } catch (e) {
      emit(PartsErrorState(e.toString()));
    }
    emit(PartsLoadingState(false));
  }

  FutureOr<void> _addNewPart(
    AddNewPartEvent event,
    Emitter<PartsState> emit,
  ) async {
    emit(PartsLoadingState(true));

    try {
      await partsRepository.addItem('path', event.newItem).then((success) {
        if (success) {
          emit(NewPartAddedState(newItem: event.newItem));
          add(FetchPartsListEvent());
        } else {
          emit(PartsErrorState('Failed to add Item'));
        }
      });
    } catch (e) {
      emit(PartsErrorState(e.toString()));
    }
    emit(PartsLoadingState(false));
  }

  FutureOr<void> _checkIfItemExists(
      CheckIfItemExists event, Emitter<PartsState> emit) async {
    emit(ItemCheckLoadingState(true));

    try {
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await partsRepository
          .checkItemExists(path, event.itemId, event.itemName)
          .then((status) {
        emit(ItemExistsStatusState(itemExists: status));
      });
    } catch (e) {
      emit(PartsErrorState(e.toString()));
    }
    emit(ItemCheckLoadingState(false));
  }

  FutureOr<void> _updateItem(
      UpdateItemEvent event, Emitter<PartsState> emit) async {
    emit(ItemUpdatingState(true));
    try {
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await partsRepository.updateItem(path, event.item).then((updated) {
        if (updated) {
          add(FetchPartsListEvent());
          emit(ItemUpdatedState());
        }
      });
    } catch (e) {
      emit(PartsErrorState(e.toString()));
    }
    emit(ItemUpdatingState(false));
  }

  FutureOr<void> _fetchLowStockItems(FetchLowStockItemsListEvent event, Emitter<PartsState> emit) async{
     emit(PartsLoadingState(true));
    try {
      await partsRepository
          .getItems('path')
          .then((parts){
            List<Item> lowStockItems=[];
            for (var item in parts) {
            if (item.stock == null) {
              lowStockItems.add(item);
            } else if (item.stock != null && item.stock! < event.lowStockItemLimit) {
               lowStockItems.add(item);
            }
        
        }


 emit(LowStockPartsListFetchedState(parts: lowStockItems));
          } 
         );
    } catch (e) {
      emit(PartsErrorState(e.toString()));
    }
    emit(PartsLoadingState(false));
  }
}
