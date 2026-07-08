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

/// A configurable CSV codec for Dart.
///
/// Decodes delimiter-separated text into a [RecordSet](https://pub.dev/documentation/betto_recordset/latest/betto_recordset/RecordSet-class.html)
/// and encodes a `RecordSet` back into delimiter-separated text. The
/// [CsvDialect] used for both directions is fully configurable, and an
/// [Rfc4180Dialect] is provided for [RFC 4180](https://www.rfc-editor.org/info/rfc4180)
/// compliant CSV.
///
/// Use the top-level [csv] codec, or the [csvDecode] and [csvEncode]
/// convenience functions, for one-off conversions:
///
/// ```dart
/// final recordSet = csvDecode('a,b,c\n1,2,3');
/// final source = csvEncode(recordSet);
/// ```
library;

export 'src/csv_base.dart';
