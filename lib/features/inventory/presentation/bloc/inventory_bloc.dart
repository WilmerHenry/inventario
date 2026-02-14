import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/i_inventory_repository.dart';
import 'inventory_event.dart';
import 'inventory_state.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final IInventoryRepository _repository;

  InventoryBloc(this._repository) : super(InventoryInitial()) {
    // Handler para cargar inventario
    on<LoadInventory>((event, emit) async {
      emit(InventoryLoading());
      try {
        final products = await _repository.getProducts();
        emit(InventoryLoaded(products));
      } catch (e) {
        emit(InventoryError(e.toString()));
      }
    });

    // Handler para búsqueda en tiempo real
    on<SearchInventory>((event, emit) {
      if (state is InventoryLoaded) {
        final currentState = state as InventoryLoaded;
        emit(currentState.copyWithSearch(event.query));
      }
    });

    // Handler para agregar movimiento
    on<AddProductMovement>((event, emit) async {
      try {
        await _repository.addMovement(
          productId: event.productId,
          type: event.type,
          quantity: event.quantity,
          reason: event.reason,
        );

        emit(
          InventoryOperationSuccess(
            'Movimiento registrado: ${event.type == "IN" ? "Entrada" : "Salida"} de ${event.quantity} unidades',
          ),
        );

        add(LoadInventory());
      } catch (e) {
        emit(InventoryError(e.toString()));
      }
    });

    // Handler para cargar logs
    on<LoadInventoryLogs>((event, emit) async {
      emit(InventoryLogsLoading());
      try {
        final logs = await _repository.getLogs(limit: event.limit);
        emit(InventoryLogsLoaded(logs));
      } catch (e) {
        emit(InventoryLogsError(e.toString()));
      }
    });

    // Handler para crear producto
    on<CreateProduct>((event, emit) async {
      try {
        await _repository.addProduct(
          name: event.name,
          sku: event.sku,
          description: event.description,
          initialStock: event.initialStock,
        );

        emit(
          InventoryOperationSuccess(
            'Producto "${event.name}" creado correctamente',
          ),
        );

        add(LoadInventory());
      } catch (e) {
        emit(InventoryError(e.toString()));
      }
    });
  }
}
