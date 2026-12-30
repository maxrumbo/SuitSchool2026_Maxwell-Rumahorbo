/// Returns `true` if [input] reads the same forwards and backwards,
/// ignoring letter case, whitespace, and punctuation (retaining ASCII letters
/// and digits only). Returns `false` if no alphanumeric characters remain.
bool isPalindrome(String input) {
  final cleaned = input.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  if (cleaned.isEmpty) {
    return false;
  }

  var left = 0;
  var right = cleaned.length - 1;
  while (left < right) {
    if (cleaned[left] != cleaned[right]) {
      return false;
    }
    left++;
    right--;
  }
  return true;
}
