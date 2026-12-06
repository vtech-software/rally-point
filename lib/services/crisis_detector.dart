/// On-device check for crisis language in text the user types.
///
/// IMPORTANT: this phrase list is a starting point only. Have a licensed
/// clinician review and expand it before release. A match never contacts
/// anyone; it only shows the crisis support sheet.
class CrisisDetector {
  static const List<String> _phrases = [
    'kill myself',
    'killing myself',
    'end my life',
    'end it all',
    'take my life',
    'suicide',
    'suicidal',
    'want to die',
    'wanna die',
    'better off dead',
    'better off without me',
    'no reason to live',
    'not worth living',
    "can't go on",
    'cant go on',
    "don't want to be here",
    'dont want to be here',
    "won't be around",
    'hurt myself',
    'harm myself',
    'eat my gun',
    'eat a bullet',
    'final goodbye',
  ];

  static bool containsCrisisLanguage(String input) {
    final text = input.toLowerCase().replaceAll(RegExp(r'[’‘]'), "'");
    return _phrases.any(text.contains);
  }
}
