## 0.0.1

* Implements a library to create, read, write, modify and display an AutoCAD DXF (Drawing Interchange Format, or Drawing Exchange Format) by AutoDesk

## 0.0.2

* Improved documentation

## 0.0.3

* Corrected some bugs

## 1.0.0

* The package no longer depends on Material: only `flutter/widgets.dart` is used
* **Breaking**: `DXF(String)` and `DXF.fromFile` throw a `FormatException` for every content that is not valid (missing sections, wrong codes, file not encoded in UTF-8, missing or recursive blocks) and a `FileSystemException` if the file can't be read. The errors are found when reading, no longer when drawing
* **Breaking**: `HeaderSection.getBounds` returns null if the limits are missing or not set; `DXF.bounds` then calculates them from the entities
* The z coordinates are optional: 0 if missing
* The limits of circles and arcs include the radius, the ones of nested blocks all the offsets
