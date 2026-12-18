import 'package:flutter/foundation.dart';

import '../logic/date_calculator.dart';
import '../models/date_span.dart';

/// Returns the current local date and time. Injected so tests can freeze it.
typedef Clock = DateTime Function();

/// In-memory state for the Age mode. Nothing is persisted.
class AgeController extends ChangeNotifier {
  AgeController({Clock? clock}) : clock = clock ?? DateTime.now;

  final Clock clock;

  /// Earliest selectable birth date.
  static final DateTime minDate = DateTime.utc(1900);

  /// Latest selectable "age at" date.
  static final DateTime maxAgeAtDate = DateTime.utc(2200, 12, 31);

  DateTime? _birthDate;
  DateTime? _ageAtOverride;

  /// Today's date (no time) according to [clock].
  DateTime get today => dateOnly(clock());

  DateTime? get birthDate => _birthDate;

  bool get hasBirthDate => _birthDate != null;

  /// The date the age is calculated for. Defaults to today.
  DateTime get ageAt => _ageAtOverride ?? today;

  bool get isAgeAtToday => _ageAtOverride == null || _ageAtOverride == today;

  void setBirthDate(DateTime date) {
    var d = dateOnly(date);
    if (d.isAfter(today)) d = today; // future birth dates are not allowed
    if (d.isBefore(minDate)) d = minDate;
    _birthDate = d;
    // Keep the "age at" date valid: it can never be before the birth date.
    final override = _ageAtOverride;
    if (override != null && override.isBefore(d)) _ageAtOverride = null;
    notifyListeners();
  }

  void setAgeAt(DateTime date) {
    final d = dateOnly(date);
    _ageAtOverride = d == today ? null : d;
    notifyListeners();
  }

  void reset() {
    _birthDate = null;
    _ageAtOverride = null;
    notifyListeners();
  }

  /// Exact age on [ageAt], or null if no birth date is set.
  DateSpan? get age {
    final birth = _birthDate;
    if (birth == null) return null;
    return ageOn(birth, ageAt);
  }

  ZodiacSign? get zodiac {
    final birth = _birthDate;
    return birth == null ? null : zodiacSignFor(birth);
  }
}
