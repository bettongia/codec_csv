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

import 'package:betto_codec_csv/src/encoder.dart' show Encoder;
import 'package:betto_recordset/betto_recordset.dart'
    show RecordSet, RecordSetHeader, FieldParsers;

import 'dialect.dart';
import 'decoder.dart';

export 'dialect.dart' show CsvDialect, Rfc4180Dialect;
export 'encoder.dart' show Encoder;
export 'decoder.dart' show Decoder;
export 'exception.dart' show CsvException;

/// A shared, RFC 4180-based instance of [CsvCodec].
///
/// Use this instead of creating a new [CsvCodec] when the default
/// RFC 4180 dialect is sufficient.
const csv = CsvCodec();

/// Codec for comma (and other) separated values.
///
/// Based on [RFC 4180](https://www.rfc-editor.org/info/rfc4180)
class CsvCodec extends Codec<RecordSet, String> {
  const CsvCodec();

  @override
  CsvDecoder get decoder => CsvDecoder(dialect: CsvDialect.rfc4180());

  @override
  CsvEncoder get encoder => CsvEncoder(dialect: Rfc4180Dialect());
}

/// Parses [source] as CSV and returns the resulting [RecordSet].
///
/// [dialect] controls the delimiter, quoting and other formatting rules
/// used while parsing; it defaults to [CsvDialect.rfc4180].
///
/// If [header] is provided it is used as the [RecordSetHeader] for every
/// row, and any header row present in [source] (per
/// [CsvDialect.hasHeaderRow]) is discarded. Otherwise, when
/// [CsvDialect.hasHeaderRow] is `true`, the first row of [source] is
/// consumed and used to build the header instead.
///
/// [parsers] supplies the default [FieldParsers] used to convert field
/// values when no more specific parser is registered on [header].
///
/// Throws a [CsvException] if [source] does not conform to [dialect].
RecordSet csvDecode(
  String source, {
  CsvDialect dialect = const CsvDialect.rfc4180(),
  RecordSetHeader? header,
  FieldParsers? parsers,
}) => Decoder(dialect: dialect, header: header, fieldParsers: parsers)(source);

/// A [Converter] that decodes CSV text into a [RecordSet].
///
/// This is the [Converter]-based counterpart to [csvDecode], suitable for
/// use with a [CsvCodec] or anywhere a `Converter<String, RecordSet>` is
/// expected.
final class CsvDecoder extends Converter<String, RecordSet> {
  /// The CSV Dialect for parsing
  final CsvDialect dialect;

  /// The header schema
  final RecordSetHeader? _header;

  final FieldParsers? _fieldParsers;

  /// Creates a decoder that parses using [dialect].
  ///
  /// See [csvDecode] for the meaning of [header] and [parsers].
  const CsvDecoder({
    this.dialect = const CsvDialect.rfc4180(),
    this._header,
    FieldParsers? parsers,
  }) : _fieldParsers = parsers;

  @override
  RecordSet convert(String input) {
    return csvDecode(
      input,
      dialect: dialect,
      header: _header,
      parsers: _fieldParsers,
    );
  }
}

/// Encodes [entries] as CSV text using [dialect].
///
/// This is a convenience wrapper around [Encoder.encode].
String csvEncode(
  RecordSet entries, {
  CsvDialect dialect = const CsvDialect.rfc4180(),
}) => Encoder(dialect: dialect).encode(entries);

/// A [Converter] that encodes a [RecordSet] into CSV text.
///
/// This is the [Converter]-based counterpart to [csvEncode], suitable for
/// use with a [CsvCodec] or anywhere a `Converter<RecordSet, String>` is
/// expected.
final class CsvEncoder extends Converter<RecordSet, String> {
  /// The CSV Dialect for parsing
  final CsvDialect dialect;

  /// Creates an encoder that renders CSV text using [dialect].
  const CsvEncoder({this.dialect = const CsvDialect.rfc4180()});

  @override
  String convert(RecordSet input) {
    return csvEncode(input, dialect: dialect);
  }
}
