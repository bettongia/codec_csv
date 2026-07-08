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

import 'package:betto_codec_csv/src/exception.dart' show CsvException;
import 'package:betto_common/string.dart' show StringExtension;
import 'package:betto_recordset/betto_recordset.dart'
    show RecordSetHeader, FieldParsers, RecordSet;
import 'package:characters/characters.dart';

import 'dialect.dart';

/// Parses CSV text into a [RecordSet].
///
/// This is the class that backs the package's `csvDecode` function and
/// `CsvDecoder` converter; prefer those unless you need direct control over
/// decoder construction.
class Decoder {
  /// The CSV Dialect for parsing
  final CsvDialect dialect;

  /// The header schema
  final RecordSetHeader? _header;

  final FieldParsers? _fieldParsers;

  /// Creates a decoder that parses using [dialect].
  ///
  /// If a header is given it is used as the [RecordSetHeader] for every
  /// row; otherwise, when [dialect] has a header row, the first row of the
  /// parsed text is used to build one. Field parsers, if given, are used to
  /// convert field values when no more specific parser is registered on the
  /// header.
  const Decoder({
    this.dialect = CsvDialect.basic,
    this._header,
    this._fieldParsers,
  });

  /// Parses [source] and returns the resulting [RecordSet].
  ///
  /// Throws a [CsvException] if [source] does not conform to [dialect].
  RecordSet decode(String source) => _CsvDecoderRun.parse(
    source,
    dialect: dialect,
    header: _header,
    parsers: _fieldParsers,
  );

  /// Shorthand for [decode].
  RecordSet call(String source) => decode(source);

  /// Parses [source] as CSV using [dialect] and [header], without needing to
  /// construct a [Decoder] instance first.
  static RecordSet parseCsv(
    String source, {
    CsvDialect dialect = CsvDialect.basic,
    RecordSetHeader? header,
  }) => _CsvDecoderRun.parse(source, dialect: dialect, header: header);
}

class _CsvDecoderRun {
  final String source;

  /// The CSV Dialect for parsing
  final CsvDialect dialect;

  RecordSetHeader? header;

  FieldParsers? parsers;

  /// The current character position
  int currentPos = 0;

  late final int sourceLength = source.characters.length;

  // Set up the initial record set. If `header` is `null`
  // and the data has a header row, a new value for `recordSet`
  // will be created using the header row.
  RecordSet recordSet;

  // The current character in the parser
  String c = '';

  // The line number, with LF or CRLF designating a new line in [source]
  var line = 1;

  // Column will move to 1 when we enter the loop
  var column = 0;

  // The current record number
  // var recordNumber = 0;

  // Used to build up the current field value
  final currentValue = StringBuffer();

  // Used to build up the current record (or "row")
  final currentFields = <String>[];

  // True if we are parsing content within a quoted string
  var inQuotedString = false;

  // Set to true once parsing has started
  bool used = false;

  _CsvDecoderRun(
    this.source, {
    this.dialect = CsvDialect.basic,
    this.header,
    this.parsers,
  }) : recordSet = RecordSet(header: header, parsers: parsers);

  static RecordSet parse(
    String source, {
    CsvDialect dialect = CsvDialect.basic,
    RecordSetHeader? header,
    FieldParsers? parsers,
  }) {
    final parser = _CsvDecoderRun(
      source,
      dialect: dialect,
      header: header,
      parsers: parsers,
    );
    return parser._parse(source);
  }

  RecordSet _parse(String source) {
    if (used) {
      throw StateError('_CsvParserRun can only be used once');
    }

    used = true;

    // Handle being passed an empty source
    if (source.isEmpty) {
      if (dialect.ignoreEmptyLines) {
        return RecordSet(header: header, parsers: parsers);
      }
      return RecordSet(header: header, parsers: parsers)..newRecord(['']);
    }

    while (!atTheEnd) {
      c = advance();

      if (column == 1 && dialect.ignoredLines.contains(line)) {
        consumeUntilEol();
        continue;
      }

      if (dialect.hasQuotes && handleQuote()) continue;

      if (dialect.hasComments && handleComment()) continue;

      if (dialect.hasBookends && handleOpeningBookend()) continue;

      if (dialect.hasBookends && handleClosingBookend()) continue;

      if (handleDelimiter()) continue;

      if (handleEndOfLine()) continue;

      currentValue.write(c);
    }

    if (dialect.hasQuotes && inQuotedString) {
      throw CsvException('Unterminated quote', line: line, column: column);
    }

    // The file might not have an ending line break so we
    // need to clean up the final row
    if (currentValue.isNotEmpty) {
      addField();
      addRecord();
    }

    if (currentFields.isNotEmpty) {
      addRecord();
    }

    return recordSet;
  }

  /// Advance to the next character in the source.
  String advance() {
    column++;
    return source.characters.elementAt(currentPos++);
  }

  bool get atTheEnd => currentPos >= sourceLength;

  /// Peek at the next character in the source without consuming it.
  String? peek({int n = 1}) =>
      atTheEnd ? null : source.characters.elementAtOrNull(currentPos + n - 1);

  void nextLine() {
    line++;
    column = 0;
  }

  void addField() {
    final s = currentValue.toString();

    currentFields.add(dialect.trimSurroundingWhitespace ? s.trim() : s);
    currentValue.clear();
  }

  void addRecord() {
    if (dialect.hasHeaderRow && recordSet.isEmpty && header == null) {
      // If a header has been provided the header row is ignored
      // so we only need to check if no header was provided
      header = RecordSetHeader.fromStrings(currentFields);
      recordSet = RecordSet(header: header, parsers: parsers);
    } else {
      recordSet.newRecord(currentFields);
    }

    currentFields.clear();
  }

  // Dart's `Characters` class treats LF and CRLF as one and the same
  bool handleEndOfLine() {
    if (c.isLineFeed || c.isCrLf) {
      if (dialect.ignoreEmptyLines &&
          currentFields.isEmpty &&
          currentValue.toString().trim().isEmpty) {
        // There was nothing in the current line
        currentValue.clear();
        currentFields.clear();
        nextLine();
        return true;
      } else {
        addField();
        addRecord();
        nextLine();
        return true;
      }
    }
    return false;
  }

  void consumeUntilEol() {
    while (!atTheEnd) {
      c = advance();

      if (c.isEol) {
        nextLine();
        break;
      }
    }
  }

  void ignoreRestOfTheLine() {
    while (!atTheEnd) {
      if (c.isEol) {
        break;
      }
      c = advance();
    }
    nextLine();
  }

  bool handleComment() {
    if (column == 1 &&
        dialect.hasLineComments &&
        c == dialect.lineCommentMarker.characters.first) {
      final prefix = dialect.lineCommentMarker;
      if (prefix.characters.length > 1) {
        for (int i = 1; i < prefix.characters.length; i++) {
          if (peek(n: i) != prefix.characters.elementAt(i)) {
            return false;
          }
        }
      }
      ignoreRestOfTheLine();
      return true;
    }
    if (dialect.hasInLineComments &&
        c == dialect.inlineCommentMarker.characters.first) {
      final prefix = dialect.inlineCommentMarker;
      if (prefix.characters.length > 1) {
        for (int i = 1; i < prefix.characters.length; i++) {
          if (peek(n: i) != prefix.characters.elementAt(i)) {
            return false;
          }
        }
      }
      addField();
      addRecord();
      ignoreRestOfTheLine();
      return true;
    }
    return false;
  }

  bool handleOpeningBookend() {
    if (column == 1 && dialect.hasBookends) {
      // We expect that the first character is the bookend character
      if (c != dialect.bookendChar) {
        throw CsvException(
          'Expected ${dialect.bookendChar}',
          line: line,
          column: column,
        );
      }
      return true;
    }
    return false;
  }

  bool handleClosingBookend() {
    if (!dialect.hasBookends) return false;
    // Determine if the next character is EOL or the end of the [source]
    if (peek()?.isEol ?? false || atTheEnd) {
      // We are at the last character of the line
      if (dialect.bookendChar.isNotEmpty && c != dialect.bookendChar) {
        // The bookend is missing at the end of the record
        throw CsvException(
          'Expected ${dialect.bookendChar}',
          line: line,
          column: column,
        );
      }
      addField();
      addRecord();
      if (peek()?.isEol ?? false) advance();
      return true;
    }
    return false;
  }

  bool handleDelimiter() {
    if (c == dialect.delimiter) {
      addField();
      if (atTheEnd) {
        // Handle special case where the last field is empty
        currentValue.write('');
        addField();
      }
      return true;
    }
    return false;
  }

  bool handleQuote() {
    if (!dialect.hasQuotes) return false;

    void consumeUntilDelimiterOrBookendOrEol() {
      final stop = [dialect.delimiter, dialect.bookendChar];
      while (!atTheEnd) {
        c = advance();
        if (stop.contains(c)) {
          break;
        }
        if (c.isEol) {
          addRecord();
          nextLine();
          break;
        }
        if (c.isNotWhitespace) {
          throw CsvException(
            'Non-whitespace characters after a quote but before the delimiter',
            line: line,
            column: column,
          );
        }
      }
    }

    if (!inQuotedString && c == dialect.quoteChar) {
      // There may be whitespace before the quote starts
      // but if there's something else that's an error
      if (currentValue.isNotEmpty && currentValue.toString().isNotWhitespace) {
        throw CsvException(
          'Non-whitespace characters before the quote',
          line: line,
          column: column,
        );
      }
      inQuotedString = true;
      currentValue.clear();
      return true;
    }

    if (inQuotedString) {
      if (c.isEol && !dialect.multiLineRecords) {
        // There's an EOL character but multiline is not supported
        throw CsvException(
          'Newline in quoted string but multiline is disabled',
          line: line,
          column: column,
        );
      } else if (c == dialect.quoteChar && (peek() == dialect.quoteChar)) {
        // This is an escaped quote, e.g. `""`
        advance();
        currentValue.write(c);
        return true;
      } else if (c == dialect.quoteChar) {
        // This is the end of the quoted string
        inQuotedString = false;
        addField();
        consumeUntilDelimiterOrBookendOrEol();
        return true;
      } else {
        // This is content in the quoted string
        currentValue.write(c);
        return true;
      }
    }

    return false;
  }
}
