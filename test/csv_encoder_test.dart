// Copyright 2026 The Authors. See the AUTHORS file for details.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      https://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'package:betto_codec_csv/src/csv_base.dart';
import 'package:betto_recordset/betto_recordset.dart' show RecordSet;
import 'package:test/test.dart';

void main() {
  group('Encoding', () {
    test('empty recordset', () async {
      final rs = RecordSet();
      final result = csvEncode(rs);
      expect(result, '');
    });
    test('two record recordset - without header', () async {
      final rs = RecordSet();
      rs.newRecord([3]);
      rs.newRecord([5]);

      final result = csvEncode(rs);
      expect(result, '"3"\n"5"\n');
    });

    test('Basic usage - with quotes around values, quoteChar=",'
        ' and a quoted-quote in a value', () {
      final input = '"a","""hello""","c"';
      final dialect = CsvDialect(quoteChar: '"');

      expect(
        Encoder(dialect: dialect)(Decoder(dialect: dialect).decode(input)),
        '$input\n',
      );

      expect(
        CsvCodec().encoder.convert(CsvCodec().decoder.convert(input)),
        '$input\n',
      );
    });
  });
}
