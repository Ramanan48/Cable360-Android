import 'dart:math' as math;

/// Preliminary Excel-derived engine. Ampacity is illustrative only.
enum Conductor { copper, aluminium }
enum LoadBasis { mechanicalOutput, electricalInput }
enum NeutralMode { withNeutral, threeWire }
enum PeProtection { protected, unprotected }

class CableInput {
  const CableInput({
    this.phases = 3,
    this.loadKw = 75,
    this.voltage = 415,
    this.distanceM = 100,
    this.powerFactor = .85,
    this.efficiency = .95,
    this.derating = .8,
    this.conductor = Conductor.copper,
    this.voltageDropLimit = .03,
    this.manualSize = 0,
    this.loadBasis = LoadBasis.mechanicalOutput,
    this.neutralMode = NeutralMode.withNeutral,
    this.peProtection = PeProtection.protected,
  });
  final int phases;
  final double loadKw, voltage, distanceM, powerFactor, efficiency;
  final double derating, voltageDropLimit, manualSize;
  final Conductor conductor;
  final LoadBasis loadBasis;
  final NeutralMode neutralMode;
  final PeProtection peProtection;
}

class CableOption {
  const CableOption(this.size, this.capacityA, this.dropVolts,
      this.dropFraction, this.lossKw, this.passes);
  final double size, capacityA, dropVolts, dropFraction, lossKw;
  final bool passes;
}

class CableResult {
  const CableResult({
    required this.loadCurrentA,
    required this.selected,
    required this.options,
    required this.neutralSize,
    required this.peSize,
    required this.autoSelected,
  });
  final double loadCurrentA;
  final CableOption? selected;
  final List<CableOption> options;
  final double? neutralSize, peSize;
  final bool autoSelected;
  bool get passes => selected?.passes == true;
}

class CableEngine {
  static const List<double> sizes = [
    1.5, 2.5, 4, 6, 10, 16, 25, 35, 50, 70,
    95, 120, 150, 185, 240, 300, 400, 500, 630
  ];
  static const List<double> copperAmpacity = [
    18, 24, 32, 41, 57, 76, 96, 119, 144, 184,
    223, 259, 299, 341, 403, 464, 546, 620, 710
  ];
  static const double aluminiumMultiplier = .78;
  static const double copperResistanceFactor = 22.3;
  static const double aluminiumResistanceFactor = 36.6;
  static const double reactanceOhmPerKm = .08;

  static String? validate(CableInput x) {
    if (x.phases != 1 && x.phases != 3) {
      return 'Supply must be single-phase or three-phase.';
    }
    final numbers = [x.loadKw, x.voltage, x.distanceM, x.powerFactor,
      x.efficiency, x.derating, x.voltageDropLimit, x.manualSize];
    if (!numbers.every((n) => n.isFinite)) {
      return 'Enter valid numeric values in all input fields.';
    }
    if (x.loadKw <= 0 || x.voltage <= 0 || x.distanceM < 0) {
      return 'Load and voltage must be positive, distance nonnegative.';
    }
    if ([x.powerFactor, x.efficiency, x.derating, x.voltageDropLimit]
        .any((n) => n <= 0 || n > 1)) {
      return 'PF, efficiency, derating and drop limit must be in (0, 1].';
    }
    if (x.manualSize != 0 && !sizes.contains(x.manualSize)) {
      return 'Manual cable size is not a valid listed size.';
    }
    return null;
  }

  static double? standardAtLeast(double minimum) {
    for (final s in sizes) {
      if (s >= minimum - 1e-9) return s;
    }
    return null;
  }

  static CableResult calculate(CableInput x) {
    final problem = validate(x);
    if (problem != null) throw ArgumentError(problem);
    final powerInput = x.loadBasis == LoadBasis.mechanicalOutput
        ? x.loadKw / x.efficiency : x.loadKw;
    final current = 1000 * powerInput /
        ((x.phases == 3 ? math.sqrt(3) : 1) *
            x.voltage * x.powerFactor);
    final sinPhi = math.sqrt(math.max(0, 1 - x.powerFactor * x.powerFactor));
    final options = <CableOption>[];

    for (var i = 0; i < sizes.length; i++) {
      final s = sizes[i];
      final r = (x.conductor == Conductor.copper
          ? copperResistanceFactor : aluminiumResistanceFactor) / s;
      final double capacity = copperAmpacity[i] *
          (x.conductor == Conductor.copper ? 1.0 : aluminiumMultiplier) *
          x.derating;
      final double drop = (x.phases == 3 ? math.sqrt(3) : 2.0) *
          current * x.distanceM / 1000 *
          (r * x.powerFactor + reactanceOhmPerKm * sinPhi);
      final dropFraction = drop / x.voltage;
      final loss = (x.phases == 3 ? 3 : 2) *
          current * current * r * x.distanceM / 1000000;
      final passes = capacity >= current &&
          dropFraction <= x.voltageDropLimit;
      options.add(CableOption(s, capacity, drop, dropFraction, loss, passes));
    }

    CableOption? selected;
    if (x.manualSize > 0) {
      selected = options.firstWhere((o) => o.size == x.manualSize);
    } else {
      for (final option in options) {
        if (option.passes) {
          selected = option;
          break;
        }
      }
    }

    double? neutralSize, peSize;
    if (selected != null) {
      final s = selected.size;
      neutralSize = x.phases == 1 || x.neutralMode == NeutralMode.withNeutral
          ? s : 0;
      final peFromPhase = s <= 16 ? s : s <= 35 ? 16 : s / 2;
      final mechanicalMin = x.conductor == Conductor.aluminium ? 16 :
          x.peProtection == PeProtection.protected ? 2.5 : 4;
      peSize = standardAtLeast(math.max(peFromPhase, mechanicalMin).toDouble());
    }
    return CableResult(
      loadCurrentA: current, selected: selected, options: options,
      neutralSize: neutralSize, peSize: peSize,
      autoSelected: x.manualSize == 0,
    );
  }
}
