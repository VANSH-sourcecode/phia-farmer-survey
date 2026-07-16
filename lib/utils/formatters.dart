import 'package:intl/intl.dart';

/// Utility class for common formatting operations.
class AppFormatters {
  AppFormatters._();

  /// Formats a DateTime as 'dd MMM yyyy, hh:mm a' (e.g., '15 Jul 2026, 01:30 PM').
  static String formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '—';
    return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
  }

  /// Formats a DateTime as 'dd MMM yyyy' (e.g., '15 Jul 2026').
  static String formatDate(DateTime? dateTime) {
    if (dateTime == null) return '—';
    return DateFormat('dd MMM yyyy').format(dateTime);
  }

  /// Formats a DateTime as 'hh:mm a' (e.g., '01:30 PM').
  static String formatTime(DateTime? dateTime) {
    if (dateTime == null) return '—';
    return DateFormat('hh:mm a').format(dateTime);
  }

  /// Masks an Aadhaar number: 'XXXX XXXX 1234'.
  /// Returns '—' if the input is null or empty.
  static String maskAadhaar(String? aadhaar) {
    if (aadhaar == null || aadhaar.isEmpty) return '—';
    final digits = aadhaar.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return '—';
    final last4 = digits.substring(digits.length - 4);
    return 'XXXX XXXX $last4';
  }

  /// Formats latitude and longitude as a human-readable string.
  static String formatCoordinates(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return 'Location not captured';
    return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
  }

  /// Returns a human-friendly relative time string (e.g., '5 min ago').
  static String timeAgo(DateTime? dateTime) {
    if (dateTime == null) return '—';

    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.isNegative) {
      return 'just now';
    }

    if (difference.inSeconds < 60) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes min${minutes == 1 ? '' : 's'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours hour${hours == 1 ? '' : 's'} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days day${days == 1 ? '' : 's'} ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks == 1 ? '' : 's'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months == 1 ? '' : 's'} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years year${years == 1 ? '' : 's'} ago';
    }
  }

  /// Formats a file size in bytes to a human-readable string.
  static String formatFileSize(int bytes) {
    if (bytes < 0) return '0 B';

    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int unitIndex = 0;
    double size = bytes.toDouble();

    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }

    if (unitIndex == 0) {
      return '${size.toInt()} ${units[unitIndex]}';
    }
    return '${size.toStringAsFixed(1)} ${units[unitIndex]}';
  }
}
