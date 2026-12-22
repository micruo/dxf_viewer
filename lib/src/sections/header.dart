import 'set.dart';
import '../dxf.dart';

/// HEADER Section
///
/// The HEADER section in a DXF file records the drawing's variable settings.
/// Each variable is represented by a 9 group code specifying its name,
/// followed by additional groups that define its value.
/// Only variables saved within the drawing file are included in this section.
class HeaderSection extends Section {
  HeaderSection();

  int _nextHandle = 400;

  /// Return a new unique identifier
  String increase() {
    String curr = _nextHandle.toRadixString(16);
    _nextHandle++;
    Code.search(codes, 5).value = _nextHandle.toRadixString(16);
    return curr;
  }

  /// get the drawing boundaries, null if they are missing or not set
  /// (AutoCAD writes a minimum greater than the maximum in an empty drawing)
  Bounds? getBounds() {
    Vector? min = _getPoint('\$EXTMIN');
    Vector? max = _getPoint('\$EXTMAX');
    if (min == null || max == null || min.x > max.x || min.y > max.y) {
      return null;
    }
    return Bounds.from(min.x, min.y, min.z, max.x, max.y, max.z);
  }

  /// set the new drawing boundaries
  void setBounds(Bounds bounds) {
    _setPoint('\$EXTMAX', bounds.max);
    _setPoint('\$EXTMIN', bounds.min);
  }

  int _indexOf(String variable) =>
      codes.indexWhere((e) => e.code == 9 && e.value == variable);

  /// the codes of the point which follow the variable name at [idx]: x, y and possibly z
  List<Code> _pointCodes(int idx) => codes
      .skip(idx + 1)
      .takeWhile((e) => e.code == 10 || e.code == 20 || e.code == 30)
      .toList();

  Vector? _getPoint(String variable) {
    int idx = _indexOf(variable);
    if (idx < 0) return null;
    List<Code> point = _pointCodes(idx);
    Code? x = Code.trySearch(point, 10);
    Code? y = Code.trySearch(point, 20);
    if (x == null || y == null) return null;
    return Vector.from(
        x.value, y.value, Code.trySearch(point, 30)?.value ?? 0.0);
  }

  void _setPoint(String variable, Vector v) {
    int idx = _indexOf(variable);
    if (idx < 0) {
      // after SECTION and HEADER
      idx = 2;
      codes.insert(idx, Code(9, variable));
    }
    codes.replaceRange(idx + 1, idx + 1 + _pointCodes(idx).length,
        [Code(10, v.x), Code(20, v.y), Code(30, v.z)]);
  }

  /// create an HeaderSection from DXF codes
  factory HeaderSection.from(List<Code> codes) {
    var section = HeaderSection();
    section.from(codes);
    section._parse();
    return section;
  }

  void _parse() {
    try {
      final result = Code.search(codes, 5);
      _nextHandle = int.parse(result.value, radix: 16);
    } catch (e) {
      _nextHandle = 400;
    }
  }
}
