/// Стили карты — выбор юзера какие тайлы (фоновые картинки) использовать.
/// Все CartoDB бесплатные, не требуют API key.
enum MapStyle {
  voyager(
    'Renkli',
    'Цветной как Google Maps',
    'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
    ['a', 'b', 'c', 'd'],
  ),
  positron(
    'Sade',
    'Минимальный белый',
    'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
    ['a', 'b', 'c', 'd'],
  ),
  darkMatter(
    'Karanlık',
    'Тёмная карта',
    'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
    ['a', 'b', 'c', 'd'],
  ),
  osm(
    'Standart',
    'OpenStreetMap дефолт',
    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    [],
  );

  final String label;
  final String description;
  final String urlTemplate;
  final List<String> subdomains;

  const MapStyle(this.label, this.description, this.urlTemplate, this.subdomains);
}
