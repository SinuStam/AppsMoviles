import 'dart:async';
import 'package:flutter/widgets.dart';
import '../models/movimiento.dart';
import '../utils/movimientos_provider.dart';
import 'dart:math';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  _RegistroScreenState createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final TextEditingController _conceptoController = TextEditingController();
  final TextEditingController _montoController = TextEditingController();

  final FocusNode _conceptoFocus = FocusNode();
  final FocusNode _montoFocus = FocusNode();

  String _tipo = 'Ingreso';
  String _categoria = 'Otros';
  DateTime _fecha = DateTime.now();

  String _mensaje = '';
  Color _mensajeColor = const Color(0xFF2E7D32);
  Timer? _mensajeTimer;

  bool _categoriaExpanded = false;
  final List<String> _categorias = ['Comida', 'Transporte', 'Servicios', 'Otros'];

  // selector de fecha
  bool _showDayList = false;
  bool _showMonthList = false;
  bool _showYearList = false;

  final List<int> _days = List.generate(31, (i) => i + 1);
  final List<String> _months = const [
    'Enero','Febrero','Marzo','Abril','Mayo','Junio',
    'Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'
  ];
  final List<int> _years = [for (int y = 2026; y >= 1900; y--) y];

  @override
  void initState() {
    super.initState();
    _conceptoFocus.addListener(() {
      if (!_conceptoFocus.hasFocus) setState(() {});
    });
    _montoFocus.addListener(() {
      if (!_montoFocus.hasFocus) setState(() {});
    });
  }

  @override
  void dispose() {
    _conceptoController.dispose();
    _montoController.dispose();
    _conceptoFocus.dispose();
    _montoFocus.dispose();
    _mensajeTimer?.cancel();
    super.dispose();
  }

  void _mostrarMensaje(String texto, {bool exito = true}) {
    _mensajeTimer?.cancel();
    setState(() {
      _mensaje = texto;
      _mensajeColor = exito ? const Color(0xFF2E7D32) : const Color(0xFF7B0F0F);
    });
    _mensajeTimer = Timer(const Duration(seconds: 3), () {
      setState(() => _mensaje = '');
    });
  }

  void _onEnviar() {
    final provider = MovimientosProvider.of(context);
    final concepto = _conceptoController.text.trim();
    final montoText = _montoController.text.trim();
    if (concepto.isEmpty) {
      _mostrarMensaje('El concepto no puede estar vacío', exito: false);
      return;
    }
    if (montoText.isEmpty) {
      _mostrarMensaje('El monto no puede estar vacío', exito: false);
      return;
    }
    final monto = double.tryParse(montoText.replaceAll(',', '.'));
    if (monto == null || monto <= 0) {
      _mostrarMensaje('Ingrese un monto numérico mayor a 0', exito: false);
      return;
    }

    final id = '${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(9999)}';
    final movimiento = Movimiento(
      id: id,
      concepto: concepto,
      monto: monto,
      tipo: _tipo,
      categoria: _categoria,
      fecha: _fecha,
    );

    provider.addMovimiento(movimiento);

    _mostrarMensaje('Movimiento registrado', exito: true);
    setState(() {
      _conceptoController.clear();
      _montoController.clear();
      _tipo = 'Ingreso';
      _categoria = 'Otros';
      _fecha = DateTime.now();
      _showDayList = false;
      _showMonthList = false;
      _showYearList = false;
    });
    _conceptoFocus.unfocus();
    _montoFocus.unfocus();
  }

  Widget _label(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(texto, style: const TextStyle(fontSize: 13, color: Color(0xFFFFFFFF))),
    );
  }

  Widget _campoTexto({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hint,
    bool numeric = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      decoration: BoxDecoration(
        color: const Color(0xFF0F3558),
        border: Border.all(color: const Color(0xFF113252)),
        borderRadius: BorderRadius.circular(6),
      ),
      height: 44,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          EditableText(
            controller: controller,
            focusNode: focusNode,
            style: const TextStyle(fontSize: 16, color: Color(0xFFFFFFFF)),
            cursorColor: const Color(0xFFFFFFFF),
            backgroundCursorColor: const Color(0x00000000),
            keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
            maxLines: 1,
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, __) {
              final show = value.text.isEmpty && !focusNode.hasFocus;
              return IgnorePointer(
                ignoring: true,
                child: AnimatedOpacity(
                  opacity: show ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 180),
                  child: Text(hint, style: const TextStyle(fontSize: 16, color: Color(0xFFBFD6FF))),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _opcionTipo(String tipo) {
    final bool activo = _tipo == tipo;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tipo = tipo),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: activo ? const Color(0xFF113252) : const Color(0x00000000),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: activo ? const Color(0xFF81C784) : const Color(0x00000000)),
          ),
          child: Center(
            child: Text(tipo, style: const TextStyle(fontSize: 14, color: Color(0xFFDDE8F5))),
          ),
        ),
      ),
    );
  }

  Widget _dropdownCategoria() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F3558),
        border: Border.all(color: const Color(0xFF113252)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _categoriaExpanded = !_categoriaExpanded),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_categoria, style: const TextStyle(fontSize: 16, color: Color(0xFFFFFFFF))),
                  Text(_categoriaExpanded ? '▲' : '▼', style: const TextStyle(fontSize: 12, color: Color(0xFFBFD6FF))),
                ],
              ),
            ),
          ),
          if (_categoriaExpanded)
            Container(
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFF113252)))),
              child: Column(
                children: _categorias.map((c) {
                  return GestureDetector(
                    onTap: () => setState(() {
                      _categoria = c;
                      _categoriaExpanded = false;
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      child: Row(children: [Text(c, style: const TextStyle(fontSize: 15, color: Color(0xFFFFFFFF)))]),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  // Nuevo selector de fecha: muestra un recuadro blanco modal centrado con opciones
  Widget _fechaSelector() {
    String texto = '${_fecha.year.toString().padLeft(4, '0')}-${_fecha.month.toString().padLeft(2, '0')}-${_fecha.day.toString().padLeft(2, '0')}';

    Widget chip(String label, VoidCallback onTap, {bool active = false}) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF113252) : const Color(0x00000000),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFF113252)),
          ),
          child: Text(label, style: const TextStyle(color: Color(0xFFFFFFFF), decoration: TextDecoration.none)),
        ),
      );
    }

    Widget whiteBoxList({required Widget child}) {
      return Center(
        child: Container(
          width: 320,
          constraints: BoxConstraints(maxHeight: 480),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: child,
        ),
      );
    }

    // build list items (dark text)
    Widget dayList() {
      return whiteBoxList(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 6),
          itemCount: _days.length,
          itemExtent: 40,
          itemBuilder: (_, i) {
            final d = _days[i];
            return GestureDetector(
              onTap: () {
                setState(() {
                  _fecha = DateTime(_fecha.year, _fecha.month, d);
                  _showDayList = false;
                });
                // no mostrar banner al seleccionar fecha
              },
              child: Container(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14), child: Text(d.toString(), style: const TextStyle(color: Color(0xFF0A2340), fontSize: 15, decoration: TextDecoration.none))),
            );
          },
        ),
      );
    }

    Widget monthList() {
      return whiteBoxList(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 6),
          itemCount: _months.length,
          itemExtent: 40,
          itemBuilder: (_, i) {
            final m = _months[i];
            return GestureDetector(
              onTap: () {
                setState(() {
                  final newMonth = i + 1;
                  final day = _fecha.day;
                  final maxDay = DateTime(_fecha.year, newMonth + 1, 0).day;
                  final newDay = day <= maxDay ? day : maxDay;
                  _fecha = DateTime(_fecha.year, newMonth, newDay);
                  _showMonthList = false;
                });
                // no mostrar banner al seleccionar fecha
              },
              child: Container(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14), child: Text(m, style: const TextStyle(color: Color(0xFF0A2340), fontSize: 15, decoration: TextDecoration.none))),
            );
          },
        ),
      );
    }

    Widget yearList() {
      return whiteBoxList(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 6),
          itemCount: _years.length,
          itemExtent: 40,
          itemBuilder: (_, i) {
            final y = _years[i];
            return GestureDetector(
              onTap: () {
                setState(() {
                  final day = _fecha.day;
                  final month = _fecha.month;
                  final maxDay = DateTime(y, month + 1, 0).day;
                  final newDay = day <= maxDay ? day : maxDay;
                  _fecha = DateTime(y, month, newDay);
                  _showYearList = false;
                });
                // no mostrar banner al seleccionar fecha
              },
              child: Container(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14), child: Text(y.toString(), style: const TextStyle(color: Color(0xFF0A2340), fontSize: 15, decoration: TextDecoration.none))),
            );
          },
        ),
      );
    }

    // overlay layer: full-screen semi-transparent that closes when tapped outside
    Widget overlay(Widget inner) {
      return Positioned.fill(
        child: GestureDetector(
          onTap: () => setState(() { _showDayList = _showMonthList = _showYearList = false; }),
          child: Container(
            color: const Color(0x88000000),
            child: inner,
          ),
        ),
      );
    }

    // Return a Stack so the white recuadro aparece como modal superpuesto (no navega)
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(child: chip(_fecha.day.toString(), () => setState(() { _showDayList = !_showDayList; _showMonthList = false; _showYearList = false; }), active: _showDayList)),
              const SizedBox(width: 8),
              Expanded(child: chip(_months[_fecha.month - 1], () => setState(() { _showMonthList = !_showMonthList; _showDayList = false; _showYearList = false; }), active: _showMonthList)),
              const SizedBox(width: 8),
              Expanded(child: chip(_fecha.year.toString(), () => setState(() { _showYearList = !_showYearList; _showDayList = false; _showMonthList = false; }), active: _showYearList)),
            ]),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F3558),
                border: Border.all(color: const Color(0xFF113252)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(texto, style: const TextStyle(fontSize: 15, color: Color(0xFFFFFFFF))),
                const Text('Seleccionar', style: TextStyle(fontSize: 13, color: Color(0xFFBFD6FF))),
              ]),
            ),
          ],
        ),

        if (_showDayList) overlay(dayList()),
        if (_showMonthList) overlay(monthList()),
        if (_showYearList) overlay(yearList()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height - 100),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_mensaje.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: _mensajeColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _mensajeColor.withOpacity(0.25)),
                    ),
                    child: Text(_mensaje, style: TextStyle(color: _mensajeColor)),
                  ),
                // cabecera con gradiente
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFF113252), Color(0xFF164A6E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  child: const Text('Registro', style: TextStyle(fontSize: 20, color: Color(0xFFFFFFFF))),
                ),
                const SizedBox(height: 12),
                _label('Concepto'),
                _campoTexto(controller: _conceptoController, focusNode: _conceptoFocus, hint: 'Ej: Compra supermercado'),
                const SizedBox(height: 12),
                _label('Monto'),
                _campoTexto(controller: _montoController, focusNode: _montoFocus, hint: 'Ej: 125.50', numeric: true),
                const SizedBox(height: 12),
                _label('Tipo'),
                Row(children: [
                  _opcionTipo('Ingreso'),
                  const SizedBox(width: 8),
                  _opcionTipo('Gasto'),
                ]),
                const SizedBox(height: 12),
                _label('Categoría'),
                _dropdownCategoria(),
                const SizedBox(height: 12),
                _label('Fecha'),
                _fechaSelector(),
                const SizedBox(height: 18),
                GestureDetector(
                  onTap: _onEnviar,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(child: Text('Guardar movimiento', style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 16))),
                  ),
                ),
                // Empuja contenido hacia arriba si hay espacio extra
                Expanded(child: Container()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}