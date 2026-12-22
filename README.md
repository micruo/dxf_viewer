
Implements a library to create, read, write, modify and  an AutoCAD DXF (Drawing Interchange Format, or Drawing Exchange Format) by AutoDesk

## Features

The library can create, read, write, modify and display an AutoCAD DXF

## Installing

In order to use this dxf_viewer library, follow the steps above:
<ol>
  <li>Add this package to your package's pubspec.yaml file as described on the installation tab</li>
  <li>Import the library</li>
</ol>

```dart

  import 'package:dxf_viewer/dxf_viewer.dart';

```

## Usage

`DxfViewer` is a Widget that shows a DXF, loaded from a file or created with `DXF`

```dart

  Widget drawing(File file) {
    try {
      return DxfViewer.fromFile(file, width: 200, height: 200);
    } on FormatException catch (e) {
      return Text('Not a valid DXF: ${e.message}');
    } on FileSystemException catch (e) {
      return Text('File not readable: ${e.message}');
    }
  }

```

The files must be encoded in UTF-8, as AutoCAD does since the 2007 format.

See also <a href="https://github.com/micruo/dxf_viewer/tree/main/example">directory</a> for further examples.
 
## Features and bugs 

Note that not all the DXF entities' drawing are implemented yet.

Please file feature requests and bugs at the <a href="https://github.com/micruo/dxf_viewer/issues">issue tracker</a>.
