import 'package:flutter/material.dart';
import 'dart:async';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  final String userName;
  const HomePage({super.key, required this.userName});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isRunning = false;
  bool isLocked = false; 
  Timer? _timer;
  int seconds = 0;
  int stoppedSeconds = 0;
  int get minutes => seconds ~/ 60;


  void startTimer() {
    isLocked = true; 

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          seconds++;
         
          if (minutes >= 2) {
            isLocked = false;
          }
        });
      }
    });
  }

  void stopTimer() {
    _timer?.cancel();

    setState(() {
      stoppedSeconds = seconds;
      seconds = 0;
      isRunning = false;
      isLocked = false; 
    });
  }

  String formatTime(int totalSeconds) {
    int h = totalSeconds ~/ 3600;
    int m = (totalSeconds % 3600) ~/ 60;
    int s = totalSeconds % 60;

    return "${h.toString().padLeft(2, '0')}:"
           "${m.toString().padLeft(2, '0')}:"
           "${s.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    String todayDate = DateFormat('dd-MM-yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.userName),
        backgroundColor: Colors.deepPurple[100],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Switch(
                  activeThumbColor: Colors.green,
                  value: isRunning,
                  onChanged: isLocked
                      ? null 
                      : (val) {
                          setState(() {
                            isRunning = val;
                          });

                          if (isRunning) {
                            startTimer();
                          } else {
                            stopTimer();
                          }
                        },
                ),

                Text(
                  "Timer: ${formatTime(seconds)}",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 100),

            Center(
              child: Text(
                "User Name: ${widget.userName}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
            ),

            const Spacer(),

            const Divider(thickness: 2),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Date: $todayDate",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "Time: ${formatTime(stoppedSeconds)}",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}