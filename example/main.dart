import 'dart:io';

import 'package:dxf_viewer/dxf_viewer.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  DxfViewer? dxf;
  @override
  void initState() {
    dxf = DxfViewer.fromFile(File('test1.dxf'));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: const TextStyle(color: Color(0xFF000000)),
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Center(
          child: dxf ?? const Text('Wait...'),
        ),
      ),
    );
  }
}
