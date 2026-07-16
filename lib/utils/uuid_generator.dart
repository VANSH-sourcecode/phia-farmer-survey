import 'package:uuid/uuid.dart';

/// Generates unique identifiers using UUID v4.
class UuidGenerator {
  static const _uuid = Uuid();

  /// Returns a new UUID v4 string.
  static String generate() => _uuid.v4();
}
