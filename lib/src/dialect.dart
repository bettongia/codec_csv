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

import 'package:collection/collection.dart' show SetEquality;

/// Describes the formatting rules used to read and write CSV text.
///
/// A dialect controls things like the field [delimiter], whether values
/// are [quoteChar]-quoted, and whether the first row is a [hasHeaderRow].
/// Use [CsvDialect.basic] for a permissive, comma-delimited default, or
/// [Rfc4180Dialect] for strict [RFC 4180](https://www.rfc-editor.org/info/rfc4180)
/// compliance.
class CsvDialect {
  /// The field delimiter
  final String delimiter;

  /// The character used at the start and end of a record
  final String bookendChar;

  /// The character used to quote field values
  ///
  /// To escape the [quoteChar], use two in a row, e.g. `""`
  final String quoteChar;

  /// True if the first row provides the column names, false otherwise.
  ///
  /// By default a header row will be thrown away if a [RecordSetHeader]
  /// is provided.
  final bool hasHeaderRow;

  /// Remove whitespace at the beginning and end of each field.
  ///
  /// Note that, if [quoteChar] is set, leading and trailing whitespace
  /// within the quoted value are respected.
  final bool trimSurroundingWhitespace;

  /// True if a line with no content or just whitespace should be ignored.
  final bool ignoreEmptyLines;

  /// True if records can span multiple lines.
  ///
  /// By default, records are delimited by newlines. However, with a
  /// [quoteChar] set, a field can span multiple lines.
  final bool multiLineRecords;

  /// Lines starting with this value are ignored.
  final String lineCommentMarker;

  /// The line contents beyond the [lineCommentMarker] are ignored.
  final String inlineCommentMarker;

  /// Lines to ignore when parsing.
  ///
  /// If a negative value is provided, it will ignore lines at the end of the
  /// file. For example, `-1` will ignore the last line.
  final Set<int> ignoredLines;

  /// Creates a mutable [CsvDialect], copying [ignoredLines] into a new set.
  ///
  /// Prefer [CsvDialect.simple] for a `const`-constructible dialect.
  CsvDialect({
    this.delimiter = ',',
    this.quoteChar = '',
    this.bookendChar = '',
    this.hasHeaderRow = false,
    this.trimSurroundingWhitespace = false,
    this.ignoreEmptyLines = true,
    this.lineCommentMarker = '',
    this.inlineCommentMarker = '',
    this.multiLineRecords = false,
    Set<int> ignoredLines = const {},
  }) : ignoredLines = {} {
    this.ignoredLines.addAll(ignoredLines);
  }

  /// Creates a `const` [CsvDialect].
  const CsvDialect.simple({
    this.delimiter = ',',
    this.quoteChar = '',
    this.bookendChar = '',
    this.hasHeaderRow = false,
    this.trimSurroundingWhitespace = false,
    this.ignoreEmptyLines = true,
    this.lineCommentMarker = '',
    this.inlineCommentMarker = '',
    this.multiLineRecords = false,
    this.ignoredLines = const {},
  });

  /// Creates a `const` [CsvDialect] that conforms to
  /// [RFC 4180](https://www.rfc-editor.org/info/rfc4180): comma-delimited,
  /// double-quote-quoted, with multi-line quoted fields supported and empty
  /// lines preserved.
  ///
  /// Set [hasHeaderRow] to `true` if the CSV text's first row provides the
  /// column names.
  const CsvDialect.rfc4180({
    this.hasHeaderRow = false,
    this.bookendChar = '',
    this.lineCommentMarker = '',
    this.inlineCommentMarker = '',
    this.delimiter = ',',
    this.quoteChar = '"',
    this.trimSurroundingWhitespace = false,
    this.ignoreEmptyLines = false,
    this.multiLineRecords = true,
    this.ignoredLines = const {},
  });

  /// True if [quoteChar] is set, so fields may be quoted.
  bool get hasQuotes => quoteChar.isNotEmpty;

  /// True if [bookendChar] is set, so records are wrapped in it.
  bool get hasBookends => bookendChar.isNotEmpty;

  /// True if either [lineCommentMarker] or [inlineCommentMarker] is set.
  bool get hasComments =>
      lineCommentMarker.isNotEmpty || inlineCommentMarker.isNotEmpty;

  /// True if [lineCommentMarker] is set.
  bool get hasLineComments => lineCommentMarker.isNotEmpty;

  /// True if [inlineCommentMarker] is set.
  bool get hasInLineComments => inlineCommentMarker.isNotEmpty;

  /// The length of [lineCommentMarker].
  int get commentPrefixLength => lineCommentMarker.length;

  /// True if [multiLineRecords] is enabled.
  bool get isMultiLine => multiLineRecords;

  /// True if [multiLineRecords] is disabled.
  bool get isSingleLine => !multiLineRecords;

  /// A permissive, comma-delimited dialect with no quoting or bookends.
  static const basic = CsvDialect.simple();

  /// A shared instance built with [CsvDialect.rfc4180].
  static final rfc4180Dialect = CsvDialect.rfc4180();

  @override
  bool operator ==(Object other) =>
      other is CsvDialect &&
      delimiter == other.delimiter &&
      quoteChar == other.quoteChar &&
      bookendChar == other.bookendChar &&
      hasHeaderRow == other.hasHeaderRow &&
      trimSurroundingWhitespace == other.trimSurroundingWhitespace &&
      ignoreEmptyLines == other.ignoreEmptyLines &&
      lineCommentMarker == other.lineCommentMarker &&
      inlineCommentMarker == other.inlineCommentMarker &&
      multiLineRecords == other.multiLineRecords &&
      SetEquality().equals(ignoredLines, other.ignoredLines);

  @override
  int get hashCode => Object.hashAll([
    delimiter,
    quoteChar,
    bookendChar,
    hasHeaderRow,
    trimSurroundingWhitespace,
    ignoreEmptyLines,
    lineCommentMarker,
    inlineCommentMarker,
    multiLineRecords,
    Object.hashAllUnordered(ignoredLines),
  ]);
}

/// A [CsvDialect] that conforms to [RFC 4180](https://www.rfc-editor.org/info/rfc4180):
/// comma-delimited, double-quote-quoted, with multi-line quoted fields
/// supported and empty lines preserved.
class Rfc4180Dialect extends CsvDialect {
  /// Creates an RFC 4180 dialect. Set [hasHeaderRow] to `true` if the CSV
  /// text's first row provides the column names.
  Rfc4180Dialect({super.hasHeaderRow = false})
    : super(
        delimiter: ',',
        quoteChar: '"',
        trimSurroundingWhitespace: false,
        ignoreEmptyLines: false,
        lineCommentMarker: '',
        multiLineRecords: true,
      );
}
