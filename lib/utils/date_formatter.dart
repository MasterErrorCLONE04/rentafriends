import 'package:intl/intl.dart';

class DateFormatter {
  // Formato: 22 Dic 2025
  static String formatShort(DateTime date) {
    return DateFormat('d MMM y', 'es').format(date);
  }

  // Formato: 22 de diciembre de 2025
  static String formatLong(DateTime date) {
    return DateFormat('d \'de\' MMMM \'de\' y', 'es').format(date);
  }

  // Formato: Lun 22 Dic
  static String formatWithDay(DateTime date) {
    return DateFormat('EEE d MMM', 'es').format(date);
  }

  // Formato: 14:30
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  // Formato: 22 Dic 2025, 14:30
  static String formatDateTime(DateTime date) {
    return '${formatShort(date)}, ${formatTime(date)}';
  }

  // Formato relativo: "Hace 5 minutos", "Ayer", etc.
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Hace un momento';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours} h';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} días';
    } else {
      return formatShort(date);
    }
  }

  // Obtener día de la semana
  static String getDayName(DateTime date) {
    return DateFormat('EEEE', 'es').format(date);
  }

  // Obtener mes
  static String getMonthName(DateTime date) {
    return DateFormat('MMMM', 'es').format(date);
  }

  // Verificar si es hoy
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // Verificar si es mañana
  static bool isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day;
  }

  // Formato para chat: "Hoy", "Ayer" o fecha
  static String formatChatDate(DateTime date) {
    if (isToday(date)) {
      return 'Hoy';
    } else if (isTomorrow(date)) {
      return 'Ayer';
    } else {
      return formatShort(date);
    }
  }
}

