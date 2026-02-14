import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product.dart';
import '../bloc/inventory_bloc.dart';
import '../bloc/inventory_event.dart';
import '../bloc/inventory_state.dart';
import '../widgets/movement_dialog.dart';

class ProductDetailPage extends StatelessWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return BlocListener<InventoryBloc, InventoryState>(
      listener: (context, state) {
        if (state is InventoryOperationSuccess) {
          // Mostrar Snackbar de éxito
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFF00F2FF)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      state.message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF0D1117),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: Color(0xFF00F2FF), width: 1),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
          // Volver a la página anterior después del éxito
          Navigator.pop(context);
        } else if (state is InventoryError) {
          // Mostrar Snackbar de error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.redAccent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      state.message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF0D1117),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: Colors.redAccent, width: 1),
              ),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(product.name.toUpperCase()),
          backgroundColor: Colors.transparent,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoSection("ASSET_ID", product.id),
              const SizedBox(height: 20),
              _buildInfoSection("SKU", product.sku ?? 'N/A'),
              const SizedBox(height: 20),
              _buildStockSection(product.stockQuantity),

              if (product.description != null) ...[
                const SizedBox(height: 20),
                _buildInfoSection("DESCRIPTION", product.description!),
              ],

              const Spacer(),

              const Text(
                "LOG_MOVEMENT",
                style: TextStyle(
                  letterSpacing: 2,
                  color: Color(0xFF00F2FF),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(color: Color(0xFF00F2FF)),
              const SizedBox(height: 20),

              Row(
                children: [
                  // Botón de Salida (OUT)
                  Expanded(
                    child: _buildActionButton(
                      context,
                      label: "REMOVE (OUT)",
                      color: Colors.redAccent,
                      icon: Icons.remove_circle_outline,
                      onTap: () => _showMovementDialog(context, 'OUT'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Botón de Entrada (IN)
                  Expanded(
                    child: _buildActionButton(
                      context,
                      label: "ADD (IN)",
                      color: const Color(0xFF00F2FF),
                      icon: Icons.add_circle_outline,
                      onTap: () => _showMovementDialog(context, 'IN'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showMovementDialog(BuildContext context, String type) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => MovementDialog(
        productName: product.name,
        currentStock: product.stockQuantity,
        movementType: type,
      ),
    );

    if (result != null && context.mounted) {
      // Disparar el evento con los datos del diálogo
      context.read<InventoryBloc>().add(
        AddProductMovement(
          productId: product.id,
          type: type,
          quantity: result['quantity'] as int,
          reason: result['reason'] as String?,
        ),
      );
    }
  }

  Widget _buildInfoSection(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildStockSection(int stock) {
    final isLow = stock < 5;
    final color = isLow ? Colors.redAccent : const Color(0xFF00F2FF);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CURRENT_STOCK',
                style: TextStyle(
                  color: color.withValues(alpha: 0.8),
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$stock',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                  color: color,
                ),
              ),
            ],
          ),
          Icon(
            isLow ? Icons.warning_amber_rounded : Icons.check_circle,
            color: color,
            size: 48,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(8),
          color: color.withValues(alpha: 0.1),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
