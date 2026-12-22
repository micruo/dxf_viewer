import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/services.dart';

import 'model/dxf_entity.dart';
import 'model/dxf_block.dart';
import 'model/dxf_insert.dart';
import 'sections/blocks.dart';
import 'sections/header.dart';
import 'sections/classes.dart';
import 'sections/tables.dart';
import 'sections/entities.dart';
import 'sections/objects.dart';

/// Drawing Exchange Format (DXF)
///
/// The DXF™ file format represents the contents of an AutoCAD® drawing file as a structured, tagged data format.
class DXF {
  /// DXF codes
  final _codes = <Code>[];

  late HeaderSection _headerSection;
  ClassesSection? _classesSection;
  late TablesSection _tablesSection;
  late BlocksSection _blocksSection;
  late EntitiesSection _entitiesSection;
  ObjectsSection? _objectsSection;

  /// Get all entities
  List<DxfEntity> get entities => _entitiesSection.entities;

  /// Get the BLOCKS section
  BlocksSection get blocks => _blocksSection;

  /// Get the dxf boundaries
  ///
  /// They are read from the header, or calculated from the entities if the header doesn't have them.
  Bounds get bounds => _headerSection.getBounds() ?? _calcBounds();
  String get newHandle => _headerSection.increase();

  /// Add an entity to the DXF object
  void addEntity(DxfEntity entity) {
    _entitiesSection.addEntity(entity);
    _recalcBoundaries();
  }

  Bounds _calcBounds() {
    Bounds bounds = Bounds();
    for (var element in _entitiesSection.entities) {
      element.calcBoundaries(_blocksSection, bounds, Vector());
    }
    return bounds;
  }

  void _recalcBoundaries() => _headerSection.setBounds(_calcBounds());

  /// Get entity by handle
  DxfEntity? getEntityByHandle(String handle) {
    return _entitiesSection.getEntityByHandle(handle);
  }

  /// Remove entity
  bool removeEntity(DxfEntity entity) {
    if (!_entitiesSection.removeEntity(entity)) return false;
    _recalcBoundaries();
    return true;
  }

  /// Create a new DXF object
  static Future<DXF> create() async {
    var dxf =
        DXF(await rootBundle.loadString('packages/dxf_viewer/assets/init.dxf'));
    return dxf;
  }

  /// Create a DXF object reading it from a String
  ///
  /// A [FormatException] is thrown if the content is not valid
  DXF(String dxfString) {
    try {
      _parse(dxfString);
    } on FormatException {
      rethrow;
    } catch (e) {
      // codes not in the expected order or with a value of the wrong type
      throw FormatException('Invalid DXF: $e');
    }
  }

  void _parse(String dxfString) {
    var lines = const LineSplitter().convert(dxfString);
    int? code;
    int lineNo = 0;
    try {
      for (var line in lines) {
        if (code != null) {
          dynamic value = line;
          if (code >= 10 && code < 60) {
            value = double.parse(line);
          } else if (code >= 60 && code < 80) {
            value = int.parse(line);
          }
          _codes.add(Code(code, value));
          code = null;
        } else {
          code = int.parse(line);
        }
        lineNo++;
      }
    } catch (e) {
      throw FormatException('Invalid group code at line $lineNo');
    }
    var codes = <Code>[];
    for (var el in _codes) {
      if (el.code == 0 && el.value == 'SECTION') {
        codes = [];
        codes.add(el);
      } else if (codes.isNotEmpty) {
        codes.add(el);
        if (el.code == 0 && el.value == 'ENDSEC') {
          var cg = codes[1];
          assert(cg.code == 2);
          switch (cg.value.toString()) {
            case 'BLOCKS':
              _blocksSection = BlocksSection.from(codes);
            case 'CLASSES':
              _classesSection = ClassesSection.from(codes);
            case 'HEADER':
              _headerSection = HeaderSection.from(codes);
            case 'ENTITIES':
              _entitiesSection = EntitiesSection.from(codes);
            case 'OBJECTS':
              _objectsSection = ObjectsSection.from(codes);
            case 'TABLES':
              _tablesSection = TablesSection.from(codes);
          }
        }
      }
    }
    try {
      _headerSection;
      _tablesSection;
      _blocksSection;
      _entitiesSection;
    } catch (e) {
      throw const FormatException('Some section missing in file');
    }
    _checkBlocks(entities, []);
  }

  /// Check that the blocks used by [entities] exist and don't contain themselves,
  /// so that an error is found when reading and not when drawing.
  /// [open] are the blocks that contain [entities]
  void _checkBlocks(List<DxfEntity> entities, List<Block> open) {
    for (var insert in entities.whereType<DxfInsert>()) {
      Block? block = _blocksSection.tryBlockByName(insert.blockName);
      if (block == null) {
        throw FormatException('Missing block ${insert.blockName}');
      }
      if (open.contains(block)) {
        throw FormatException('Block ${insert.blockName} contains itself');
      }
      _checkBlocks(block.entities, [...open, block]);
    }
  }

  /// Load an ASCII DXF file, encoded in UTF-8
  ///
  /// A [FormatException] is thrown if the content is not valid,
  /// a [FileSystemException] if the file can't be read
  factory DXF.fromFile(File f) {
    String content;
    try {
      content = utf8.decode(f.readAsBytesSync());
    } on FormatException {
      throw const FormatException('The file is not encoded in UTF-8');
    }
    return DXF(content);
  }

  void _write(StringSink out) {
    _headerSection.write(out);
    if (_classesSection != null) _classesSection!.write(out);
    _tablesSection.write(out);
    _blocksSection.write(out);
    _entitiesSection.write(out);
    if (_objectsSection != null) _objectsSection!.write(out);
    out.write('  0\r\nEOF\r\n');
  }

  /// Return a string representation of DXF
  String get string {
    StringBuffer sb = StringBuffer();
    _write(sb);
    return sb.toString();
  }

  /// Save DXF to a file
  Future<void> save(File f) async {
    var out = f.openWrite();
    _write(out);
    await out.flush();
    await out.close();
  }

  /// Return the Model_Space handle
  String get modelSpace => _blocksSection.getBlockByName("*Model_Space").handle;

  /// merge a second DXF into this, as a new BLOCK called [name], at [x],[y],[z] position
  void merge(DXF d, String name, {double x = 0, double y = 0, double z = 0}) {
    String h = newHandle;
    _tablesSection.insertBlock(name, h);
    List<DxfEntity> newEnt = List.from(d.entities.map((e) {
      e.setCode(5, newHandle);
      e.setCode(330, h);
      return e;
    }));
    DxfEntity endBlk =
        DxfEntity(this, 'ENDBLK', '0', [Code(100, 'AcDbBlockEnd')], h);
    newEnt.add(endBlk);
    Block b = Block(this, name: name, entities: newEnt);
    _blocksSection.addBlock(b);
    addEntity(DxfInsert(this, blockName: name, x: x, y: y, z: z));
  }
}

/// the class to store the codes from a Dxf
class Code {
  final int code;
  dynamic value;
  Code(this.code, this.value);

  /// return the first Code with code = 'code'
  static Code search(List<Code> group, int code) {
    try {
      return group.firstWhere((element) => element.code == code);
    } catch (e) {
      throw FormatException('Missing code $code');
    }
  }

  /// return the first Code with code = 'code' or null
  static Code? trySearch(List<Code> group, int code) =>
      group.where((element) => element.code == code).firstOrNull;

  /// write code
  void write(StringSink s) =>
      s.write('${code.toString().padLeft(3, ' ')}\r\n$value\r\n');
}

/// class to store a x,y,z triple
class Vector {
  double x = 0;
  double y = 0;
  double z = 0;
  Vector();
  Vector.from(this.x, this.y, this.z);
}

/// class to store the dxf boundaries
class Bounds {
  Bounds();
  Bounds.from(double minX, double minY, double minZ, double maxX, double maxY,
      double maxZ)
      : min = Vector.from(minX, minY, minZ),
        max = Vector.from(maxX, maxY, maxZ);
  Vector min = Vector.from(1e30, 1e30, 1e30);
  Vector max = Vector.from(-1e30, -1e30, -1e30);

  /// extend the boundaries to include a point
  void include(double x, double y, double z) {
    min =
        Vector.from(math.min(min.x, x), math.min(min.y, y), math.min(min.z, z));
    max =
        Vector.from(math.max(max.x, x), math.max(max.y, y), math.max(max.z, z));
  }

  /// convert to json
  Map<String, double> toJson() => {
        'minX': min.x,
        'minY': min.y,
        'maxX': max.x,
        'maxY': max.y,
        'minZ': min.z,
        'maxZ': max.z
      };
}
