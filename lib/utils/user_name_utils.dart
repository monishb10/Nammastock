String formattedFirstName(String? displayName) {
  if (displayName == null) return 'User';

  final trimmed = displayName.trim();
  if (trimmed.isEmpty) return 'User';

  final firstWord = trimmed.split(RegExp(r'\s+')).first;
  if (firstWord.isEmpty) return 'User';

  final lower = firstWord.toLowerCase();
  return '${lower[0].toUpperCase()}${lower.substring(1)}';
}
