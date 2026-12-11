// Mengubah tanggal menjadi teks seperti "14/12/2026 08.42".
String formatTanggal(DateTime waktu) {
  String duaDigit(int angka) => angka.toString().padLeft(2, '0');

  return '${duaDigit(waktu.day)}/${duaDigit(waktu.month)}/${waktu.year} '
      '${duaDigit(waktu.hour)}.${duaDigit(waktu.minute)}';
}
