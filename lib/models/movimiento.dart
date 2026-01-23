class Movimiento {
  final String id;
  final String concepto;
  final double monto;
  final String tipo; // 'Ingreso' | 'Gasto'
  final String categoria;
  final DateTime fecha;

  Movimiento({
    required this.id,
    required this.concepto,
    required this.monto,
    required this.tipo,
    required this.categoria,
    required this.fecha,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'concepto': concepto,
        'monto': monto,
        'tipo': tipo,
        'categoria': categoria,
        'fecha': fecha.toIso8601String(),
      };

  factory Movimiento.fromJson(Map<String, dynamic> j) => Movimiento(
        id: j['id'] as String,
        concepto: j['concepto'] as String,
        monto: (j['monto'] as num).toDouble(),
        tipo: j['tipo'] as String,
        categoria: j['categoria'] as String,
        fecha: DateTime.parse(j['fecha'] as String),
      );
}
