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

import 'dart:convert';

import 'package:betto_codec_csv/betto_codec_csv.dart'
    show CsvCodec, CsvDialect, CsvException, Decoder, Rfc4180Dialect;
import 'package:betto_common/string.dart' show StringExtension;
import 'package:betto_recordset/betto_recordset.dart'
    show FieldSchema, RecordSetHeader, FieldParser;
import 'package:betto_schema/betto_schema.dart' show ExclusiveMinimum;
import 'package:test/test.dart';

// Just a small class to use in the tests
class Employee {
  final String name;
  final int points;

  Employee(this.name, this.points);

  factory Employee.fromJsonString(String input) {
    final data = json.decode(input);
    return Employee(data['name'] as String, data['points'] as int);
  }
}

/*
Tests are based on [RFC4180](https://www.rfc-editor.org/rfc/rfc4180.html).

Refer to Section 2 of the RFC for the format definition.

Note that RFC 4180 uses `CRLF` as the line separator but this implementation
allows for `LF` as well.
*/

/// Used at the end of the test source
///
/// The last record in the file may or may not have an ending line break
///
/// Note that `CRLF` is used in the RFC but this implementation allows for `LF`
/// as well.
const testSourceSuffixes = ['', '\n', '\r\n'];

void main() {
  test('dialect', () {
    final dialect = Rfc4180Dialect();
    expect(dialect == CsvDialect.rfc4180Dialect, isTrue);
    expect(dialect.hashCode == CsvDialect.rfc4180Dialect.hashCode, isTrue);
    expect(dialect.multiLineRecords, isTrue);
    expect(dialect.isMultiLine, isTrue);
    expect(dialect.isSingleLine, isFalse);
    expect(dialect.delimiter, ',');
    expect(dialect.quoteChar, '"');
    expect(dialect.trimSurroundingWhitespace, isFalse);
    expect(dialect.ignoreEmptyLines, isFalse);
    expect(dialect.lineCommentMarker, '');
    expect(dialect.bookendChar, '');
    expect(dialect.hasHeaderRow, isFalse);
    expect(dialect.commentPrefixLength, 0);
  });

  group('empty', () {
    final csv = Decoder(dialect: Rfc4180Dialect());

    for (final suffix in testSourceSuffixes) {
      test('empty input string (suffix: ${suffix.runes})', () {
        final result = csv.decode(suffix);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isNotEmpty, isTrue);

        expect(result.first.values.toList(), ['']);
      });
    }
  });

  group('single line - no header', () {
    final csv = Decoder(dialect: Rfc4180Dialect());
    for (final suffix in testSourceSuffixes) {
      test('Basic usage (suffix: ${suffix.runes})', () {
        final input = 'a,b,c$suffix';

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

      test('Basic usage - whitespace (suffix: ${suffix.runes})', () {
        final input = 'a , b ,c $suffix';

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);
        expect(record.values.toList(), ['a ', ' b ', 'c ']);
      });

      test('Quoted (suffix: ${suffix.runes})', () {
        final input = '"a","b","c"$suffix';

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

      test('Quoted subset (suffix: ${suffix.runes})', () {
        final input = '"a",b,"c"$suffix';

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

      test('Quoted multiline (suffix: ${suffix.runes})', () {
        final input = '"a","b\n1","c"$suffix';

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b\n1');
        expect(record.valueAt(2), 'c');

        expect(record.values.toList(), ['a', 'b\n1', 'c']);

        expect(record['0']?.value, 'a');
        expect(record['1']?.value, 'b\n1');
        expect(record['2']?.value, 'c');
      });

      test('Quoted with internal quotes (suffix: ${suffix.runes})', () {
        final input = '"""a""","b""","c ""3"" po"$suffix';

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['0', '1', '2']);

        expect(record.valueAt(0), '"a"');
        expect(record.valueAt(1), 'b"');
        expect(record.valueAt(2), 'c "3" po');
      });
    }
  });

  group('two lines - no header', () {
    final csv = Decoder(dialect: Rfc4180Dialect());
    for (final suffix in testSourceSuffixes) {
      final eol = suffix.contains('\r\n') ? '\r\n' : '\n';
      test('Basic usage (suffix: ${suffix.runes})', () {
        final input = ['a,b,c', 'd,e,f'].join(eol) + suffix;

        final result = csv.decode(input);

        expect(result.length, 2);

        var record = result[0];
        expect(record.fieldNames.toList(), ['0', '1', '2']);
        expect(record.values.toList(), ['a', 'b', 'c']);

        record = result[1];
        expect(record.fieldNames.toList(), ['0', '1', '2']);
        expect(record.values.toList(), ['d', 'e', 'f']);
      });

      test('Quoted (suffix: ${suffix.runes})', () {
        final input = ['"a","b","c"', '"d","e","f"'].join(eol) + suffix;

        final result = csv.decode(input);

        expect(result.length, 2);

        var record = result[0];
        expect(record.fieldNames.toList(), ['0', '1', '2']);
        expect(record.values.toList(), ['a', 'b', 'c']);

        record = result[1];
        expect(record.fieldNames.toList(), ['0', '1', '2']);
        expect(record.values.toList(), ['d', 'e', 'f']);
      });

      test('Quoted subset (suffix: ${suffix.runes})', () {
        final input = ['"a",b,"c"', 'd,"e","f"'].join(eol) + suffix;

        final result = csv.decode(input);

        expect(result.length, 2);

        var record = result[0];
        expect(record.fieldNames.toList(), ['0', '1', '2']);
        expect(record.values.toList(), ['a', 'b', 'c']);

        record = result[1];
        expect(record.fieldNames.toList(), ['0', '1', '2']);
        expect(record.values.toList(), ['d', 'e', 'f']);
      });

      test('Quoted multiline (suffix: ${suffix.runes})', () {
        final input = ['"a","b\n1","c"', 'd,"e","f\nn"'].join(eol) + suffix;

        final result = csv.decode(input);

        expect(result.length, 2);

        var record = result[0];
        expect(record.fieldNames.toList(), ['0', '1', '2']);
        expect(record.values.toList(), ['a', 'b\n1', 'c']);

        record = result[1];
        expect(record.fieldNames.toList(), ['0', '1', '2']);
        expect(record.values.toList(), ['d', 'e', 'f\nn']);
      });

      test('Quoted with internal quotes (suffix: ${suffix.runes})', () {
        final input =
            ['"""a""","b""","c ""3"" po"', 'd,"e","f"'].join(eol) + suffix;

        final result = csv.decode(input);

        expect(result.length, 2);

        var record = result[0];
        expect(record.fieldNames.toList(), ['0', '1', '2']);
        expect(record.values.toList(), ['"a"', 'b"', 'c "3" po']);

        record = result[1];
        expect(record.fieldNames.toList(), ['0', '1', '2']);
        expect(record.values.toList(), ['d', 'e', 'f']);
      });
    }
  });

  group('single data line - with header', () {
    final csv = Decoder(dialect: Rfc4180Dialect(hasHeaderRow: true));

    for (final suffix in testSourceSuffixes) {
      final eol = suffix.isCrLf ? '\r\n' : '\n';

      test('Basic usage (suffix: ${suffix.runes})', () {
        final input = ['col1,col2,col3', 'a,b,c'].join(eol);

        final result = csv.decode('$input$suffix');

        expect(result, isNotNull);
        expect(result.length, 1);
        expect(result.isJagged, isFalse);

        final record = result.first;
        expect(record.length, 3);
        expect(record.fieldNames, isNotEmpty);
        expect(record.fieldNames.toList(), ['col1', 'col2', 'col3']);

        expect(record.valueAt(0), 'a');
        expect(record.valueAt(1), 'b');
        expect(record.valueAt(2), 'c');

        expect(record['col1']?.value, 'a');
        expect(record['col2']?.value, 'b');
        expect(record['col3']?.value, 'c');
      });

      test('Quoted (suffix: ${suffix.runes})', () {
        final input = [
          '"col1","col2","col3"',
          '"a","b","c"',
          '"d","e","f"',
        ].join(eol);

        final result = csv.decode('$input$suffix');

        expect(result, isNotNull);
        expect(result.length, 2);

        expect(result[0]['col1']?.value, 'a');
        expect(result[0]['col2']?.value, 'b');
        expect(result[0]['col3']?.value, 'c');

        expect(result[1]['col1']?.value, 'd');
        expect(result[1]['col2']?.value, 'e');
        expect(result[1]['col3']?.value, 'f');
      });

      test('Quoted subset (suffix: ${suffix.runes})', () {
        final input = ['col1,col2,col3', '"a",b,"c"', 'd,e,"f"'].join(eol);

        final result = csv.decode('$input$suffix');

        expect(result, isNotNull);
        expect(result.length, 2);

        expect(result[0]['col1']?.value, 'a');
        expect(result[0]['col2']?.value, 'b');
        expect(result[0]['col3']?.value, 'c');

        expect(result[1]['col1']?.value, 'd');
        expect(result[1]['col2']?.value, 'e');
        expect(result[1]['col3']?.value, 'f');
      });

      test('Quoted multiline (suffix: ${suffix.runes})', () {
        final input = ['col1,col2,col3', '"a","b\n1","c"', 'd,e,f'].join(eol);

        final result = csv.decode('$input$suffix');

        expect(result[0]['col1']?.value, 'a');
        expect(result[0]['col2']?.value, 'b\n1');
        expect(result[0]['col3']?.value, 'c');

        expect(result[1]['col1']?.value, 'd');
        expect(result[1]['col2']?.value, 'e');
        expect(result[1]['col3']?.value, 'f');
      });

      test('Quoted with internal quotes (suffix: ${suffix.runes})', () {
        final input = [
          'col1,col2,col3',
          '"""a""","b""","c ""3"" po"',
          'd,e,f',
        ].join(eol);

        final result = csv.decode('$input$suffix');

        expect(result[0]['col1']?.value, '"a"');
        expect(result[0]['col2']?.value, 'b"');
        expect(result[0]['col3']?.value, 'c "3" po');

        expect(result[1]['col1']?.value, 'd');
        expect(result[1]['col2']?.value, 'e');
        expect(result[1]['col3']?.value, 'f');
      });
    }
  });

  group('CSV with a specified header', () {
    test('Basic header row test - specified header', () async {
      final dialect = Rfc4180Dialect();
      final schemaName = FieldSchema.string('name');
      final schemaAge = FieldSchema.int('age');
      final schemaActive = FieldSchema.bool('active');

      final header = RecordSetHeader(
        schema: [schemaName, schemaAge, schemaActive],
      );

      final csv = Decoder(dialect: dialect, header: header);

      final eol = '\n';

      final input = ['storm,28,true', 'kyle,32,false'].join(eol);

      final result = csv.decode(input);

      expect(result, isNotNull);
      expect(result.length, 2);

      expect(result[0]['name']?.value, 'storm');
      expect(result[0]['name']?.value, isA<String>());
      expect(result[0]['age']?.value, 28);
      expect(result[0]['age']?.value, isA<int>());
      expect(result[0]['active']?.value, true);
      expect(result[0]['active']?.value, isA<bool>());

      expect(result[1]['name']?.value, 'kyle');
      expect(result[1]['age']?.value, 32);
      expect(result[1]['active']?.value, false);
    });

    test(
      'Basic header row test - specified header - CsvDialect.rfc4180',
      () async {
        final dialect = CsvDialect.rfc4180Dialect;
        final schemaName = FieldSchema.string('name');
        final schemaAge = FieldSchema.int('age');
        final schemaActive = FieldSchema.bool('active');

        final header = RecordSetHeader(
          schema: [schemaName, schemaAge, schemaActive],
        );

        final csv = Decoder(dialect: dialect, header: header);

        final eol = '\n';

        final input = ['storm,28,true', 'kyle,32,false'].join(eol);

        final result = csv.decode(input);

        expect(result, isNotNull);
        expect(result.length, 2);

        expect(result[0]['name']?.value, 'storm');
        expect(result[0]['name']?.value, isA<String>());
        expect(result[0]['age']?.value, 28);
        expect(result[0]['age']?.value, isA<int>());
        expect(result[0]['active']?.value, true);
        expect(result[0]['active']?.value, isA<bool>());

        expect(result[1]['name']?.value, 'kyle');
        expect(result[1]['age']?.value, 32);
        expect(result[1]['active']?.value, false);
      },
    );

    test('Basic header row test - specified header - CsvCodec', () async {
      final csv = CsvCodec().decoder;

      final eol = '\n';

      final input = ['storm,28,true', 'kyle,32,false'].join(eol);

      final result = csv.convert(input);

      expect(result, isNotNull);
      expect(result.length, 2);

      expect(result[0].fieldAt(0)?.value, 'storm');
      expect(result[0].fieldAt(1)?.value, '28');
      expect(result[0].fieldAt(2)?.value, 'true');

      expect(result[1].fieldAt(0)?.value, 'kyle');
      expect(result[1].fieldAt(1)?.value, '32');
      expect(result[1].fieldAt(2)?.value, 'false');
    });

    test('Basic header row test - with json - specified header', () async {
      final dialect = Rfc4180Dialect();

      final schemaEmployee = FieldSchema<Employee>('profile', type: Map);

      final schemaId = FieldSchema<int>(
        'id',
        type: int,
        isNullable: false,
        validators: [ExclusiveMinimum(0)],
      );

      final schemaActive = FieldSchema<bool>.bool('active', isNullable: false);

      final header = RecordSetHeader(
        schema: [schemaEmployee, schemaId, schemaActive],
        parsers: {
          'profile': FieldParser<String, Employee>(
            from: String,
            to: Employee,
            parserFunction: (input) => Employee.fromJsonString(input),
          ),
        },
      );

      final csv = Decoder(dialect: dialect, header: header);

      final eol = '\n';

      final input = [
        '"{""name"":""fred"",""points"":8}",1,true',
        '"{""name"":""jane"",""points"":2}",2,false',
      ].join(eol);

      final result = csv.decode(input);

      expect(result, isNotNull);
      expect(result.length, 2);

      final e1 = result[0]['profile']!.value as Employee;
      expect(e1.name, 'fred');
      expect(e1.points, 8);
      expect(result[0]['id']?.value, 1);
      expect(result[0]['active']?.value, true);

      final e2 = result[1]['profile']!.value as Employee;
      expect(e2.name, 'jane');
      expect(e2.points, 2);
      expect(result[1]['id']?.value, 2);
      expect(result[1]['active']?.value, false);
    });
  });

  group('invalid', () {
    test('single line, no header, unclosed quote', () async {
      final csv = Decoder(dialect: Rfc4180Dialect());
      final input = '"a';

      CsvException? exception;

      try {
        csv.decode(input);
      } on CsvException catch (e) {
        exception = e;
      }

      expect(exception, isNotNull);
      expect(exception, isA<CsvException>());
      expect(exception?.line, 1);
      expect(exception?.column, 2);
    });

    test('single line, no header, unclosed quote', () async {
      final csv = Decoder(dialect: Rfc4180Dialect());
      final input = '"a","b,"c"';

      CsvException? exception;

      try {
        csv.decode(input);
      } on CsvException catch (e) {
        exception = e;
      }

      expect(exception, isNotNull);
      expect(exception, isA<CsvException>());
      expect(exception?.line, 1);
      expect(exception?.column, 9);
    });

    test('multi line, no header, unclosed quote', () async {
      final csv = Decoder(dialect: Rfc4180Dialect());
      final input = '"a","b\n,"c"';

      CsvException? exception;

      try {
        csv.decode(input);
      } on CsvException catch (e) {
        exception = e;
      }

      expect(exception, isNotNull);
      expect(exception, isA<CsvException>());
      expect(exception?.line, 1);
      expect(exception?.column, 10);
    });
  });
}
