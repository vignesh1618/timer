import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'datapage.dart';

class HomePage extends StatefulWidget {
  final String adminName;
  const HomePage({super.key, required this.adminName});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isRunning = false;
  bool isLocked = false;
  int seconds = 0;
  Timer? _timer;
  String studentName = "";
  String studentDept = "";
  String? capturedImagePath; 
  
  CameraController? _controller; 
  Future<void>? _initializeControllerFuture;

  @override
  void dispose() {
    _controller?.dispose(); 
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _triggerCameraAndCapture() async {
    try {
      final cameras = await availableCameras();
      final firstCamera = cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front);

      _controller = CameraController(firstCamera, ResolutionPreset.medium);
      _initializeControllerFuture = _controller!.initialize();
      await _initializeControllerFuture;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("📸 Scanning... Pic shooting!"), duration: Duration(seconds: 1))
      );

      await Future.delayed(const Duration(seconds: 2));
      final image = await _controller!.takePicture();
      
      if (mounted) {
        setState(() {
          capturedImagePath = image.path; 
          isRunning = true;
          isLocked = true;
        });
        _startTimer();
      }
    } catch (e) {
      print("Camera Error: $e");
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() => seconds++);
    });
  }

  // 🔥 Hours format calculation logic
  String _formatTime(int totalSeconds) {
    int h = totalSeconds ~/ 3600;
    int m = (totalSeconds % 3600) ~/ 60;
    int s = totalSeconds % 60;
    return "${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  void _openStudentCheckIn() {
    TextEditingController nameController = TextEditingController();
    TextEditingController deptController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Student Entry Form"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Student Name")),
            TextField(controller: deptController, decoration: const InputDecoration(labelText: "Department")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isEmpty) return;
              studentName = nameController.text;
              studentDept = deptController.text;
              Navigator.pop(context);
              await _triggerCameraAndCapture();
            },
            child: const Text("Done"),
          )
        ],
      ),
    );
  }

  Future<void> _submitToDatabase() async {
    _timer?.cancel();
    await FirebaseFirestore.instance.collection("attendance_logs").add({
      "adminName": widget.adminName,
      "studentName": studentName,
      "dept": studentDept,
      "duration": _formatTime(seconds), // Updated to save in HH:mm:ss
      "date": DateFormat('dd-MM-yyyy').format(DateTime.now()),
      "time": DateFormat('hh:mm a').format(DateTime.now()),
      "timestamp": FieldValue.serverTimestamp(),
      "image": capturedImagePath ?? "No Image", 
    });

    setState(() { 
      isRunning = false; 
      isLocked = false; 
      seconds = 0; 
      capturedImagePath = null; 
    });
    if (mounted) Navigator.push(context, MaterialPageRoute(builder: (context) => const DataPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Admin: ${widget.adminName}"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.storage_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DataPage())),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: ListTile(
                shape: RoundedRectangleBorder(side: const BorderSide(color: Colors.grey), borderRadius: BorderRadius.circular(10)),
                title: const Text("Student Attendance Point"),
                trailing: Switch(
                  value: isRunning,
                  onChanged: (val) {
                    if (val) {
                      if (!isLocked) _openStudentCheckIn();
                    } else {
                      setState(() {
                        isRunning = false;
                        _timer?.cancel();
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 50),
            
            // 🔥 Timer Updated to show Hours:Minutes:Seconds
            Text(
              _formatTime(seconds),
              style: const TextStyle(fontSize: 70, fontWeight: FontWeight.bold, color: Colors.deepPurple),
            ),
            
            const SizedBox(height: 40),
            
            ElevatedButton.icon(
              onPressed: (!isRunning && studentName.isNotEmpty) ? _submitToDatabase : null,
              icon: const Icon(Icons.cloud_upload),
              label: const Text("Submit"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, 
                disabledBackgroundColor: Colors.grey.shade300,
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15)
              ),
            ),
            
            if (isRunning) ...[
              const SizedBox(height: 20),
              Text("Active: $studentName", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
              const Text("Only if it is switched off, you can submit it!", style: TextStyle(color: Colors.grey)),
            ],
          ],
        ),
      ),
    );
  }
}