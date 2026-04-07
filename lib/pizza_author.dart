bool isPizzaAuthorEmail(String? authorEmail, String? currentUserEmail) {
  final a = authorEmail?.trim().toLowerCase() ?? '';
  final b = currentUserEmail?.trim().toLowerCase() ?? '';
  if (a.isEmpty || b.isEmpty) return false;
  return a == b;
}

