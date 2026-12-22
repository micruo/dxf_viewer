import 'dart:io';

import 'package:dxf_viewer/dxf_viewer.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a new DXF is saved and read again', () async {
    Directory dir = Directory.systemTemp.createTempSync('dxf_viewer');
    addTearDown(() => dir.deleteSync(recursive: true));
    File file = File('${dir.path}/a.dxf');
    DXF dxf = await DXF.create();
    dxf.addEntity(DxfLine(dxf, x1: 100, y1: 50));
    await dxf.save(file);
    expect(DXF.fromFile(file).string, dxf.string);
  });

  testWidgets('the viewer has the requested size', (tester) async {
    DXF dxf = (await tester.runAsync(DXF.create))!;
    dxf.addEntity(DxfLine(dxf, x1: 100, y1: 50));
    dxf.addEntity(DxfText(dxf, textString: 'text'));
    await tester.pumpWidget(Center(
        child:
            DxfViewer(dxf, width: 50, height: 60, scale: const Size(-2, 1))));
    expect(tester.getSize(find.byType(DxfViewer)), const Size(100, 60));
  });
}
