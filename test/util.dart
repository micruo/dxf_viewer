import 'package:dxf_viewer/dxf_viewer.dart';

/// a minimal DXF, with a drawing in ENTITIES and in BLOCKS; every item is a code or a value
String dxfText(
    {List<Object> header = const [],
    List<Object> blocks = const [],
    List<Object> entities = const []}) {
  List<Object> section(String name, List<Object> content) =>
      [0, 'SECTION', 2, name, ...content, 0, 'ENDSEC'];
  return [
    ...section('HEADER', header),
    ...section('TABLES', []),
    ...section('BLOCKS', blocks),
    ...section('ENTITIES', entities),
    0,
    'EOF',
  ].join('\r\n');
}

/// the codes of a block called [name]
List<Object> block(String name, [List<Object> entities = const []]) => [
      ...[0, 'BLOCK', 5, '1', 330, '0', 100, 'AcDbEntity', 8, '0'],
      ...[100, 'AcDbBlockBegin', 2, name, 70, 0, 10, 0.0, 20, 0.0],
      ...entities,
      ...[0, 'ENDBLK', 5, '2', 8, '0'],
    ];

List<Object> insert(String name, double x, double y) =>
    [0, 'INSERT', 5, '3', 8, '0', 2, name, 10, x, 20, y];

/// a line without the z coordinates
List<Object> line(double x, double y, double x1, double y1) =>
    [0, 'LINE', 5, '4', 8, '0', 10, x, 20, y, 11, x1, 21, y1];

/// minX, minY, maxX, maxY
List<double> limits(DXF dxf) {
  Bounds b = dxf.bounds;
  return [b.min.x, b.min.y, b.max.x, b.max.y];
}
