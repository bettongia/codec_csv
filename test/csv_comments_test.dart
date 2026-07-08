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

import 'package:betto_codec_csv/betto_codec_csv.dart' show Decoder, CsvDialect;
import 'package:betto_common/string.dart' show StringExtension;
import 'package:test/test.dart';

// Used at the end of the test source
const testSourceSuffixes = ['', '\n', '\r\n'];

void main() {
  group('Line Comments', () {
    for (final suffix in testSourceSuffixes) {
      test('File only has a comment (suffix: ${suffix.runes})', () {
        final eol = suffix.isCrLf ? '\r\n' : '\n';

        final input = ['#x'].join(eol);

        final csv = Decoder(dialect: CsvDialect(lineCommentMarker: '#'));

        final result = csv.decode('$input$suffix');

        expect(result, isNotNull);
        expect(result.length, 0);
        expect(result.isEmpty, isTrue);
        expect(result.isJagged, isFalse);
      });

      test('File only 2 comment lines (suffix: ${suffix.runes})', () {
        final eol = suffix.isCrLf ? '\r\n' : '\n';

        final input = ['# I am a comment', '# Good to know'].join(eol);

        final csv = Decoder(dialect: CsvDialect(lineCommentMarker: '#'));

        final result = csv.decode('$input$suffix');

        expect(result, isNotNull);
        expect(result.length, 0);
        expect(result.isEmpty, isTrue);
        expect(result.isJagged, isFalse);
      });

      test('Comments - 2 comments, 1 record (suffix: ${suffix.runes})', () {
        final eol = suffix.isCrLf ? '\r\n' : '\n';

        final input = ['#x', 'a,b,c', '#x'].join(eol);

        final csv = Decoder(dialect: CsvDialect(lineCommentMarker: '#'));

        final result = csv.decode('$input$suffix');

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
      test(
        'Comments - comment char is not first char (suffix: ${suffix.runes})',
        () {
          final input = ' #,b,c$suffix';
          final csv = Decoder();

          final result = csv.decode(input);

          expect(result, isNotNull);
          expect(result.length, 1);
          expect(result.isJagged, isFalse);

          final record = result.first;
          expect(record.length, 3);
          expect(record.fieldNames, isNotEmpty);
          expect(record.fieldNames.toList(), ['0', '1', '2']);

          expect(record.valueAt(0), ' #');
          expect(record.valueAt(1), 'b');
          expect(record.valueAt(2), 'c');
        },
      );
    }
  });

  group('Inline Comments', () {
    for (final suffix in testSourceSuffixes) {
      test('1 record (suffix: ${suffix.runes})', () {
        final eol = suffix.isCrLf ? '\r\n' : '\n';

        final input = ['a,b,c % comment'].join(eol);

        final csv = Decoder(
          dialect: CsvDialect(
            inlineCommentMarker: '%',
            trimSurroundingWhitespace: true,
          ),
        );

        final result = csv.decode('$input$suffix');

        expect(result, isNotNull);
        expect(result.length, 1);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');
      });

      test('1 record, inline: %% (suffix: ${suffix.runes})', () {
        final eol = suffix.isCrLf ? '\r\n' : '\n';

        final input = ['a,b,c %% comment'].join(eol);

        final csv = Decoder(
          dialect: CsvDialect(
            inlineCommentMarker: '%%',
            trimSurroundingWhitespace: true,
          ),
        );

        final result = csv.decode('$input$suffix');

        expect(result, isNotNull);
        expect(result.length, 1);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');
      });

      test(
        '1 record but no inline comment, inline: %% (suffix: ${suffix.runes})',
        () {
          final eol = suffix.isCrLf ? '\r\n' : '\n';

          final input = ['a,b,c % comment'].join(eol);

          final csv = Decoder(
            dialect: CsvDialect(
              inlineCommentMarker: '%%',
              trimSurroundingWhitespace: true,
            ),
          );

          final result = csv.decode('$input$suffix');

          expect(result, isNotNull);
          expect(result.length, 1);

          final record = result.first;
          expect(record.length, 3);
          expect(record.fieldNames, isNotEmpty);
          expect(record.fieldNames.toList(), ['0', '1', '2']);

          expect(record.valueAt(0), 'a');
          expect(record.valueAt(1), 'b');
          expect(record.valueAt(2), 'c % comment');
        },
      );
    }
  });
}
