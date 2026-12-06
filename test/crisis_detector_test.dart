import 'package:flutter_test/flutter_test.dart';
import 'package:rally_point/data/models.dart';
import 'package:rally_point/services/crisis_detector.dart';

void main() {
  group('CrisisDetector', () {
    test('flags crisis phrases regardless of case or curly quotes', () {
      expect(CrisisDetector.containsCrisisLanguage('I want to END IT ALL'), isTrue);
      expect(CrisisDetector.containsCrisisLanguage('I can’t go on like this'), isTrue);
    });

    test('ignores ordinary text', () {
      expect(CrisisDetector.containsCrisisLanguage('Go for a run and call Mike'), isFalse);
    });
  });

  group('Buddy initials', () {
    test('uses first and last initials', () {
      expect(const Buddy(name: 'Mike Rivera', phone: '5551234567').initials, 'MR');
      expect(const Buddy(name: 'Dad', phone: '5551234567').initials, 'D');
    });
  });

  test('dayKey pads month and day', () {
    expect(dayKey(DateTime(2026, 3, 7)), '2026-03-07');
  });
}
