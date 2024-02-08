import 'dart:async';
import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_event.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_state.dart';

class PartsBloc extends Bloc<PartsEvent, PartsState> {
  final PartsRepository partsRepository;
  final PrefsRepo prefsRepo;
  final AdminRepository adminRepository;
  PartsBloc(super.initialState,
      {required this.partsRepository,
      required this.prefsRepo,
      required this.adminRepository}) {
    on<FetchPartsListEvent>(_fetchPartsList);

    on<AddNewPartEvent>(_addNewPart);
    on<CheckIfItemExists>(_checkIfItemExists);
    on<UpdateItemEvent>(_updateItem);
    on<FetchLowStockItemsListEvent>(_fetchLowStockItems);
    on<AddStockEvent>(_addStockEvent);
  }

  Future<String?> _fetchPrimaryDirectory() async {
    final repository = DisksRepository();
    List<Disk> disks = [];

    disks = await repository.query;
    final path = disks.last.mountpoints.first.path;
    return await adminRepository.getDefaultPrimaryDir(path);
  }

  FutureOr<void> _fetchPartsList(
      FetchPartsListEvent event, Emitter<PartsState> emit) async {
    emit(PartsLoadingState(true));

    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await partsRepository
            .getItems(path)
            .then((parts) => emit(PartsListFetchedState(parts: parts)));
      } else {
        emit(PartsErrorState(
          AppStrings.failedToFetchDefaultDirectory,
        ));
      }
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
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await partsRepository.addItem(path, event.newItem).then((success) {
          if (success) {
            emit(NewPartAddedState(newItem: event.newItem));
            add(FetchPartsListEvent());
          } else {
            emit(PartsErrorState('Failed to add Item'));
          }
        });
      } else {
        emit(PartsErrorState(
          AppStrings.failedToFetchDefaultDirectory,
        ));
      }
    } catch (e) {
      emit(PartsErrorState(e.toString()));
    }
    emit(PartsLoadingState(false));
  }

  FutureOr<void> _checkIfItemExists(
      CheckIfItemExists event, Emitter<PartsState> emit) async {
    emit(ItemCheckLoadingState(true));

    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await partsRepository
            .checkItemExists(path, event.itemId, event.itemName)
            .then((status) {
          emit(ItemExistsStatusState(itemExists: status));
        });
      } else {
        emit(PartsErrorState(
          AppStrings.failedToFetchDefaultDirectory,
        ));
      }
    } catch (e) {
      emit(PartsErrorState(e.toString()));
    }
    emit(ItemCheckLoadingState(false));
  }

  FutureOr<void> _updateItem(
      UpdateItemEvent event, Emitter<PartsState> emit) async {
    emit(ItemUpdatingState(true));
    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await partsRepository.updateItem(path, event.item).then((updated) {
          if (updated) {
            add(FetchPartsListEvent());
            emit(ItemUpdatedState());
          }
        });
      } else {
        emit(PartsErrorState(
          AppStrings.failedToFetchDefaultDirectory,
        ));
      }
    } catch (e) {
      emit(PartsErrorState(e.toString()));
    }
    emit(ItemUpdatingState(false));
  }

  FutureOr<void> _fetchLowStockItems(
      FetchLowStockItemsListEvent event, Emitter<PartsState> emit) async {
    emit(PartsLoadingState(true));
    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await partsRepository.getItems(path).then((parts) {
          List<Item> lowStockItems = [];
          for (var item in parts) {
            if (item.stock == null && item.minStock==null) {
              lowStockItems.add(item);
            } else if (item.stock != null && item.minStock!=null&&
                item.stock! < item.minStock!) {
              lowStockItems.add(item);
            }
          }

          emit(LowStockPartsListFetchedState(parts: lowStockItems));
        });
      } else {
        emit(PartsErrorState(
          AppStrings.failedToFetchDefaultDirectory,
        ));
      }
    } catch (e) {
      emit(PartsErrorState(e.toString()));
    }
    emit(PartsLoadingState(false));
  }

  FutureOr<void> _addStockEvent(AddStockEvent event, Emitter<PartsState> emit)async {
     emit(AddStockLoadingState(true));
   try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
Item itemToAddStock=event.item.copyWith(
  stock: event.totalStock,
);
        await partsRepository.updateItem(path, itemToAddStock).then((updated) {
          if (updated) {
            add(FetchPartsListEvent());
            emit(StockAddedState());
          }
        });
      } else {
        emit(PartsErrorState(
          AppStrings.failedToFetchDefaultDirectory,
        ));
      }
    } catch (e) {
      emit(PartsErrorState(e.toString()));
    }
    emit(AddStockLoadingState(false));
  }
}
