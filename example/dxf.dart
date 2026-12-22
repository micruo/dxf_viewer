import 'package:dxf_viewer/dxf_viewer.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Future<Widget> initDxf() async {
    DXF d = await DXF.create();
    DxfText text = DxfText(d, x: 50, y: 10, z: 0, textString: 'Text to set');
    d.addEntity(text);
    DxfLine line = DxfLine(d, x: 50, y: 10, x1: 100, y1: 10);
    d.addEntity(line);
    return DxfViewer(d, scale: const Size(2, 2));
  }

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: const TextStyle(color: Color(0xFF000000)),
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Center(
          child: FutureBuilder<Widget>(
              future: initDxf(),
              builder: (context, snapshot) =>
                  snapshot.data ?? const Text('Wait...')),
        ),
      ),
    );
  }
}
