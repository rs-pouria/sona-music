import 'package:material_ui/material_ui.dart';
import 'file_image_stub.dart' if (dart.library.io) 'file_image_io.dart' as impl;

Widget buildLocalCoverImage(String path, BoxFit fit) {
  return impl.buildLocalFileImageImpl(path, fit);
}
