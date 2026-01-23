import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import '../models/movimiento.dart';

class MovimientosProvider extends StatefulWidget {
  final Widget child;
  const MovimientosProvider({super.key, required this.child});

  @override
  _MovimientosProviderState createState() => _MovimientosProviderState();

  static _MovimientosProviderState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MovimientosScope>();
    if (scope == null) {
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary('MovimientosProvider not found in context'),
        ErrorDescription(
            'Envuelve la app con MovimientosProvider. Ejemplo:\nrunApp(Directionality(textDirection: TextDirection.ltr, child: MovimientosProvider(child: MiApp())));'),
      ]);
    }
    return scope.state;
  }
}

class _MovimientosProviderState extends State<MovimientosProvider> {
  final List<Movimiento> _movimientos = [];

  List<Movimiento> get movimientos => List.unmodifiable(_movimientos);

  @override
  void initState() {
    super.initState();
    _loadFromFile();
  }

  Future<File> get _localFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/movimientos.json');
  }

  Future<void> _saveToFile() async {
    try {
      final file = await _localFile;
      final jsonList = _movimientos.map((m) => m.toJson()).toList();
      await file.writeAsString(jsonEncode(jsonList));
    } catch (_) {
      // ignore write errors for now
    }
  }

  Future<void> _loadFromFile() async {
    try {
      final file = await _localFile;
      if (await file.exists()) {
        final content = await file.readAsString();
        final List<dynamic> data = jsonDecode(content);
        setState(() {
          _movimientos
            ..clear()
            ..addAll(data.map((j) => Movimiento.fromJson(j as Map<String, dynamic>)));
        });
      }
    } catch (_) {
      // ignore read/parse errors for now
    }
  }

  void addMovimiento(Movimiento m) {
    setState(() {
      _movimientos.insert(0, m);
    });
    _saveToFile();
  }

  void removeMovimiento(String id) {
    setState(() {
      _movimientos.removeWhere((m) => m.id == id);
    });
    _saveToFile();
  }

  double totalIngresos() {
    return _movimientos.where((m) => m.tipo == 'Ingreso').fold(0.0, (s, m) => s + m.monto);
  }

  double totalGastos() {
    return _movimientos.where((m) => m.tipo == 'Gasto').fold(0.0, (s, m) => s + m.monto);
  }

  @override
  Widget build(BuildContext context) {
    return MovimientosScope(state: this, child: widget.child);
  }
}

class MovimientosScope extends InheritedWidget {
  final _MovimientosProviderState state;
  const MovimientosScope({super.key, required this.state, required super.child});

  @override
  bool updateShouldNotify(covariant MovimientosScope oldWidget) => true;
}