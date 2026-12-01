import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/cable_engine.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final fields = <String, TextEditingController>{
    'Load (kW)': TextEditingController(text: '75'),
    'Voltage (V)': TextEditingController(text: '415'),
    'Distance one-way (m)': TextEditingController(text: '100'),
    'Power factor': TextEditingController(text: '0.85'),
    'Efficiency': TextEditingController(text: '0.95'),
    'Derating factor': TextEditingController(text: '0.80'),
    'Voltage drop limit (%)': TextEditingController(text: '3'),
  };
  int phases = 3;
  Conductor conductor = Conductor.copper;
  LoadBasis loadBasis = LoadBasis.mechanicalOutput;
  NeutralMode neutralMode = NeutralMode.withNeutral;
  PeProtection peProtection = PeProtection.protected;
  double manualSize = 0;
  int tab = 0;
  CableResult? result;
  CableInput? lastInput;
  String? error;
  List<String> history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _calculate(save: false);
  }

  @override
  void dispose() {
    for (final controller in fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => history = p.getStringList('history') ?? []);
  }

  double number(String key) =>
      double.tryParse(fields[key]!.text.trim()) ?? double.nan;

  CableInput inputs() => CableInput(
    phases: phases,
    loadKw: number('Load (kW)'),
    voltage: number('Voltage (V)'),
    distanceM: number('Distance one-way (m)'),
    powerFactor: number('Power factor'),
    efficiency: number('Efficiency'),
    derating: number('Derating factor'),
    voltageDropLimit: number('Voltage drop limit (%)') / 100,
    conductor: conductor,
    loadBasis: loadBasis,
    neutralMode: neutralMode,
    peProtection: peProtection,
    manualSize: manualSize,
  );

  Future<void> _calculate({bool save = true}) async {
    final input = inputs();
    final problem = CableEngine.validate(input);
    if (problem != null) {
      setState(() { error = problem; result = null; lastInput = null; });
      return;
    }
    final r = CableEngine.calculate(input);
    setState(() { error = null; result = r; lastInput = input; });
    if (save) {
      final record = jsonEncode({
        'date': DateTime.now().toIso8601String(),
        'load': input.loadKw,
        'phase': input.phases,
        'conductor': input.conductor.name,
        'size': r.selected?.size,
        'neutral': r.neutralSize,
        'pe': r.peSize,
        'status': r.selected == null ? 'NO SIZE' : r.passes ? 'PASS' : 'FAIL',
      });
      history = [record, ...history].take(30).toList();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('history', history);
      if (mounted) setState(() {});
    }
  }

  String fmt(double? v, [int d = 2]) =>
      v == null ? '—' : v.toStringAsFixed(d);

  Future<void> exportPdf() async {
    final r = result;
    final x = lastInput;
    if (r == null || x == null) return;
    final s = r.selected;
    final pdf = pw.Document();
    pdf.addPage(pw.MultiPage(pageFormat: PdfPageFormat.a4,
      build: (context) => [
        pw.Text('Cable360 | Preliminary Cable Sizing Report',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Text('Designed & Developed by R. Ramanan M.E., Ph.D.,'),
        pw.Divider(),
        pw.Text('Supply: ${x.phases}-phase | Load: ${x.loadKw} kW | Voltage: ${x.voltage} V'),
        pw.Text('Distance: ${x.distanceM} m | PF: ${x.powerFactor} | Efficiency: ${x.efficiency}'),
        pw.Text('Conductor: ${x.conductor.name} | Derating: ${x.derating}'),
        pw.Text('Voltage drop limit: ${(x.voltageDropLimit * 100).toStringAsFixed(2)}%'),
        pw.SizedBox(height: 12),
        pw.Text('Load current: ${fmt(r.loadCurrentA)} A'),
        pw.Text('Phase: ${s == null ? "No qualifying single cable" : "${fmt(s.size, 1)} mm2"}'),
        pw.Text('Neutral: ${fmt(r.neutralSize, 1)} mm2'),
        pw.Text('Protective earth (PE): ${fmt(r.peSize, 1)} mm2'),
        pw.Text('Derated ampacity: ${fmt(s?.capacityA)} A'),
        pw.Text('Voltage drop: ${fmt(s?.dropVolts)} V (${fmt(s == null ? null : s.dropFraction * 100)}%)'),
        pw.Text('Cable loss: ${fmt(s?.lossKw, 3)} kW'),
        pw.Text('Preliminary screening: ${s == null ? "NO SIZE" : r.passes ? "PASS" : "FAIL"}'),
        pw.SizedBox(height: 16),
        pw.Text('WARNING: Illustrative current-carrying capacity only. Not approved for construction. Verify manufacturer data, installation method, PE fault withstand, neutral harmonics and protection coordination.',
          style: const pw.TextStyle(fontSize: 9)),
      ]));
    await Printing.layoutPdf(onLayout: (_) async => pdf.save());
  }

  Widget entry(String key) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: fields[key],
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      decoration: InputDecoration(labelText: key, border: const OutlineInputBorder(), isDense: true),
    ),
  );

  Widget choice<T>(String title, T current, List<T> choices,
      String Function(T) display, ValueChanged<T?> change) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<T>(
        initialValue: current,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: title, border: const OutlineInputBorder(), isDense: true),
        items: choices.map((v) => DropdownMenuItem<T>(
          value: v, child: Text(display(v)))).toList(),
        onChanged: change,
      ),
    );

  Widget stat(String name, String val, {Color? color}) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 5),
        Text(val, style: TextStyle(
          fontSize: 19, fontWeight: FontWeight.bold, color: color)),
      ]),
    ),
  );

  Widget calculator() {
    final r = result;
    final s = r?.selected;
    return ListView(padding: const EdgeInsets.all(12), children: [
      Card(child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('INPUT PARAMETERS', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          choice<int>('Supply', phases, [1, 3], (v) => '$v-phase',
            (v) => setState(() => phases = v!)),
          ...fields.keys.map(entry),
          choice<Conductor>('Conductor', conductor, Conductor.values,
            (v) => v == Conductor.copper ? 'Copper' : 'Aluminium',
            (v) => setState(() => conductor = v!)),
          choice<LoadBasis>('Load basis', loadBasis, LoadBasis.values,
            (v) => v == LoadBasis.mechanicalOutput ? 'Mechanical output' : 'Electrical input',
            (v) => setState(() => loadBasis = v!)),
          choice<NeutralMode>('Neutral', neutralMode, NeutralMode.values,
            (v) => v == NeutralMode.withNeutral ? 'With neutral' : '3-wire (no neutral)',
            (v) => setState(() => neutralMode = v!)),
          choice<PeProtection>('PE protection', peProtection, PeProtection.values,
            (v) => v == PeProtection.protected ? 'Protected' : 'Unprotected',
            (v) => setState(() => peProtection = v!)),
          choice<double>('Phase cable override', manualSize,
            [0, ...CableEngine.sizes],
            (v) => v == 0 ? 'Automatic' : '${v.toStringAsFixed(1)} mm²',
            (v) => setState(() => manualSize = v!)),
          FilledButton.icon(
            onPressed: () => _calculate(),
            icon: const Icon(Icons.calculate),
            label: const Text('Calculate cable size'),
          ),
        ]),
      )),
      if (error != null)
        Card(color: Theme.of(context).colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(14), child: Text(error!))),
      if (r != null) ...[
        const SizedBox(height: 8),
        stat('Recommended phase cable',
          s == null ? 'NO SUITABLE SINGLE CABLE'
            : '${fmt(s.size, 1)} mm² ${lastInput?.conductor == Conductor.copper ? "Cu" : "Al"}',
          color: s == null ? Colors.red : Colors.blue),
        Row(children: [
          Expanded(child: stat('Neutral conductor',
            r.neutralSize == null ? '—' : r.neutralSize == 0
              ? 'Not required' : '${fmt(r.neutralSize, 1)} mm²')),
          Expanded(child: stat('Earth conductor (PE)',
            r.peSize == null ? 'Not sized' : '${fmt(r.peSize, 1)} mm²')),
        ]),
        Row(children: [
          Expanded(child: stat('Load current', '${fmt(r.loadCurrentA)} A')),
          Expanded(child: stat('Derated capacity', '${fmt(s?.capacityA)} A')),
        ]),
        Row(children: [
          Expanded(child: stat('Voltage drop',
            '${fmt(s == null ? null : s.dropFraction * 100)}%')),
          Expanded(child: stat('Power loss', '${fmt(s?.lossKw, 3)} kW')),
        ]),
        stat('Preliminary screening',
          s == null ? 'NO SIZE' : r.passes ? 'PASS' : 'FAIL',
          color: r.passes ? Colors.green : Colors.red),
        const Card(child: Padding(
          padding: EdgeInsets.all(12),
          child: Text('PRELIMINARY ONLY: Current capacity is illustrative. PE fault withstand, breaker coordination and neutral harmonic loads are NOT verified. Parallel runs are not calculated.'),
        )),
        OutlinedButton.icon(
          onPressed: exportPdf, icon: const Icon(Icons.picture_as_pdf),
          label: const Text('Export A4 PDF / Share'),
        ),
        const SizedBox(height: 10),
        Text('Cable size comparison',
          style: Theme.of(context).textTheme.titleMedium),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(columns: const [
            DataColumn(label: Text('Size mm²')),
            DataColumn(label: Text('A derated')),
            DataColumn(label: Text('Drop %')),
            DataColumn(label: Text('Status')),
          ], rows: r.options.map((o) => DataRow(cells: [
            DataCell(Text(fmt(o.size, 1))),
            DataCell(Text(fmt(o.capacityA))),
            DataCell(Text(fmt(o.dropFraction * 100))),
            DataCell(Text(o.passes ? 'PASS' : 'FAIL')),
          ])).toList()),
        ),
      ],
    ]);
  }

  Widget reference() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('Illustrative cable ampacity, not a certified manufacturer or IEC installation table.'),
      SingleChildScrollView(scrollDirection: Axis.horizontal,
        child: DataTable(columns: const [
          DataColumn(label: Text('Size mm²')),
          DataColumn(label: Text('Copper A')),
          DataColumn(label: Text('Aluminium A')),
        ], rows: List.generate(CableEngine.sizes.length, (i) => DataRow(cells: [
          DataCell(Text('${CableEngine.sizes[i]}')),
          DataCell(Text('${CableEngine.copperAmpacity[i]}')),
          DataCell(Text((CableEngine.copperAmpacity[i] *
            CableEngine.aluminiumMultiplier).toStringAsFixed(2))),
        ])))),
    ],
  );

  Widget historyPage() => ListView(children: [
    ListTile(
      title: const Text('Saved calculations (offline)'),
      trailing: TextButton(
        onPressed: () async {
          final p = await SharedPreferences.getInstance();
          await p.remove('history');
          if (mounted) setState(() => history = []);
        },
        child: const Text('Clear'),
      ),
    ),
    ...history.map((value) {
      final item = jsonDecode(value) as Map<String, dynamic>;
      return ListTile(
        leading: const Icon(Icons.history),
        title: Text('${item['load']} kW • ${item['size'] ?? "No size"} mm² • ${item['status']}'),
        subtitle: Text('${item['date']} | PE ${item['pe'] ?? "—"} | N ${item['neutral'] ?? "—"}'),
      );
    }),
  ]);

  Widget about() => const Padding(
    padding: EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Cable360', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      SizedBox(height: 6),
      Text('Complete Cable Engineering • Phase / Neutral / Earth'),
      SizedBox(height: 18),
      Text('Designed & Developed by', style: TextStyle(fontWeight: FontWeight.bold)),
      Text('R. Ramanan M.E., Ph.D.,', style: TextStyle(fontSize: 20)),
      SizedBox(height: 18),
      Text('Version 1.0.0 | Offline preliminary calculator'),
      SizedBox(height: 18),
      Text('Manufacturer ampacity, installation conditions, PE fault current, disconnection time and neutral harmonics need independent engineering verification.'),
    ]),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('⚡ Cable360')),
    body: IndexedStack(index: tab, children: [
      calculator(), reference(), historyPage(), about(),
    ]),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.calculate), label: 'Calculator'),
        NavigationDestination(icon: Icon(Icons.table_chart), label: 'Cable Data'),
        NavigationDestination(icon: Icon(Icons.history), label: 'History'),
        NavigationDestination(icon: Icon(Icons.info_outline), label: 'About'),
      ],
    ),
  );
}
