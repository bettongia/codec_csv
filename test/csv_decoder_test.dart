/*
 Copyright 2026 The Authors

 Licensed under the Apache License, Version 2.0 (the "License");
 you may not use this file except in compliance with the License.
 You may obtain a copy of the License at

      https://www.apache.org/licenses/LICENSE-2.0

 Unless required by applicable law or agreed to in writing, software
 distributed under the License is distributed on an "AS IS" BASIS,
 WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 See the License for the specific language governing permissions and
 limitations under the License.
 */

import 'package:betto_codec_csv/betto_codec_csv.dart'
    show CsvDialect, CsvException, Decoder, csvDecode;
import 'package:betto_common/string.dart' show StringExtension;
import 'package:test/test.dart';

// Used at the end of the test source
const testSourceSuffixes = ['', '\n', '\r\n'];

void main() {
  group('empty', () {
    for (final suffix in testSourceSuffixes) {
      test('empty input string (suffix: ${suffix.runes})', () {
        final csv = Decoder(dialect: CsvDialect(ignoreEmptyLines: false));

        final result = csv.decode(suffix);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isNotEmpty, isTrue);

        expect(result.first.values.toList(), ['']);
      });
    }
  });

  group('empty but with ignoreEmptyLines enabled', () {
    for (final suffix in testSourceSuffixes) {
      test('empty input string (suffix: ${suffix.runes})', () {
        final csv = Decoder(dialect: CsvDialect(ignoreEmptyLines: true));

        final result = csv.decode(suffix);

        expect(result, isNotNull);
        expect(result.length, 0);
        expect(result.isEmpty, isTrue);
      });
    }
  });

  group('Basic Dialect (default)', () {
    for (final suffix in testSourceSuffixes) {
      test('Basic usage (suffix: ${suffix.runes})', () {
        final input = 'a,b,c$suffix';
        final csv = Decoder();

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');

        expect(record.values.toList(), ['a', 'b', 'c']);

        expect(record['0']?.value, 'a');
        expect(record['1']?.value, 'b');
        expect(record['2']?.value, 'c');
      });

      test('Basic usage (suffix: ${suffix.runes}) - using call', () {
        final input = 'a,b,c$suffix';
        final csv = Decoder();

        final result = csv(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');

        expect(record.values.toList(), ['a', 'b', 'c']);

        expect(record['0']?.value, 'a');
        expect(record['1']?.value, 'b');
        expect(record['2']?.value, 'c');
      });

      test('Basic usage (suffix: ${suffix.runes}) - using parseCsv', () {
        final input = 'a,b,c$suffix';

        final result = Decoder.parseCsv(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');

        expect(record.values.toList(), ['a', 'b', 'c']);

        expect(record['0']?.value, 'a');
        expect(record['1']?.value, 'b');
        expect(record['2']?.value, 'c');
      });

      test('Basic usage (suffix: ${suffix.runes}) - using parseCsv', () {
        final input = 'a,b,c$suffix';

        final result = Decoder.parseCsv(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');

        expect(record.values.toList(), ['a', 'b', 'c']);

        expect(record['0']?.value, 'a');
        expect(record['1']?.value, 'b');
        expect(record['2']?.value, 'c');
      });

      test('Basic usage (suffix: ${suffix.runes}) - using csvDecode', () {
        final input = 'a,b,c$suffix';

        final result = csvDecode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');

        expect(record.values.toList(), ['a', 'b', 'c']);

        expect(record['0']?.value, 'a');
        expect(record['1']?.value, 'b');
        expect(record['2']?.value, 'c');
      });

      test('Basic usage - missing first value (suffix: ${suffix.runes})', () {
        final input = ',b,c$suffix';
        final csv = Decoder();

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), '');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');

        expect(record.values.toList(), ['', 'b', 'c']);

        expect(record['0']?.value, '');
        expect(record['1']?.value, 'b');
        expect(record['2']?.value, 'c');
      });

      test('Basic usage - missing 2nd value (suffix: ${suffix.runes})', () {
        final input = 'a,,c$suffix';
        final csv = Decoder();

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), '');
        expect(record.valueAt(2), 'c');

        expect(record.values.toList(), ['a', '', 'c']);

        expect(record['0']?.value, 'a');
        expect(record['1']?.value, '');
        expect(record['2']?.value, 'c');
      });

      test('Basic usage - missing last value (suffix: ${suffix.runes})', () {
        final input = 'a,b,$suffix';
        final csv = Decoder();

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), '');

        expect(record.values.toList(), ['a', 'b', '']);

        expect(record['0']?.value, 'a');
        expect(record['1']?.value, 'b');
        expect(record['2']?.value, '');
      });

      test('Basic usage - space is last value (suffix: ${suffix.runes})', () {
        final input = 'a,b, $suffix';
        final csv = Decoder();

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), ' ');

        expect(record.values.toList(), ['a', 'b', ' ']);

        expect(record['0']?.value, 'a');
        expect(record['1']?.value, 'b');
        expect(record['2']?.value, ' ');
      });
    }

    for (final suffix in testSourceSuffixes) {
      final eol = suffix.isCrLf ? '\r\n' : '\n';
      test('Basic usage - multiple rows (suffix: ${suffix.runes})', () {
        final input = ['a,b,c', 'd,e,f'].join(eol);
        final csv = Decoder();

        final result = csv.decode('$input$suffix');

        expect(result, isNotNull);
        expect(result.length, 2);
        expect(result.isJagged, isFalse);

        expect(result.recordAt(0).values, ['a', 'b', 'c']);
        expect(result.recordAt(1).values, ['d', 'e', 'f']);
      });
    }
  });

  group('Ignore lines', () {
    for (final suffix in testSourceSuffixes) {
      final eol = suffix.isCrLf ? '\r\n' : '\n';
      test('Ignore 1st line (suffix: ${suffix.runes})', () {
        final input = ['a,b,c', 'd,e,f'].join(eol);
        final csv = Decoder(dialect: CsvDialect(ignoredLines: {1}));

        final result = csv.decode('$input$suffix');

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        expect(result.recordAt(0).values, ['d', 'e', 'f']);
      });
      test(
        'Ignore 1st and 3rd line, only 2 lines (suffix: ${suffix.runes})',
        () {
          final input = ['a,b,c', 'd,e,f'].join(eol);
          final csv = Decoder(dialect: CsvDialect(ignoredLines: {1}));

          final result = csv.decode('$input$suffix');

          expect(result, isNotNull);
          expect(result.length, 1);
          expect(result.isJagged, isFalse);

          expect(result.recordAt(0).values, ['d', 'e', 'f']);
        },
      );
      test('Ignore 1st and 3rd line, 3 lines (suffix: ${suffix.runes})', () {
        final input = ['a,b,c', 'd,e,f', 'g,h,i'].join(eol);
        final csv = Decoder(dialect: CsvDialect(ignoredLines: {1, 3}));

        final result = csv.decode('$input$suffix');

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        expect(result.recordAt(0).values, ['d', 'e', 'f']);
      });
    }
  });

  group('Trim', () {
    final dialect = CsvDialect(trimSurroundingWhitespace: true);
    final fixtures = [
      ['a,b,c', 'd,e,f'],
      [' a , b , c ', ' d , e , f '],
      [' a, b ,  c', 'd,  e   ,f '],
    ];

    final missingValueFixtures = [
      [',,', ',,'],
      [' , , ', ' , , '],
    ];
    for (final suffix in testSourceSuffixes) {
      for (final data in fixtures) {
        final eol = suffix.isCrLf ? '\r\n' : '\n';
        test(
          'Basic usage  - multiple rows, trim (suffix: ${suffix.runes})',
          () {
            final input = data.join(eol);
            final csv = Decoder(dialect: dialect);

            final result = csv.decode('$input$suffix');

            expect(result, isNotNull);
            expect(result.length, 2);
            expect(result.isJagged, isFalse);

            expect(result.recordAt(0).values, ['a', 'b', 'c']);
            expect(result.recordAt(1).values, ['d', 'e', 'f']);
          },
        );
      }

      for (final data in missingValueFixtures) {
        final eol = suffix.isCrLf ? '\r\n' : '\n';
        test('Basic usage  - multiple rows, missing values, trim '
            '(suffix: ${suffix.runes})', () {
          final input = data.join(eol);
          final csv = Decoder(dialect: dialect);

          final result = csv.decode('$input$suffix');

          expect(result, isNotNull);
          expect(result.length, 2);
          expect(result.isJagged, isFalse);

          expect(result.recordAt(0).values, ['', '', '']);
          expect(result.recordAt(1).values, ['', '', '']);
        });
      }
    }
  });

  group('Bookends', () {
    final dialect = CsvDialect(delimiter: '|', bookendChar: '|');

    final dialectTrimmed = CsvDialect(
      delimiter: '|',
      bookendChar: '|',
      trimSurroundingWhitespace: true,
    );

    for (final suffix in testSourceSuffixes) {
      test('Basic usage - pipe table (suffix: ${suffix.runes})', () {
        final input = '|a|b|c|$suffix';
        final csv = Decoder(dialect: dialect);

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');
      });

      test('Basic usage - pipe table (suffix: ${suffix.runes})', () {
        final input = '| a | b | c |$suffix';
        final csv = Decoder(dialect: dialectTrimmed);

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');
      });

      test('Basic usage - pipe table, missing values '
          '(suffix: ${suffix.runes})', () {
        final input = '||||$suffix';
        final csv = Decoder(dialect: dialect);

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.valueAt(0), '');
        expect(record.valueAt(1), '');
        expect(record.valueAt(2), '');
      });
    }
  });
  group('Pipe tables - bad input', () {
    final dialect = CsvDialect(delimiter: '|', bookendChar: '|');

    for (final suffix in testSourceSuffixes) {
      test('Basic usage - missing start pipe (suffix: ${suffix.runes})', () {
        final input = 'a|b|c|$suffix';
        final csv = Decoder(dialect: dialect);

        expect(() => csv.decode(input), throwsA(isA<CsvException>()));
      });

      test('Basic usage - missing end pipe (suffix: ${suffix.runes})', () {
        final input = '|a|b|c$suffix';
        final csv = Decoder(dialect: dialect);

        expect(() => csv.decode(input), throwsA(isA<CsvException>()));
      });
    }
  });

  group('Quotes - single line', () {
    for (final suffix in testSourceSuffixes) {
      test('Basic usage - with quotes around values, no quoteChar'
          '(suffix: ${suffix.runes})', () {
        final input = '"a","b","c"$suffix';
        final csv = Decoder();

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), '"a"');
        expect(record.valueAt(1), '"b"');
        expect(record.valueAt(2), '"c"');
      });
      test('Basic usage - with quotes around values, quoteChar="'
          '(suffix: ${suffix.runes})', () {
        final input = '"a","b","c"$suffix';
        final csv = Decoder(dialect: CsvDialect(quoteChar: '"'));

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');
      });

      test('Basic usage - with quotes around values, quoteChar=",'
          ' and a quoted-quote in a value'
          ' (suffix: ${suffix.runes})', () {
        final input = '"a","""hello""","c"$suffix';
        final csv = Decoder(dialect: CsvDialect(quoteChar: '"'));

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), '"hello"');
        expect(record.valueAt(2), 'c');
      });

      test('Basic usage - with quotes around values, quoteChar=",'
          'spaces around quotes'
          ' (suffix: ${suffix.runes})', () {
        final input = ' "a" , "b" , "c" $suffix';
        final csv = Decoder(dialect: CsvDialect(quoteChar: '"'));

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');
      });

      test('Exception - with quotes around values, quoteChar=",'
          ' value outside quoted string'
          ' (suffix: ${suffix.runes})', () {
        final input = ' x"a" , "b" , "c" $suffix';
        final csv = Decoder(dialect: CsvDialect(quoteChar: '"'));

        expect(() => csv.decode(input), throwsA(isA<CsvException>()));
      });
    }
  });

  group('Quotes - multi line', () {
    for (final suffix in testSourceSuffixes) {
      test('Basic usage - with quotes around values, quoteChar=",'
          ' with newline in a value and multiline enabled'
          ' (suffix: ${suffix.runes})', () {
        final input = '"a","b\nee","c"$suffix';
        final csv = Decoder(
          dialect: CsvDialect(quoteChar: '"', multiLineRecords: true),
        );

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b\nee');
        expect(record.valueAt(2), 'c');
      });

      test('Exception - with quotes around values, quoteChar=",'
          ' with newline in a value and multiline disabled'
          ' (suffix: ${suffix.runes})', () {
        final input = '"a","b\nee","c"$suffix';
        final csv = Decoder(
          dialect: CsvDialect(quoteChar: '"', multiLineRecords: false),
        );

        expect(() => csv.decode(input), throwsA(isA<CsvException>()));
      });
    }
  });
}
