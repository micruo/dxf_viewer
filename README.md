
Implements a library to create, read, write, modify and display an AutoCAD DXF (Drawing Interchange Format, or Drawing Exchange Format) by AutoDesk

## Features

The library can create, read, write, modify and display an AutoCAD DXF

## Installing

In order to use this dxf_viewer library, follow the steps below:
<ol>
  <li>Add this package to your package's pubspec.yaml file as described on the installation tab</li>
  <li>Import the library</li>
</ol>

```dart

  import 'package:dxf_viewer/dxf_viewer.dart';

```

## Usage

Define a Stateful Widget that loads and then shows a DXF

```dart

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
  late Widget drawing;

  @override
  void initState() {
    super.initState();
    try {
      drawing = DxfViewer.fromFile(File('test1.dxf'), width: 200, height: 200);
    } on FormatException catch (e) {
      drawing = Text('Not a valid DXF: ${e.message}');
    } on FileSystemException catch (e) {
      drawing = Text('File not readable: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: const TextStyle(color: Color(0xFF000000)),
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Center(child: drawing),
      ),
    );
  }
}

```

The files must be encoded in UTF-8, as AutoCAD does since the 2007 format.

See also <a href="https://github.com/micruo/dxf_viewer/tree/main/example">directory</a> for further examples.
 
## Features and bugs 

Note that not all the DXF entities' drawing are implemented yet.

Please file feature requests and bugs at the <a href="https://github.com/micruo/dxf_viewer/issues">issue tracker</a>.
