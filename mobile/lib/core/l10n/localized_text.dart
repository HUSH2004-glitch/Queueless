String localizedText({
  required String english,
  required String? urdu,
  required String languageCode,
}) {
  if (languageCode == 'ur' && urdu != null && urdu.trim().isNotEmpty) {
    return urdu;
  }
  return english;
}
