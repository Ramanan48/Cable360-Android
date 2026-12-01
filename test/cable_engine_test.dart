import 'package:flutter_test/flutter_test.dart';
import 'package:cable360/core/cable_engine.dart';

void main() {
  test('Default Excel example: 70 Cu, 70 N, 35 PE', () {
    final r = CableEngine.calculate(const CableInput());
    expect(r.loadCurrentA, closeTo(129.21, .03));
    expect(r.selected?.size, 70);
    expect(r.selected?.capacityA, closeTo(147.2, .001));
    expect(r.neutralSize, 70);
    expect(r.peSize, 35);
    expect(r.passes, isTrue);
  });
  test('Single-phase current and full-size neutral', () {
    final r = CableEngine.calculate(const CableInput(
      phases: 1, loadKw: 1, loadBasis: LoadBasis.electricalInput,
      voltage: 230, powerFactor: 1, efficiency: 1, distanceM: 1,
    ));
    expect(r.loadCurrentA, closeTo(1000 / 230, .001));
    expect(r.neutralSize, r.selected?.size);
  });
  test('Three-wire option omits neutral', () {
    final r = CableEngine.calculate(
      const CableInput(neutralMode: NeutralMode.threeWire));
    expect(r.neutralSize, 0);
    expect(r.peSize, 35);
  });
  test('PE standard-size rounding', () {
    expect(CableEngine.standardAtLeast(95 / 2), 50);
    expect(CableEngine.standardAtLeast(120 / 2), 70);
  });
  test('Manual undersized cable is FAIL', () {
    final r = CableEngine.calculate(const CableInput(manualSize: 16));
    expect(r.selected?.size, 16);
    expect(r.passes, isFalse);
  });
  test('Invalid inputs are rejected', () {
    expect(CableEngine.validate(const CableInput(voltage: 0)), isNotNull);
    expect(CableEngine.validate(const CableInput(powerFactor: 1.2)), isNotNull);
    expect(CableEngine.validate(const CableInput(distanceM: -1)), isNotNull);
    expect(CableEngine.validate(const CableInput(manualSize: 11)), isNotNull);
  });
  test('No suitable single cable is explicit', () {
    final r = CableEngine.calculate(const CableInput(loadKw: 5000));
    expect(r.selected, isNull);
    expect(r.peSize, isNull);
  });
}
