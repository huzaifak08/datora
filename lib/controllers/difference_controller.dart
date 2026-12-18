import 'package:flutter/foundation.dart';

import '../logic/date_calculator.dart';
import 'age_controller.dart' show Clock;

/// In-memory state for the Date Difference mode. Nothing is persisted.
class DifferenceController extends ChangeNotifier {
  DifferenceController({Clock? clock}) : clock = clock ?? DateTime.now;

  final Clock clock;

  static final DateTime minDate = DateTime.utc(1900);
  static final DateTime maxDate = DateTime.utc(2200, 12, 31);

  DateTime? _start;
  DateTime? _end;
  bool _includeEndDate = false;

  DateTime get today => dateOnly(clock());

  DateTime? get start => _start;

  /// The end date. Defaults to today.
  DateTime get end => _end ?? today;

  bool get includeEndDate => _includeEndDate;

  bool get hasResult => _start != null;

  void setStart(DateTime date) {
    _start = dateOnly(date);
    notifyListeners();
  }

  void setEnd(DateTime date) {
    _end = dateOnly(date);
    notifyListeners();
  }

  void setIncludeEndDate(bool value) {
    if (value == _includeEndDate) return;
    _includeEndDate = value;
    notifyListeners();
  }

  /// Swaps start and end. If no start date is set yet, the end date moves to
  /// the start and the end goes back to today.
  void swap() {
    final oldStart = _start;
    _start = end;
    _end = oldStart;
    notifyListeners();
  }

  void reset() {
    _start = null;
    _end = null;
    _includeEndDate = false;
    notifyListeners();
  }

  DifferenceResult? get result {
    final s = _start;
    if (s == null) return null;
    return dateDifference(s, end, includeEndDate: _includeEndDate);
  }

  int? get workingDays {
    final s = _start;
    if (s == null) return null;
    return workingDaysBetween(s, end, includeEndDate: _includeEndDate);
  }
}
