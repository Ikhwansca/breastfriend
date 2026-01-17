import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  int _selectedTabIndex = 0; // 0 = Daily, 1 = Weekly, 2 = Monthly

  // Sample task data - you can replace this with Firebase data
  final List<Map<String, dynamic>> dailyTasks = [
    {'title': 'Morning Exercise', 'completed': false},
    {'title': 'Drink 8 glasses of water', 'completed': true},
    {'title': 'Take vitamins', 'completed': false},
  ];

  final List<Map<String, dynamic>> weeklyTasks = [
    {'title': 'Breast Self-Examination (BSE)', 'completed': false},
    {'title': 'Update health journal', 'completed': false},
    {'title': 'Review medication', 'completed': true},
  ];

  final List<Map<String, dynamic>> monthlyTasks = [
    {'title': 'Doctor checkup', 'completed': false},
    {'title': 'Track menstrual cycle', 'completed': false},
    {'title': 'Review health goals', 'completed': false},
  ];

  List<Map<String, dynamic>> _getCurrentTasks() {
    switch (_selectedTabIndex) {
      case 0:
        return dailyTasks;
      case 1:
        return weeklyTasks;
      case 2:
        return monthlyTasks;
      default:
        return dailyTasks;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentTasks = _getCurrentTasks();
    final pendingCount = currentTasks.where((task) => !task['completed']).length;

    return Scaffold(
      backgroundColor: const Color(0xFFE7EEFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE7EEFF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          'Pending Tasks',
          style: GoogleFonts.sanchez(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFFFC0CB),
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Task count indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.pending_actions, color: Color(0xFF5D4A4F), size: 30),
                    const SizedBox(width: 12),
                    Text(
                      '$pendingCount Pending Tasks',
                      style: GoogleFonts.sanchez(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF5D4A4F),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Tabs (Daily, Weekly, Monthly)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedTabIndex = 0;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == 0
                              ? const Color(0xFF5D4A4F)
                              : Colors.white.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Daily',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.sanchez(
                            fontSize: 14,
                            fontWeight: _selectedTabIndex == 0 ? FontWeight.bold : FontWeight.normal,
                            color: _selectedTabIndex == 0 ? Colors.white : const Color(0xFF5D4A4F),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedTabIndex = 1;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == 1
                              ? const Color(0xFF5D4A4F)
                              : Colors.white.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Weekly',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.sanchez(
                            fontSize: 14,
                            fontWeight: _selectedTabIndex == 1 ? FontWeight.bold : FontWeight.normal,
                            color: _selectedTabIndex == 1 ? Colors.white : const Color(0xFF5D4A4F),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedTabIndex = 2;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == 2
                              ? const Color(0xFF5D4A4F)
                              : Colors.white.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Monthly',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.sanchez(
                            fontSize: 14,
                            fontWeight: _selectedTabIndex == 2 ? FontWeight.bold : FontWeight.normal,
                            color: _selectedTabIndex == 2 ? Colors.white : const Color(0xFF5D4A4F),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Task List
            Expanded(
              child: currentTasks.isEmpty
                  ? Center(
                      child: Text(
                        'No tasks available',
                        style: GoogleFonts.sanchez(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: currentTasks.length,
                      itemBuilder: (context, index) {
                        final task = currentTasks[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Checkbox
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    task['completed'] = !task['completed'];
                                  });
                                },
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: task['completed']
                                        ? const Color(0xFF5D4A4F)
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: const Color(0xFF5D4A4F),
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: task['completed']
                                      ? const Icon(
                                          Icons.check,
                                          size: 18,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Task title
                              Expanded(
                                child: Text(
                                  task['title'],
                                  style: GoogleFonts.sanchez(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: task['completed']
                                        ? Colors.grey[400]
                                        : const Color(0xFF5D4A4F),
                                    decoration: task['completed']
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                              ),
                              // Status indicator
                              if (!task['completed'])
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Pending',
                                    style: GoogleFonts.sanchez(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.orange[800],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
