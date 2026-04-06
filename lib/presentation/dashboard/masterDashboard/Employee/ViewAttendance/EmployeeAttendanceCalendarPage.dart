// File: attendance/EmployeeAttendanceCalendarPage.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class EmployeeAttendanceCalendarPage extends StatefulWidget {
  final int employeeId;
  final String employeeName;

  const EmployeeAttendanceCalendarPage({
    super.key,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  State<EmployeeAttendanceCalendarPage> createState() =>
      _EmployeeAttendanceCalendarPageState();
}

class _EmployeeAttendanceCalendarPageState
    extends State<EmployeeAttendanceCalendarPage> {
  // ✅ FIX for emulator
  static const String baseUrl = 'https://fictilecore.com';

  DateTime _currentMonth = DateTime.now();

  Map<String, dynamic> attendanceMap = {};

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAttendance();
  }

  // ---------------- LOAD ATTENDANCE ----------------
  Future<void> _loadAttendance() async {
    if (!mounted) return;

    setState(() => isLoading = true);

    final startDate = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final endDate = DateTime(
      _currentMonth.year,
      _currentMonth.month,
      DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month),
    );

    final url = '$baseUrl/api/attendance/employee/${widget.employeeId}'
        '?startDate=${DateFormat('yyyy-MM-dd').format(startDate)}'
        '&endDate=${DateFormat('yyyy-MM-dd').format(endDate)}';

    try {
      final response = await http.get(Uri.parse(url));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        attendanceMap.clear();

        for (var item in data) {
          final date = item['date'];
          attendanceMap[date] = item['details'];
        }
      } else {
        attendanceMap.clear();
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint(e.toString());
      attendanceMap.clear();
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.employeeName} Attendance'),
      ),
      body: Column(
        children: [
          _monthHeader(),
          _weekDaysHeader(),
          _legend(),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : _calendarGrid(),
          ),
        ],
      ),
    );
  }

  // ---------------- MONTH HEADER ----------------
  Widget _monthHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                _currentMonth =
                    DateTime(_currentMonth.year, _currentMonth.month - 1);
              });
              _loadAttendance();
            },
          ),
          Text(
            DateFormat('MMMM yyyy').format(_currentMonth),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                _currentMonth =
                    DateTime(_currentMonth.year, _currentMonth.month + 1);
              });
              _loadAttendance();
            },
          ),
        ],
      ),
    );
  }

  // ---------------- WEEK HEADER ----------------
  Widget _weekDaysHeader() {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Row(
      children: days
          .map(
            (d) => Expanded(
              child: Center(
                child: Text(
                  d,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  // ---------------- LEGEND ----------------
  Widget _legend() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _legendItem(Colors.green, "Full Day"),
          _legendItem(Colors.orange, "Partial"),
          _legendItem(Colors.red.shade300, "Absent"),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 12, height: 12, color: color),
        const SizedBox(width: 4),
        Text(text),
      ],
    );
  }

  // ---------------- CALENDAR GRID ----------------
  Widget _calendarGrid() {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final daysInMonth =
        DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);

    final startOffset = firstDay.weekday % 7;
    final totalCells = startOffset + daysInMonth;

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      ),
      itemCount: totalCells,
      itemBuilder: (_, index) {
        if (index < startOffset) return const SizedBox.shrink();

        final day = index - startOffset + 1;

        final date = DateTime(_currentMonth.year, _currentMonth.month, day);

        final dateKey = DateFormat('yyyy-MM-dd').format(date);
        final details = attendanceMap[dateKey];

        Color bgColor;

        if (details != null) {
          final totalHours = details['totalHours'];
          final checkIn = details['checkInTime'];

          if (totalHours != null && totalHours >= 6) {
            bgColor = Colors.green;
          } else if (checkIn != null) {
            bgColor = Colors.orange;
          } else {
            bgColor = Colors.red.shade300;
          }
        } else {
          bgColor = Colors.red.shade300;
        }

        return GestureDetector(
          onTap: () {
            if (!mounted) return;

            // Delay ensures widget is stable in web
            Future.microtask(() {
              if (!mounted) return;
              _showAttendanceDetails(dateKey, details);
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                '$day',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------- POPUP ----------------
  void _showAttendanceDetails(String date, dynamic details) {
    if (!mounted) return;

    final rootContext = Navigator.of(context, rootNavigator: true).context;

    showDialog(
      context: rootContext, // ✅ FIXED
      builder: (_) => AlertDialog(
        title: Text(date),
        content: details == null
            ? const Text("Absent")
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Check-in: ${details['checkInTime'] ?? '-'}"),
                  Text("Check-out: ${details['checkOutTime'] ?? '-'}"),
                  Text("Hours: ${details['totalHours'] ?? 0}"),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(rootContext).pop(); // ✅ SAFE POP
            },
            child: const Text("Close"),
          )
        ],
      ),
    );
  }
}
