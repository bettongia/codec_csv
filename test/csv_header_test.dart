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
import 'package:betto_recordset/betto_recordset.dart'
    show FieldSchema, RecordSetHeader;
import 'package:test/test.dart';

void main() {
  group('CSV with a header row', () {
    final dialect = CsvDialect(
      delimiter: ',',
      hasHeaderRow: true,
      multiLineRecords: false,
    );

    final csv = Decoder(dialect: dialect);

    final eol = '\n';

    test('Basic header row test', () async {
      final input = ['first,second,third', '1,2,3'].join(eol);

      final result = csv.decode(input);

      expect(result, isNotNull);

      expect(result.isJagged, isFalse);

      final header = result.header;
      expect(header, isNotNull);
      expect(header!.length, 3);
      expect(header.fieldNames, ['first', 'second', 'third']);

      final fieldMap = header.schemaMap;
      expect(fieldMap, isNotNull);
      expect(fieldMap.length, 3);
      expect(fieldMap['first'], isNotNull);
      expect(fieldMap['first']!.name, 'first');
      expect(fieldMap['first']!.type, String);

      expect(fieldMap['second'], isNotNull);
      expect(fieldMap['second']!.name, 'second');
      expect(fieldMap['second']!.type, String);

      expect(fieldMap['third'], isNotNull);
      expect(fieldMap['third']!.name, 'third');
      expect(fieldMap['third']!.type, String);

      expect(result.length, 1);
      final first = result.first;
      expect(first, isNotNull);
      expect(first.values, ['1', '2', '3']);
      expect(first['first']!.value, '1');
      expect(first['second']!.value, '2');
      expect(first['third']!.value, '3');
      expect(first.valueAt(0), '1');
      expect(first.valueAt(1), '2');
      expect(first.valueAt(2), '3');
    });
  });

  group('CSV with a specified header', () {
    final dialect = CsvDialect(
      delimiter: ',',
      hasHeaderRow: false,
      multiLineRecords: false,
    );

    final schemaName = FieldSchema.string('name');
    final schemaAge = FieldSchema.int('age');
    final schemaActive = FieldSchema.bool('active');

    final header = RecordSetHeader(
      schema: [schemaName, schemaAge, schemaActive],
    );

    final csv = Decoder(dialect: dialect, header: header);

    final eol = '\n';

    test('Basic header row test - specified header', () async {
      final input = ['storm,28,true', 'kyle,32,false'].join(eol);

      final result = csv.decode(input);

      expect(result, isNotNull);

      expect(result.isJagged, isFalse);

      final header = result.header;
      expect(header, isNotNull);
      expect(header!.length, 3);
      expect(header.fieldNames, ['name', 'age', 'active']);

      final fieldMap = header.schemaMap;
      expect(fieldMap, isNotNull);
      expect(fieldMap.length, 3);
      expect(fieldMap['name'], isNotNull);
      expect(fieldMap['name']!.name, 'name');
      expect(fieldMap['name']!.type, String);

      expect(fieldMap['age'], isNotNull);
      expect(fieldMap['age']!.name, 'age');
      expect(fieldMap['age']!.type, int);

      expect(fieldMap['active'], isNotNull);
      expect(fieldMap['active']!.name, 'active');
      expect(fieldMap['active']!.type, bool);

      expect(result.length, 2);
    });
  });
}
