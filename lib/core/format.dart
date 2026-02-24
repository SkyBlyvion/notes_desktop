import 'package:intl/intl.dart';

String formatDateTimeMs(int ms) {
  final dt = DateTime.fromMillisecondsSinceEpoch(ms);
  final now = DateTime.now();

  final sameDay = dt.year == now.year && dt.month == now.month && dt.day == now.day;
  final yesterday = dt.year == now.year &&
      dt.month == now.month &&
      dt.day == now.day - 1;

  if (sameDay) return DateFormat('HH:mm').format(dt);
  if (yesterday) return 'Hier';
  return DateFormat('dd/MM/yyyy').format(dt);
}

String deriveTitle(String content) {
  final lines = content
      .split('\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();
  if (lines.isEmpty) return 'Nouvelle note';
  final first = lines.first;
  return first.length > 60 ? '${first.substring(0, 60)}…' : first;
}

String deriveExcerpt(String content) {
  final normalized = content.replaceAll('\n', ' ').trim();
  if (normalized.isEmpty) return '';
  return normalized.length > 120 ? '${normalized.substring(0, 120)}…' : normalized;
}