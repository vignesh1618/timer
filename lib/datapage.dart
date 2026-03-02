import 'dart:io'; 
import 'package:flutter/foundation.dart'; 
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DataPage extends StatelessWidget {
  const DataPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Attendance Database"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("attendance_logs")
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("No records found."));
          }

          return ListView.builder(
            itemCount: docs.length,
            padding: const EdgeInsets.all(10),
            itemBuilder: (context, index) {
              var data = docs[index];
              
              int cardNumber = docs.length - index;
              
              String imgPath = data['image'] ?? "";

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.deepPurple,
                        radius: 20,
                        child: Text("$cardNumber", 
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)
                        ),
                      ),
                      const SizedBox(width: 12),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey[200],
                          child: _buildImage(imgPath),
                        ),
                      ),
                      const SizedBox(width: 15),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data['studentName'] ?? 'No Name', 
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)
                            ),
                            Text("Dept: ${data['dept']}", 
                              style: TextStyle(color: Colors.grey[700], fontSize: 14)
                            ),
                            const SizedBox(height: 4),
                            Text("Admin: ${data['adminName']}", 
                              style: TextStyle(color: Colors.deepPurple[300], fontSize: 12)
                            ),
                            const Divider(height: 15),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.timer_outlined, size: 14, color: Colors.orange),
                                    const SizedBox(width: 4),
                                    Text(data['duration'] ?? "0 Sec", style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                                Text("${data['date']} | ${data['time']}", 
                                  style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildImage(String path) {
    if (path.isEmpty || path == "No Image" || path.contains("student_face_captured")) {
      return const Icon(Icons.person, color: Colors.grey);
    }
    
    if (kIsWeb || path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
      );
    } else {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
      );
    }
  }
}