import 'dart:io';
import 'package:material_ui/material_ui.dart';

Widget buildLocalFileImageImpl(String path, BoxFit fit) {
  final file = File(path);
  if (!file.existsSync()) return const SizedBox.shrink();
  return Image.file(
    file,
    fit: fit,
    errorBuilder: (_, _, _) => const SizedBox.shrink(),
  );
}
