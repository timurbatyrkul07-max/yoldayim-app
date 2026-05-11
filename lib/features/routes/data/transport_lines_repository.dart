import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../../../shared/models/transport_line.dart';

/// Репозиторий всех транспортных линий İstanbul.
/// Грузит: İETT автобусы (~801) + Metro/Tram/Marmaray/Füniküler/Vapur (~25).
class TransportLinesRepository {
  List<TransportLine>? _cached;

  Future<List<TransportLine>> getAllLines() async {
    if (_cached != null) return _cached!;

    // Загружаем оба файла параллельно через Future.wait
    final results = await Future.wait([
      rootBundle.loadString('assets/data/iett_routes.json'),
      rootBundle.loadString('assets/data/other_transport.json'),
    ]);

    final iettRaw = results[0];
    final otherRaw = results[1];

    // Парсим İETT (массив объектов)
    final iettList = (jsonDecode(iettRaw) as List<dynamic>)
        .map((j) => TransportLine.fromIettJson(j as Map<String, dynamic>))
        .toList();

    // Парсим Metro/Tram/... (массив объектов)
    final otherList = (jsonDecode(otherRaw) as List<dynamic>)
        .map((j) => TransportLine.fromOtherJson(j as Map<String, dynamic>))
        .toList();

    // Объединяем — сначала "rail" транспорт, потом автобусы
    final all = [...otherList, ...iettList];

    _cached = all;
    return all;
  }
}
