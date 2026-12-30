import 'package:flutter_test/flutter_test.dart';
import 'package:suitmedia_mobile_test/core/utils/palindrome.dart';

void main() {
  group('isPalindrome', () {
    test('matches specification examples', () {
      expect(isPalindrome('kasur rusak'), isTrue);
      expect(isPalindrome('step on no pets'), isTrue);
      expect(isPalindrome('put it up'), isTrue);
      expect(isPalindrome('suitmedia'), isFalse);
    });

    test('ignores letter case, spaces, and punctuation', () {
      expect(isPalindrome('Kasur Rusak'), isTrue);
      expect(isPalindrome('A man, a plan, a canal: Panama!'), isTrue);
      expect(isPalindrome('12321'), isTrue);
      expect(isPalindrome('12345'), isFalse);
    });

    test('returns false for empty or non-alphanumeric input', () {
      expect(isPalindrome(''), isFalse);
      expect(isPalindrome('    '), isFalse);
      expect(isPalindrome('!!!???'), isFalse);
    });
  });
}
