import 'package:flutter/material.dart';
import 'screens/resumen_screen.dart';
import 'screens/listado_screen.dart';
import 'screens/registro_screen.dart';
import 'utils/movimientos_provider.dart';

void main() {
  runApp(MovimientosProvider(
    child: MaterialApp(
      theme: ThemeData(
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        textSelectionTheme: const TextSelectionThemeData(
          selectionColor: Colors.transparent,
          selectionHandleColor: Colors.transparent,
        ),
      ),
      builder: (context, child) {
        return DefaultTextStyle.merge(
          style: const TextStyle(fontSize: 15, decoration: TextDecoration.none, decorationColor: Colors.transparent),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: MiApp(),
    ),
  ));
}

class MiApp extends StatefulWidget {
  const MiApp({super.key});

  @override
  _MiAppState createState() => _MiAppState();
}

class _MiAppState extends State<MiApp> {
  int _indice = 0;

  // Intercambié el orden para que la barra inferior muestre: Resumen, Registro, Listado
    final List<Widget> _pantallas = [
    ResumenScreen(),
    RegistroScreen(),
    HistorialScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      // Fondo azul marino global
      color: const Color(0xFF0A2340),
      child: Column(
        children: [
          Expanded(child: SafeArea(child: _pantallas[_indice])),
          // Barra inferior con gradiente
          Container(
            height: 60,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF06213A), Color(0xFF0B3B6B)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 4, offset: Offset(0, -1))],
            ),
            child: Row(
              children: [
                _buildTabButton(index: 0, label: 'Resumen', glyph: '📊'),
                _buildTabButton(index: 1, label: 'Registro', glyph: '➕'), // intercambio: Registro en el centro
                _buildTabButton(index: 2, label: 'Historial', glyph: '📋'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({required int index, required String label, required String glyph}) {
    final bool activo = _indice == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _indice = index),
        child: Container(
          // resalte sutil para la pestaña activa
          decoration: BoxDecoration(
            color: activo ? const Color(0x0FFFFFFF) : const Color(0x00000000),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(glyph, style: const TextStyle(fontSize: 20, color: Color(0xFFFFFFFF))),
              SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFFDDE8F5))),
            ],
          ),
        ),
      ),
    );
  }
}
