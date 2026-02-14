import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// --- TUS IMPORTACIONES ---
import 'config/theme/app_theme.dart';
import 'features/inventory/data/repositories/supabase_inventory_repository.dart';
import 'features/inventory/domain/repositories/i_inventory_repository.dart';
import 'features/inventory/presentation/bloc/inventory_bloc.dart';
import 'features/inventory/presentation/bloc/inventory_event.dart';
import 'features/inventory/presentation/pages/inventory_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inicialización de Supabase (Asegúrate de tener tus keys aquí)
  await Supabase.initialize(
    url: 'https://gmgweoffelizrmrvnhhx.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdtZ3dlb2ZmZWxpenJtcnZuaGh4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzEwODMzMzAsImV4cCI6MjA4NjY1OTMzMH0.FvislXx4OkP0nat0gZQ1BCUZ77ykKQyHrmdEpksHkP8',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 2. Definición del Repositorio
    return RepositoryProvider<IInventoryRepository>(
      create: (context) =>
          SupabaseInventoryRepository(Supabase.instance.client),
      child: MultiBlocProvider(
        providers: [
          // 3. Definición del BLoC
          BlocProvider<InventoryBloc>(
            create: (context) => InventoryBloc(
              RepositoryProvider.of<IInventoryRepository>(context),
            )..add(LoadInventory()), // Carga inicial de datos
          ),
        ],
        child: GestureDetector(
          // UX PRO: Cerrar teclado al tocar fuera de inputs
          onTap: () {
            final FocusScopeNode currentFocus = FocusScope.of(context);
            if (!currentFocus.hasPrimaryFocus &&
                currentFocus.focusedChild != null) {
              FocusManager.instance.primaryFocus?.unfocus();
            }
          },
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Daitec Inventario',
            // Usamos nuestro tema centralizado profesional
            theme: AppTheme.darkTheme,
            // Punto de entrada: La lista de inventario
            home: const InventoryPage(),
          ),
        ),
      ),
    );
  }
}
