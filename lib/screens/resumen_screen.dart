import 'package:flutter/widgets.dart';
import '../utils/movimientos_provider.dart';

class ResumenScreen extends StatelessWidget {
  const ResumenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // acceso defensivo al provider para evitar excepción si no está envuelto
    final provider = (() {
      try {
        return MovimientosProvider.of(context);
      } catch (_) {
        return null;
      }
    })();

    if (provider == null) {
      return Padding(
        padding: const EdgeInsets.all(14),
        child: Center(child: Text('MovimientosProvider no encontrado. Asegura envolver la app con MovimientosProvider en main.dart', style: const TextStyle(color: Color(0xFFB00020)))),
      );
    }

    final ingresos = provider.totalIngresos();
    final gastos = provider.totalGastos();
    final balance = ingresos - gastos;

    Widget fila(String etiqueta, String valor, {Color color = const Color(0xFF333333)}) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(etiqueta, style: const TextStyle(fontSize: 16, color: Color(0xFFFFFFFF))),
            Text(valor, style: TextStyle(fontSize: 16, color: color)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabecera con gradiente
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF113252), Color(0xFF164A6E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: const Text('Resumen', style: TextStyle(fontSize: 20, color: Color(0xFFFFFFFF))),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF0F3558), borderRadius: BorderRadius.circular(8)),
            child: Column(
              children: [
                fila('Total ingresos', ingresos.toStringAsFixed(2), color: const Color(0xFF2E7D32)),
                fila('Total gastos', gastos.toStringAsFixed(2), color: const Color(0xFF7B0F0F)), // rojo vino
                // separador ligero
                Container(height: 12, alignment: Alignment.center, child: Container(height: 1, color: const Color(0xFF10324D))),
                fila('Balance', balance.toStringAsFixed(2), color: balance >= 0 ? const Color(0xFF2E7D32) : const Color(0xFF7B0F0F)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('Movimientos recientes', style: TextStyle(fontSize: 16, color: Color(0xFFFFFFFF))),
          const SizedBox(height: 8),
          Expanded(
            child: provider.movimientos.isEmpty
                ? Center(child: Text('No hay movimientos', style: const TextStyle(color: Color(0xFFBFD6FF))))
                : ListView.builder(
                    itemCount: provider.movimientos.length,
                    itemBuilder: (context, i) {
                      final m = provider.movimientos[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFF0F3558), borderRadius: BorderRadius.circular(6)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(m.concepto, style: const TextStyle(fontSize: 15, color: Color(0xFFFFFFFF))),
                              const SizedBox(height: 6),
                              Text('${m.categoria} • ${m.fecha.year}-${m.fecha.month.toString().padLeft(2, '0')}-${m.fecha.day.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 12, color: Color(0xFFBFD6FF))),
                            ]),
                            Text((m.tipo == 'Ingreso' ? '+' : '-') + m.monto.toStringAsFixed(2),
                                style: TextStyle(fontSize: 15, color: m.tipo == 'Ingreso' ? const Color(0xFF2E7D32) : const Color(0xFF7B0F0F))),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}