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

import 'package:betto_codec_csv/betto_codec_csv.dart' show CsvDialect;
import 'package:betto_recordset/betto_recordset.dart' show RecordSet, Field;

/// Encodes a [RecordSet] into CSV text.
///
/// This is the class that backs the package's `csvEncode` function and
/// `CsvEncoder` converter; prefer those unless you need direct control over
/// encoder construction.
class Encoder {
  /// The CSV Dialect used when rendering [RecordSet]s.
  final CsvDialect dialect;

  /// Creates an encoder that renders CSV text using [dialect].
  const Encoder({this.dialect = CsvDialect.basic});

  /// Shorthand for [encode].
  String call(RecordSet recordset) => encode(recordset);

  /// Renders [recordset] as CSV text using [dialect].
  ///
  /// Returns an empty string if [recordset] has no records.
  String encode(RecordSet recordset) {
    if (recordset.isEmpty) {
      return '';
    }

    final b = StringBuffer();

    if (recordset.header != null) {}

    for (final record in recordset.records) {
      b.writeln(
        dialect.bookendChar +
            record.fields.map((f) => _encodeField(f)).join(dialect.delimiter) +
            dialect.bookendChar,
      );
    }
    return b.toString();
  }

  String _encodeField(Field field) {
    final b = StringBuffer();

    b.write(dialect.quoteChar);
    if (dialect.quoteChar.isNotEmpty) {
      b.write(
        field.value.toString().replaceAll(
          dialect.quoteChar,
          dialect.quoteChar * 2,
        ),
      );
    } else {
      b.write(field.value.toString());
    }
    b.write(dialect.quoteChar);

    return b.toString();
  }
}
