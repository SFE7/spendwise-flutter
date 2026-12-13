String formatTnd(int millimes) {
  final sign = millimes < 0 ? '-' : '';
  final absolute = millimes.abs();
  final dinars = absolute ~/ 1000;
  final fraction = (absolute % 1000).toString().padLeft(3, '0');
  final groupedDinars = dinars.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  return '$sign$groupedDinars.$fraction TND';
}

int? parseTndMillimes(String input) {
  final normalized = input.trim().replaceAll(',', '.');
  final match = RegExp(r'^(\d+)(?:\.(\d{0,3}))?$').firstMatch(normalized);
  if (match == null) return null;

  final dinars = int.tryParse(match.group(1)!);
  final millimePart = int.tryParse((match.group(2) ?? '').padRight(3, '0'));
  if (dinars == null || millimePart == null) return null;

  return dinars * 1000 + millimePart;
}
