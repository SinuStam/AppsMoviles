import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import '../utils/movimientos_provider.dart';
import '../models/movimiento.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  _HistorialScreenState createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = MovimientosProvider.of(context);
    final movimientos = provider.movimientos;

    Future<bool> confirmEliminar(Movimiento m) async {
      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: true, // Permite cerrar el cuadro al hacer clic fuera
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Eliminar movimiento'),
            content: Text('¿Eliminar "${m.concepto}" por ${m.monto.toStringAsFixed(2)}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text('Eliminar'),
              ),
            ],
          );
        },
      );
      return result == true;
    }

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Cabecera con gradiente
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF113252), Color(0xFF164A6E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          child: const Text('Historial', style: TextStyle(fontSize: 20, color: Color(0xFFFFFFFF))),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: movimientos.isEmpty
              ? Center(child: Text('No hay movimientos registrados', style: const TextStyle(color: Color(0xFFBFD6FF))))
              : ListView.builder(
                  itemCount: movimientos.length,
                  itemBuilder: (context, i) {
                    final m = movimientos[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: const Color(0xFF0F3558), borderRadius: BorderRadius.circular(6)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.concepto, style: const TextStyle(fontSize: 15, color: Color(0xFFFFFFFF))),
                              const SizedBox(height: 6),
                              Text(m.categoria, style: const TextStyle(fontSize: 12, color: Color(0xFFBFD6FF))),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                (m.tipo == 'Ingreso' ? '+' : '-') + m.monto.toStringAsFixed(2),
                                style: TextStyle(
                                  fontSize: 15,
                                  color: m.tipo == 'Ingreso' ? const Color(0xFF2E7D32) : const Color(0xFF7B0F0F),
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'Eliminar') {
                                    final confirmar = await confirmEliminar(m);
                                    if (confirmar) provider.removeMovimiento(m.id);
                                  }
                                },
                                itemBuilder: (BuildContext context) => [
                                  const PopupMenuItem(
                                    value: 'Eliminar',
                                    child: Text('Eliminar'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

// detalle y ScaffoldLike se mantienen igual que antes
class DetalleMovimiento extends StatelessWidget {
  final Movimiento m;
  const DetalleMovimiento({super.key, required this.m});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        GestureDetector(onTap: () => Navigator.of(context).pop(), child: const Text('← Volver', style: TextStyle(color: Color(0xFFBFD6FF)))),
        const SizedBox(height: 12),
        Text(m.concepto, style: const TextStyle(fontSize: 20, color: Color(0xFFFFFFFF))),
        const SizedBox(height: 8),
        Text('Monto: ${m.monto.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, color: Color(0xFFFFFFFF))),
        const SizedBox(height: 6),
        Text('Tipo: ${m.tipo}', style: const TextStyle(fontSize: 16, color: Color(0xFFFFFFFF))),
        const SizedBox(height: 6),
        Text('Categoría: ${m.categoria}', style: const TextStyle(fontSize: 16, color: Color(0xFFFFFFFF))),
        const SizedBox(height: 6),
        Text('Fecha: ${m.fecha.year}-${m.fecha.month.toString().padLeft(2, '0')}-${m.fecha.day.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 14, color: Color(0xFFBFD6FF))),
      ]),
    );
  }
}

class ScaffoldLike extends StatelessWidget {
  final Widget child;
  const ScaffoldLike({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(color: const Color(0xFF0A2340), child: SafeArea(child: child));
  }
}