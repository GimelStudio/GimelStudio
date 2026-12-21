// Keep the web build independent of dart:io.
export 'image_generator_stub.dart'
    if (dart.library.io) 'image_generator_io.dart';
