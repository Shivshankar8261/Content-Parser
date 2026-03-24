import 'package:flutter_test/flutter_test.dart';
import 'package:content_parser/engines/analyzer.dart';

void main() {
  group('Analyzer.identifyKeywords', () {
    test('counts word frequency correctly — "Hello hello world world world"', () {
      final result = Analyzer.identifyKeywords('Hello hello world world world');
      final worldEntry = result.firstWhere((k) => k.word == 'world');
      final helloEntry = result.firstWhere((k) => k.word == 'hello');

      expect(worldEntry.count, 3);
      expect(helloEntry.count, 2);
    });

    test('results are sorted by frequency, highest first', () {
      final result = Analyzer.identifyKeywords('alpha alpha alpha beta beta gamma');
      expect(result.first.word, 'alpha');
      expect(result.first.count, 3);
      expect(result[1].word, 'beta');
      expect(result[1].count, 2);
    });

    test('removes punctuation correctly', () {
      final result = Analyzer.identifyKeywords('greeting! greeting? greeting. conversation, conversation');
      final greetingEntry = result.firstWhere((k) => k.word == 'greeting');
      final convEntry = result.firstWhere((k) => k.word == 'conversation');

      expect(greetingEntry.count, 3);
      expect(convEntry.count, 2);
    });

    test('converts text to lowercase', () {
      final result = Analyzer.identifyKeywords('Flutter FLUTTER flutter');
      final entry = result.firstWhere((k) => k.word == 'flutter');
      expect(entry.count, 3);
    });

    test('removes stopwords', () {
      final result = Analyzer.identifyKeywords('the and or but in on at to for');
      expect(result.isEmpty, true);
    });

    test('filters out pure numbers', () {
      final result = Analyzer.identifyKeywords('123 456 hello hello');
      expect(result.length, 1);
      expect(result.first.word, 'hello');
    });

    test('handles empty input', () {
      final result = Analyzer.identifyKeywords('');
      expect(result.isEmpty, true);
    });

    test('realistic content: greeting → 12, conversation → 8', () {
      final text = List.filled(12, 'greeting').join(' ') +
          ' ' +
          List.filled(8, 'conversation').join(' ');
      final result = Analyzer.identifyKeywords(text);
      final greetingEntry = result.firstWhere((k) => k.word == 'greeting');
      final convEntry = result.firstWhere((k) => k.word == 'conversation');

      expect(greetingEntry.count, 12);
      expect(convEntry.count, 8);
      expect(result.first.word, 'greeting'); // greeting should be first (higher count)
    });
  });
}
