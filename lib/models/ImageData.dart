// ImageData class untuk cross-platform
import 'dart:io';
import 'dart:typed_data';

class ImageData {
  final File? file;
  final Uint8List? bytes;
  final String? name;

  ImageData({this.file, this.bytes, this.name});

  bool get hasImage => (file != null || bytes != null);
}
