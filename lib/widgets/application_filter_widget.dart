import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ApplicationFilter {
  final int? year;
  final int? month;
  final int? day;
  final Set<String> statuses;

  ApplicationFilter({
    required this.year,
    required this.month,
    required this.day,
    required this.statuses,
  });

  ApplicationFilter copyWith({
    int? year,
    int? month,
    int? day,
    Set<String>? statuses,
  }) {
    return ApplicationFilter(
      year: year ?? this.year,
      month: month ?? this.month,
      day: day ?? this.day,
      statuses: statuses ?? this.statuses,
    );
  }
}

class ApplicationFilterWidget extends StatefulWidget {
  final ApplicationFilter initialFilter;
  final List<String> statusOptions;
  final void Function(ApplicationFilter) onFilterChanged;

  const ApplicationFilterWidget({
    super.key,
    required this.initialFilter,
    required this.statusOptions,
    required this.onFilterChanged,
  });

  @override
  State<ApplicationFilterWidget> createState() => _ApplicationFilterWidgetState();
}

class _ApplicationFilterWidgetState extends State<ApplicationFilterWidget> {
  late int? _selectedYear;
  late int? _selectedMonth;
  late int? _selectedDay;
  late Set<String> _selectedStatuses;

  @override
  void initState() {
    super.initState();
    _selectedYear = widget.initialFilter.year;
    _selectedMonth = widget.initialFilter.month;
    _selectedDay = widget.initialFilter.day;
    _selectedStatuses = Set<String>.from(widget.initialFilter.statuses);
  }

  void _emitFilterChanged() {
    widget.onFilterChanged(
      ApplicationFilter(
        year: _selectedYear,
        month: _selectedMonth,
        day: _selectedDay,
        statuses: _selectedStatuses,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final years = List<int>.generate(10, (i) => now.year - i);
    final months = List<int>.generate(12, (i) => i + 1);
    final days = (_selectedYear != null && _selectedMonth != null)
        ? List<int>.generate(DateTime(_selectedYear!, _selectedMonth! + 1, 0).day, (i) => i + 1)
        : <int>[];

    int yearValue = _selectedYear ?? -1;
    int monthValue = _selectedMonth ?? -1;
    int dayValue = _selectedDay ?? -1;

    bool statusFiltersEnabled = _selectedYear != null || _selectedMonth != null || _selectedDay != null;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Year heading and dropdown
            const Text(
              'Year',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 4),
            DropdownButtonFormField<int>(
              value: _selectedYear,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                hintText: 'Year',
              ),
              items: years.map((y) => DropdownMenuItem<int>(value: y, child: Text(y.toString()))).toList(),
              onChanged: (val) {
                setState(() {
                  _selectedYear = val;
                  if (_selectedYear == null) {
                    _selectedMonth = null;
                    _selectedDay = null;
                  }
                  _emitFilterChanged();
                });
              },
              validator: (val) => (val == null) ? 'Year is required' : null,
            ),
            const SizedBox(height: 8),
            // Month heading and dropdown
            const Text(
              'Month',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 4),
            DropdownButtonFormField<int>(
              value: _selectedMonth,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                hintText: 'Month',
              ),
              items: months.map((m) => DropdownMenuItem<int>(
                value: m,
                child: Text(DateFormat.MMMM().format(DateTime(2023, m))),
              )).toList(),
              onChanged: _selectedYear == null
                  ? null
                  : (val) {
                      setState(() {
                        _selectedMonth = val;
                        if (_selectedDay != null) {
                          final maxDay = DateTime(_selectedYear!, _selectedMonth! + 1, 0).day;
                          if (_selectedDay! > maxDay) _selectedDay = null;
                        }
                        _emitFilterChanged();
                      });
                    },
            ),
            const SizedBox(height: 8),
            // Date heading and dropdown
            const Text(
              'Date',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 4),
            DropdownButtonFormField<int>(
              value: _selectedDay,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                hintText: 'Date',
              ),
              items: days.map((d) => DropdownMenuItem<int>(value: d, child: Text(d.toString().padLeft(2, '0')))).toList(),
              onChanged: (_selectedYear == null || _selectedMonth == null)
                  ? null
                  : (val) {
                      setState(() {
                        _selectedDay = val;
                        _emitFilterChanged();
                      });
                    },
            ),
            const SizedBox(height: 16),
            const Text(
              'Status Filters:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            // Status filters
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: widget.statusOptions.map((option) {
                final isAll = option == 'All';
                return CheckboxListTile(
                  value: isAll
                      ? (_selectedStatuses.length == widget.statusOptions.length - 1
                          ? true
                          : _selectedStatuses.isEmpty
                              ? false
                              : null)
                      : _selectedStatuses.contains(option),
                  tristate: isAll,
                  dense: true,
                  title: Text(option, style: const TextStyle(fontSize: 14)),
                  onChanged: statusFiltersEnabled || isAll
                      ? (val) {
                          setState(() {
                            final realOptions = widget.statusOptions.where((o) => o != 'All').toSet();
                            if (isAll) {
                              if (val == true) {
                                _selectedStatuses = Set<String>.from(realOptions);
                              } else if (val == false) {
                                _selectedStatuses.clear();
                              }
                            } else {
                              if (val == true) {
                                _selectedStatuses.add(option);
                              } else {
                                _selectedStatuses.remove(option);
                              }
                            }
                            _selectedStatuses = _selectedStatuses.intersection(realOptions);
                            _emitFilterChanged();
                          });
                        }
                      : null,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
