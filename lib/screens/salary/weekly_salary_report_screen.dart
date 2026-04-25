import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../models/salary_model.dart';
import '../../models/worker_model.dart';
import '../../providers/production_provider.dart';
import '../../providers/worker_provider.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/ui_components.dart';
import '../../services/pdf_service.dart';

class WeeklySalaryReportScreen extends StatefulWidget {
  const WeeklySalaryReportScreen({super.key});

  @override
  State<WeeklySalaryReportScreen> createState() => _WeeklySalaryReportScreenState();
}

class _WeeklySalaryReportScreenState extends State<WeeklySalaryReportScreen> {
  int _selectedYear = DateTime.now().year;
  late int _selectedWeekNum;
  List<WorkerModel> _allWorkers = [];
  Set<String> _selectedWorkerIds = {};
  
  // Local state for editable fields
  Map<String, double> _advances = {};
  Map<String, double> _bonuses = {};
  
  Map<String, Map<String, dynamic>> _calculationCache = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final weeks = AppDateUtils.getWeeksForYear(_selectedYear);
    // Default to current week
    _selectedWeekNum = AppDateUtils.getWeekNumber(DateTime.now());
    
    // Ensure the week number is valid for the list
    if (_selectedWeekNum > weeks.length) _selectedWeekNum = weeks.length;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final wp = context.read<WorkerProvider>();
    final pp = context.read<ProductionProvider>();
    
    await wp.loadProcesses();
    // Assuming workers are already loaded or load them here
    _allWorkers = wp.workers;
    _selectedWorkerIds = _allWorkers.map((w) => w.id).toSet();
    
    await _calculateAll();
    setState(() => _isLoading = false);
  }

  Future<void> _calculateAll() async {
    final pp = context.read<ProductionProvider>();
    final wp = context.read<WorkerProvider>();
    
    final weeks = AppDateUtils.getWeeksForYear(_selectedYear);
    final selectedWeekData = weeks.firstWhere((w) => w['week'] == _selectedWeekNum);

    Map<String, Map<String, dynamic>> freshCache = {};
    
    for (var worker in _allWorkers) {
      final data = await pp.calculateWeeklySalaryForWorker(
        worker.id, 
        selectedWeekData['start'], 
        selectedWeekData['end']
      );
      
      double gross = 0;
      List<SalaryWorkItem> workItems = [];
      
      final Map<String, int> processQty = data['processQty'];
      processQty.forEach((name, qty) {
        // Find rate by name or ID
        final process = wp.processes.where((p) => p.name == name).firstOrNull;
        double rate = process?.rate ?? 0;
        gross += rate * qty;
        
        workItems.add(SalaryWorkItem(
          processId: process?.id ?? '',
          processName: name,
          rate: rate,
          pieces: qty,
        ));
      });
      
      freshCache[worker.id] = {
        ...data,
        'gross': gross,
        'workItems': workItems,
      };
    }
    
    setState(() {
      _calculationCache = freshCache;
    });
  }

  void _saveReports() {
    final pp = context.read<ProductionProvider>();
    int count = 0;
    
    for (var id in _selectedWorkerIds) {
      final calc = _calculationCache[id];
      if (calc == null || calc['totalPieces'] == 0) continue;
      
      final worker = _allWorkers.firstWhere((w) => w.id == id);
      final gross = calc['gross'] as double;
      final advance = _advances[id] ?? 0;
      final bonus = _bonuses[id] ?? 0;
      final total = gross + bonus - advance;

      final weeks = AppDateUtils.getWeeksForYear(_selectedYear);
      final selectedWeekData = weeks.firstWhere((w) => w['week'] == _selectedWeekNum);

      final salary = SalaryModel(
        id: '', // provider will assign doc ID
        workerId: worker.id,
        workerName: worker.name,
        month: selectedWeekData['start'].month,
        year: _selectedYear,
        weekNumber: _selectedWeekNum,
        weekStartDate: selectedWeekData['start'],
        weekEndDate: selectedWeekData['end'],
        type: 'piece_rate',
        workItems: calc['workItems'],
        totalSalary: total,
        paidAmount: total, // Assuming we pay full net
        createdAt: DateTime.now(),
      );
      
      pp.addSalary(salary);
      count++;
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved $count salary records!'))
    );
  }

  @override
  Widget build(BuildContext context) {
    final weeks = AppDateUtils.getWeeksForYear(_selectedYear);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Salary Report', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () {
              List<Map<String, dynamic>> reportData = [];
              for (var id in _selectedWorkerIds) {
                final calc = _calculationCache[id] ?? {'totalPieces': 0, 'gross': 0.0};
                final worker = _allWorkers.firstWhere((w) => w.id == id);
                final pieces = calc['totalPieces'] as int;
                if (pieces == 0) continue;
                
                final gross = calc['gross'] as double;
                final advance = _advances[id] ?? 0;
                
                reportData.add({
                  'workerName': worker.name,
                  'pieces': pieces,
                  'gross': gross,
                  'advance': advance,
                  'net': gross - advance,
                });
              }
              
              if (reportData.isEmpty) {
                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No data to export!')));
                 return;
              }

              PdfService.generateWeeklySalaryReport(
                context: context,
                weekLabel: weeks.firstWhere((w) => w['week'] == _selectedWeekNum)['label'],
                data: reportData,
              );
            },
          ),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              // Filters
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<int>(
                        value: _selectedYear,
                        decoration: const InputDecoration(labelText: 'Year'),
                        items: [DateTime.now().year, DateTime.now().year - 1]
                            .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _selectedYear = v);
                            _calculateAll();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 5,
                      child: DropdownButtonFormField<int>(
                        value: _selectedWeekNum,
                        decoration: const InputDecoration(labelText: 'Select Week'),
                        items: weeks.map((w) => DropdownMenuItem<int>(
                          value: w['week'] as int, 
                          child: Text(w['label'], style: const TextStyle(fontSize: 13))
                        )).toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _selectedWeekNum = v);
                            _calculateAll();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              
              // Worker Selection Chips
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    FilterChip(
                      label: const Text('Select All'),
                      selected: _selectedWorkerIds.length == _allWorkers.length,
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _selectedWorkerIds = _allWorkers.map((w) => w.id).toSet();
                          } else {
                            _selectedWorkerIds.clear();
                          }
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                    ..._allWorkers.map((w) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(w.name),
                        selected: _selectedWorkerIds.contains(w.id),
                        onSelected: (val) {
                          setState(() {
                            if (val) _selectedWorkerIds.add(w.id);
                            else _selectedWorkerIds.remove(w.id);
                          });
                        },
                      ),
                    )),
                  ],
                ),
              ),
              
              const SizedBox(height: 10),
              
              // Table Header
              Container(
                color: Colors.grey[200],
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                child: Row(
                  children: const [
                    Expanded(flex: 3, child: Text('Worker', style: TextStyle(fontWeight: FontWeight.bold))),
                    Expanded(flex: 2, child: Text('Pieces', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                    Expanded(flex: 2, child: Text('Gross', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                    Expanded(flex: 2, child: Text('Adv/Ded', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                    Expanded(flex: 2, child: Text('Net Pay', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                  ],
                ),
              ),
              
              // Table Body
              Expanded(
                child: ListView.separated(
                  itemCount: _selectedWorkerIds.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final id = _selectedWorkerIds.elementAt(index);
                    final worker = _allWorkers.firstWhere((w) => w.id == id);
                    final calc = _calculationCache[id] ?? {'totalPieces': 0, 'gross': 0.0};
                    final pieces = calc['totalPieces'] as int;
                    final gross = calc['gross'] as double;
                    final advance = _advances[id] ?? 0;
                    final net = gross - advance;
                    
                    if (pieces == 0) return const SizedBox.shrink();

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(flex: 3, child: Text(worker.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                          Expanded(flex: 2, child: Text('$pieces', textAlign: TextAlign.center)),
                          Expanded(flex: 2, child: Text('₹${gross.toStringAsFixed(0)}', textAlign: TextAlign.right)),
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: TextField(
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.right,
                                decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 8)),
                                onChanged: (v) {
                                  setState(() {
                                    _advances[id] = double.tryParse(v) ?? 0;
                                  });
                                },
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2, 
                            child: Text(
                              '₹${net.toStringAsFixed(0)}', 
                              textAlign: TextAlign.right, 
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)
                            )
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              // Bottom Action
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, -2))]
                ),
                child: ElevatedButton.icon(
                  onPressed: _saveReports,
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Finalize & Save for Selection'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
    );
  }
}
