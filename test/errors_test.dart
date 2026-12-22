import 'dart:convert';
import 'dart:io';

import 'package:dxf_viewer/dxf_viewer.dart';
import 'package:flutter_test/flutter_test.dart';

import 'util.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('dxf_viewer'));
  tearDown(() => dir.deleteSync(recursive: true));

  Matcher formatError(String text) => throwsA(isA<FormatException>()
      .having((e) => e.message, 'message', contains(text)));

  File file(List<int> bytes) =>
      File('${dir.path}/a.dxf')..writeAsBytesSync(bytes);
  String text(String s) =>
      dxfText(entities: [0, 'TEXT', 8, '0', 10, 0.0, 20, 0.0, 40, 3.0, 1, s]);

  test('UTF-8 file', () {
    DXF dxf = DXF.fromFile(file(utf8.encode(text('Qualità'))));
    expect((dxf.entities.single as DxfText).textString, 'Qualità');
  });

  test('file not in UTF-8', () {
    File f = file(latin1.encode(text('Qualità')));
    expect(() => DXF.fromFile(f), formatError('UTF-8'));
    expect(() => DxfViewer.fromFile(f), formatError('UTF-8'));
  });

  test('missing file', () {
    expect(() => DXF.fromFile(File('${dir.path}/none.dxf')),
        throwsA(isA<FileSystemException>()));
  });

  test('content not valid', () {
    expect(() => DXF('hello'), throwsFormatException);
    expect(() => DXF(''), formatError('section missing'));
    expect(() => DXF.fromFile(file([])), formatError('section missing'));
    // a vertex without its polyline
    expect(
        () => DXF(dxfText(
            entities: [0, 'VERTEX', 8, '0', 10, 0.0, 20, 0.0, 30, 0.0])),
        throwsFormatException);
    // a y without its x
    expect(
        () => DXF(dxfText(
            entities: [0, 'LWPOLYLINE', 8, '0', 90, 1, 70, 0, 20, 0.0])),
        throwsFormatException);
  });

  test('missing block', () {
    expect(() => DXF(dxfText(entities: insert('B', 0, 0))),
        formatError('Missing block B'));
    // inside a block which is used
    expect(
        () => DXF(dxfText(
            blocks: block('OUT', insert('B', 0, 0)),
            entities: insert('OUT', 0, 0))),
        formatError('Missing block B'));
    // inside a block which is not used: it doesn't matter to the drawing
    expect(DXF(dxfText(blocks: block('OUT', insert('B', 0, 0)))).entities,
        isEmpty);
  });

  test('block which contains itself', () {
    expect(
        () => DXF(dxfText(blocks: [
              ...block('A', insert('B', 0, 0)),
              ...block('B', insert('A', 0, 0)),
            ], entities: insert('A', 0, 0))),
        formatError('contains itself'));
  });

  test('the same block used more than once', () {
    DXF dxf = DXF(dxfText(
        blocks: block('A', line(0, 0, 1, 1)),
        entities: [...insert('A', 0, 0), ...insert('A', 5, 5)]));
    expect(limits(dxf), [0, 0, 6, 6]);
  });
}
