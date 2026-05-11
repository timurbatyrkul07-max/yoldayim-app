import 'package:flutter/material.dart';

/// Типы транспорта в İstanbul.
/// enum — это типобезопасный набор констант. Лучше чем строки.
enum TransportType {
  bus('Otobüs', Icons.directions_bus, Color(0xFF0A4D8C)),
  metro('Metro', Icons.subway, Color(0xFF00A859)),
  tram('Tramvay', Icons.tram, Color(0xFF005DAA)),
  marmaray('Marmaray', Icons.train, Color(0xFF00853F)),
  funicular('Füniküler', Icons.airline_seat_recline_normal, Color(0xFFF47B20)),
  ferry('Vapur', Icons.directions_boat, Color(0xFF00B4D8));

  final String label;
  final IconData icon;
  final Color color;

  const TransportType(this.label, this.icon, this.color);
}

/// Универсальная модель для любого транспорта İstanbul.
class TransportLine {
  final String code; // "15F", "M2", "T1", "B1", "F1"
  final String name; // полное название
  final TransportType type;
  final Color color;
  // Опциональные поля (могут отсутствовать для metro)
  final String? startStop;
  final String? endStop;
  final double? lengthKm;
  final int? durationMin;

  const TransportLine({
    required this.code,
    required this.name,
    required this.type,
    required this.color,
    this.startStop,
    this.endStop,
    this.lengthKm,
    this.durationMin,
  });

  /// Из İETT bus JSON.
  factory TransportLine.fromIettJson(Map<String, dynamic> j) {
    return TransportLine(
      code: j['code'] as String,
      name: j['name'] as String? ?? '',
      type: TransportType.bus,
      color: TransportType.bus.color,
      startStop: j['start'] as String?,
      endStop: j['end'] as String?,
      lengthKm: j['length_m'] != null ? (j['length_m'] as num) / 1000 : null,
      durationMin: j['duration_s'] != null
          ? ((j['duration_s'] as num) / 60).round()
          : null,
    );
  }

  /// Из other_transport.json (metro/tram/...).
  factory TransportLine.fromOtherJson(Map<String, dynamic> j) {
    final typeStr = (j['type'] as String).toUpperCase();
    final type = TransportType.values.firstWhere(
      (t) => t.name.toUpperCase() == typeStr,
      orElse: () => TransportType.bus,
    );
    final hex = (j['color'] as String).replaceAll('#', '');
    final color = Color(int.parse('FF$hex', radix: 16));

    return TransportLine(
      code: j['code'] as String,
      name: j['name'] as String,
      type: type,
      color: color,
    );
  }
}
