import 'dart:async';
import 'dart:developer';
import 'package:disks_desktop/disks_desktop.dart';
import 'package:encrypt/encrypt.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_event.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_state.dart';
import 'package:legacy_workshop/utils/disk_helper.dart';
import 'package:legacy_workshop/utils/encrypt_decrypt.dart';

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
    on<GetAdminPasswordEvent>(_getAdminPassword);
    on<GetBrandsListEvent>(_getBrandsList);
    on<GetCatrgoryListEvent>(_getCategoryList);
    on<DeletePartsEvent>(_deletePartsEvent);
  }

  Future<String?> _fetchPrimaryDirectory() async {
    final path = await DiskHelper.getConfigBasePath();
    if (path == null) return null;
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
      await partsRepository.addItem(event.newItem).then((success) {
        if (success) {
          emit(NewPartAddedState(newItem: event.newItem));
          add(FetchPartsListEvent());
          add(GetBrandsListEvent());
          add(GetCatrgoryListEvent());
        } else {
          emit(PartsErrorState('Failed to add Item'));
        }
      });
    } catch (e) {
      log(e.toString());
      emit(PartsErrorState(AppStrings.operationFailed));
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
            .checkItemExists(
          path,
          event.itemId,
        )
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
        await partsRepository.updateItem(path, event.item,event.itemId).then((updated) {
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
        await partsRepository.getLowStockItems(path).then((parts) {
         emit(LowStockPartsListFetchedState(parts: parts));

          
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

  FutureOr<void> _addStockEvent(
      AddStockEvent event, Emitter<PartsState> emit) async {
    emit(AddStockLoadingState(true));
    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        Item itemToAddStock = event.item.copyWith(
          stock: event.totalStock,
        );
        await partsRepository.updateItem(path, itemToAddStock,event.item.itemId).then((updated) {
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

  FutureOr<void> _getAdminPassword(GetAdminPasswordEvent event, Emitter<PartsState> emit) async{
     try {
      emit(AdminPasswordLoadingState(true));
      final path = await DiskHelper.getConfigBasePath();
      if (path == null) {
        emit(AdminPasswordState(isValid: false));
        emit(AdminPasswordLoadingState(false));
        return;
      }
      await adminRepository.getAdminPassword(path).then((password) async {
        if (password != null) {
          Encrypted encrypted = encrypt(securityKey, event.adminPassword);
          if (encrypted.base64 == password) {
            emit(AdminPasswordState(isValid: true));
          } else {
            emit(AdminPasswordState(isValid: false));
          }
        } else {
          emit(AdminPasswordState(isValid: false));
        }
      });
    } catch (e) {
      emit(PartsErrorState("Failed To Check Admin Password",));
    }
    emit(AdminPasswordLoadingState(false));
  }

  FutureOr<void> _getBrandsList(GetBrandsListEvent event, Emitter<PartsState> emit)async {
     emit(PartsLoadingState(true));
    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await partsRepository.getBrands(path).then((brands) {
         brands.remove('');
         emit(BrandsListFetchedState(brands: brands));

          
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

  FutureOr<void> _getCategoryList(GetCatrgoryListEvent event, Emitter<PartsState> emit) async{
      emit(PartsLoadingState(true));
    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await partsRepository.getCatrgories(path).then((category) {
         category.remove('');
         emit(CateogryListFetchedState(category: category));

          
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

  FutureOr<void> _deletePartsEvent(DeletePartsEvent event, Emitter<PartsState> emit) async{
    emit(PartsDeleteLoadingState(true));
    try {
       await partsRepository.deleteItem( event.item).then((deleted) {
          if (deleted) {
            add(FetchPartsListEvent());
            emit(PartDeleteSuccessState());
          }
        });
    } catch (e) {
      emit(PartsErrorState(e.toString()));
    }
    emit(PartsDeleteLoadingState(false));
  }
}
