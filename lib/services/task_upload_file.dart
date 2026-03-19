import 'dart:typed_data';

class TaskUploadFile {
  final String name;
  final Uint8List bytes;
  final int size;
  final String? mimeType;

  const TaskUploadFile({
    required this.name,
    required this.bytes,
    required this.size,
    required this.mimeType,
  });
}
