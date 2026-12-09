const int defaultCycleLength = 28;
const int defaultPeriodLength = 5;
const int predictedCycles = 3;

enum FertilityLevel { none, fertile, peak }

enum CyclePhase { menstrual, follicular, ovulatory, luteal }

DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

DateTime addDays(DateTime d, int days) =>
    DateTime.utc(d.year, d.month, d.day + days);

DateTime nextPeriodStart(DateTime lastStart,
        {int cycleLength = defaultCycleLength}) =>
    addDays(lastStart, cycleLength);

DateTime ovulationDay(DateTime lastStart,
        {int cycleLength = defaultCycleLength}) =>
    addDays(lastStart, cycleLength - 14);

/// Pořadí dne v cyklu (0 = první den menstruace).
/// null = den před začátkem nebo dál než [predictedCycles] cykly dopředu.
int? cycleDayIndex(DateTime day, DateTime lastStart,
    {int cycleLength = defaultCycleLength}) {
  final diff = dateOnly(day).difference(dateOnly(lastStart)).inDays;
  if (diff < 0 || diff >= cycleLength * (predictedCycles + 1)) return null;
  return diff % cycleLength;
}

bool isFertileDay(DateTime day, DateTime lastStart,
    {int cycleLength = defaultCycleLength}) {
  final i = cycleDayIndex(day, lastStart, cycleLength: cycleLength);
  if (i == null) return false;
  final ovulation = cycleLength - 14;
  return i >= ovulation - 5 && i <= ovulation + 1;
}

bool isPeakFertileDay(DateTime day, DateTime lastStart,
    {int cycleLength = defaultCycleLength}) {
  final i = cycleDayIndex(day, lastStart, cycleLength: cycleLength);
  if (i == null) return false;
  final ovulation = cycleLength - 14;
  return i >= ovulation - 2 && i <= ovulation;
}

FertilityLevel fertilityLevel(DateTime day, DateTime lastStart,
    {int cycleLength = defaultCycleLength}) {
  if (isPeakFertileDay(day, lastStart, cycleLength: cycleLength)) {
    return FertilityLevel.peak;
  }
  if (isFertileDay(day, lastStart, cycleLength: cycleLength)) {
    return FertilityLevel.fertile;
  }
  return FertilityLevel.none;
}

String fertilityLabel(FertilityLevel level) => switch (level) {
      FertilityLevel.peak => 'Nejplodnější den – nejvyšší šance otěhotnět',
      FertilityLevel.fertile => 'Plodný den – otěhotnění je možné',
      FertilityLevel.none => '',
    };

CyclePhase? cyclePhase(DateTime day, DateTime lastStart, DateTime? periodEnd,
    {int cycleLength = defaultCycleLength}) {
  final i = cycleDayIndex(day, lastStart, cycleLength: cycleLength);
  if (i == null) return null;

  final periodLength = periodEnd == null
      ? defaultPeriodLength
      : dateOnly(periodEnd).difference(dateOnly(lastStart)).inDays + 1;
  final ovulation = cycleLength - 14;

  if (i < periodLength) return CyclePhase.menstrual;
  if (i >= ovulation - 1 && i <= ovulation + 1) return CyclePhase.ovulatory;
  if (i < ovulation - 1) return CyclePhase.follicular;
  return CyclePhase.luteal;
}

String phaseLabel(CyclePhase phase) => switch (phase) {
      CyclePhase.menstrual => 'Menstruační fáze',
      CyclePhase.follicular => 'Folikulární fáze',
      CyclePhase.ovulatory => 'Ovulační fáze',
      CyclePhase.luteal => 'Luteální fáze',
    };
    