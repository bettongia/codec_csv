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

// Subset of https://www.unicode.org/Public/UCD/latest/ucd/CaseFolding.txt

import 'package:betto_codec_csv/betto_codec_csv.dart' show Decoder, CsvDialect;
import 'package:betto_recordset/betto_recordset.dart'
    show FieldSchema, FieldParser, RecordSetHeader;
import 'package:test/test.dart';

final unicodeExample = '''
# Property: Case_Folding

#  All code points not explicitly listed for Case_Folding
#  have the value C for the status field, and the code point itself for the mapping field.

# =================================================================
0041; C; 0061; # LATIN CAPITAL LETTER A
0042; C; 0062; # LATIN CAPITAL LETTER B
0149; F; 02BC 006E; # LATIN SMALL LETTER N PRECEDED BY APOSTROPHE
03B0; F; 03C5 0308 0301; # GREEK SMALL LETTER UPSILON WITH DIALYTIKA AND TONOS
1E921; C; 1E943; # ADLAM CAPITAL LETTER SHA
''';

void main() {
  group('Unicode example', () {
    // Uses a subset of
    // https://www.unicode.org/Public/UCD/latest/ucd/CaseFolding.txt
    test('Case folding example', () {
      final schemaCode = FieldSchema.int('code', isNullable: false);
      final schemaStatus = FieldSchema.string('status', isNullable: false);
      final schemaMapping = FieldSchema(
        'mapping',
        type: List<int>,
        isNullable: false,
      );

      final hexFieldParser = FieldParser<String, int>(
        from: String,
        to: int,
        parserFunction: (s) => int.parse(s, radix: 16),
      );

      final hexListFieldParser = FieldParser<String, List<int>>(
        from: String,
        to: List<int>,
        parserFunction: (s) {
          final result = <int>[];
          for (final i in s.trim().split(' ')) {
            result.add(int.parse(i, radix: 16));
          }
          return result;
        },
      );

      final header = RecordSetHeader(
        schema: [schemaCode, schemaStatus, schemaMapping],
        parsers: {'code': hexFieldParser, 'mapping': hexListFieldParser},
      );

      final csv = Decoder(
        header: header,
        dialect: CsvDialect(
          delimiter: ';',
          lineCommentMarker: '#',
          inlineCommentMarker: '#',
          trimSurroundingWhitespace: true,
          ignoreEmptyLines: true,
          hasHeaderRow: false,
        ),
      );

      final result = csv.decode(unicodeExample);

      expect(result.length, 5);

      //0041; C; 0061; # LATIN CAPITAL LETTER A

      final r1 = result[0];
      expect(r1.values, [
        0x41,
        'C',
        [0x61],
        '',
      ]);

      //0042; C; 0062; # LATIN CAPITAL LETTER B
      final r2 = result[1];
      expect(r2.values, [
        0x42,
        'C',
        [0x62],
        '',
      ]);

      //0149; F; 02BC 006E; # LATIN SMALL LETTER N PRECEDED BY APOSTROPHE
      final r3 = result[2];
      expect(r3.values, [
        0x149,
        'F',
        [0x2BC, 0x6E],
        '',
      ]);

      //03B0; F; 03C5 0308 0301; # GREEK SMALL LETTER UPSILON WITH DIALYTIKA AND TONOS
      final r4 = result[3];
      expect(r4.values, [
        0x3B0,
        'F',
        [0x3C5, 0x308, 0x301],
        '',
      ]);

      //1E921; C; 1E943; # ADLAM CAPITAL LETTER SHA
      final r5 = result[4];
      expect(r5.values, [
        0x1E921,
        'C',
        [0x1E943],
        '',
      ]);
    });
  });
}
