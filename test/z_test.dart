import 'package:dxf_viewer/dxf_viewer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'util.dart';

void main() {
  test('a missing z is 0', () {
    DxfLine l =
        DXF(dxfText(entities: line(1, 2, 3, 4))).entities.single as DxfLine;
    expect([l.coord.x, l.coord.y, l.coord.z], [1, 2, 0]);
    expect([l.coord1.x, l.coord1.y, l.coord1.z], [3, 4, 0]);
  });

  test('a missing z can be set, and is saved after its y', () {
    DXF dxf = DXF(dxfText(entities: line(1, 2, 3, 4)));
    DxfLine l = dxf.entities.single as DxfLine;
    l.z = 5;
    l.z1 = 6;
    expect([for (Code c in l.codes.skip(3)) c.code], [10, 20, 30, 11, 21, 31]);
    l = DXF(dxf.string).entities.single as DxfLine;
    expect([l.coord.z, l.coord1.z], [5, 6]);
  });

  test('an existing z is read and changed in place', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    DXF dxf = await DXF.create();
    DxfLine l = DxfLine(dxf, z: 7, z1: 8);
    dxf.addEntity(l);
    int length = l.codes.length;
    l = DXF(dxf.string).entities.single as DxfLine;
    expect([l.coord.z, l.coord1.z], [7, 8]);
    l.z = 9;
    expect(l.codes.length, length);
    expect(l.getCode(30), 9);
  });

  test('the z of a block is not the one of its entities', () {
    DXF dxf = DXF(dxfText(
        blocks: block('B', [
      ...[0, 'POINT', 5, '5', 8, '0', 10, 1.0, 20, 2.0, 30, 3.0]
    ])));
    final b = dxf.blocks.getBlockByName('B');
    expect(b.coord.z, 0);
    b.z = 4;
    expect((b.entities.single as DxfPoint).getCode(30), 3);
  });

  test('the other codes are still required', () {
    expect(() => DXF(dxfText(entities: [0, 'LINE', 8, '0', 10, 1.0])),
        throwsFormatException);
  });
}
