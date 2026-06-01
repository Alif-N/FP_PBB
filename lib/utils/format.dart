/// Mengubah [dt] menjadi teks relatif berbahasa Indonesia, mis. "5 menit lalu".
String timeAgo(DateTime? dt) {
  if (dt == null) return '-';
  final diff = DateTime.now().difference(dt);
  if (diff.inSeconds < 60) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  if (diff.inDays < 7) return '${diff.inDays} hari lalu';
  if (diff.inDays < 30) return '${(diff.inDays / 7).floor()} minggu lalu';
  return '${(diff.inDays / 30).floor()} bulan lalu';
}

const _hari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

/// Format jam:menit lokal, mis. "09:05".
String clock(DateTime? dt) {
  if (dt == null) return '--:--';
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

/// Nama hari berbahasa Indonesia.
String dayName(DateTime dt) => _hari[(dt.weekday - 1) % 7];
