import 'package:dxf_viewer/dxf_viewer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'util.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Matcher near(List<double> l) => pairwiseCompare<double, double>(
      l, (a, b) => (a - b).abs() < 1e-9, 'close to');

  test('circle', () async {
    DXF dxf = await DXF.create();
    dxf.addEntity(DxfCircle(dxf, x: 50, y: 40, radius: 20));
    expect(limits(dxf), [30, 20, 70, 60]);
  });

  test('arc: only the part which is drawn', () async {
    Future<List<double>> arc(double start, double end) async {
      DXF dxf = await DXF.create();
      dxf.addEntity(DxfArc(dxf, radius: 10, startAngle: start, endAngle: end));
      return limits(dxf);
    }

    expect(await arc(0, 90), near([0, 0, 10, 10]));
    expect(await arc(0, 180), near([-10, 0, 10, 10]));
    // through 0 degrees
    expect(await arc(270, 90), near([0, -10, 10, 10]));
    expect(await arc(0, 360), near([-10, -10, 10, 10]));
    // no axis crossed
    expect(
        await arc(30, 60), near([5, 5, 8.660254037844387, 8.660254037844387]));
  });

  group('header', () {
    final entities = [...line(1, 2, 30, 4), ...line(5, 6, 7, 80)];

    test('the limits in the header are used', () {
      final header = <Object>[
        ...[9, '\$EXTMIN', 10, 0.0, 20, -1.0],
        ...[9, '\$EXTMAX', 10, 100.0, 20, 200.0],
        ...[9, '\$LTSCALE', 40, 1.0]
      ];
      DXF dxf = DXF(dxfText(header: header, entities: entities));
      expect(limits(dxf), [0, -1, 100, 200]);
    });

    test('calculated if missing or not set', () {
      expect(limits(DXF(dxfText(entities: entities))), [1, 2, 30, 80]);
      expect(
          limits(DXF(dxfText(
              header: [9, '\$EXTMIN', 10, 0.0, 20, 0.0], entities: entities))),
          [1, 2, 30, 80]);
      final empty = <Object>[
        ...[9, '\$EXTMIN', 10, 1e20, 20, 1e20, 30, 1e20],
        ...[9, '\$EXTMAX', 10, -1e20, 20, -1e20, 30, -1e20]
      ];
      expect(limits(DXF(dxfText(header: empty, entities: entities))),
          [1, 2, 30, 80]);
    });

    test('written if missing, without touching the other variables', () {
      DXF dxf = DXF(dxfText(
          header: [9, '\$LTSCALE', 40, 1.0, 9, '\$EXTMIN', 10, 0.0, 20, 0.0],
          entities: entities));
      dxf.removeEntity(dxf.entities.last);
      dxf = DXF(dxf.string);
      expect(limits(dxf), [1, 2, 30, 4]);
      expect(dxf.string, contains('\$LTSCALE\r\n 40\r\n1.0'));
    });
  });

  test('nested blocks: the offsets are added', () {
    DXF dxf = DXF(dxfText(blocks: [
      ...block('IN', line(0, 0, 1, 1)),
      ...block('OUT', insert('IN', 10, 20)),
    ], entities: insert('OUT', 100, 200)));
    expect(limits(dxf), [110, 220, 111, 221]);
  });

  test('a drawing without entities can be painted', () async {
    DXF dxf = DXF(dxfText());
    expect(await DxfViewer(dxf).imageData(), isNotNull);
  });
}
