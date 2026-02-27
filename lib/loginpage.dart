import 'package:flutter/material.dart';
import 'homepage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  void showMessage(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Oops"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  void handleLogin() {
    String name = nameController.text.trim();
    String email = emailController.text.trim();
    if (name.isEmpty || email.isEmpty) {
      showMessage("Please enter all details");
      return;
    }
    bool isValidEmail = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
    
    if (!isValidEmail) {
      showMessage("Please enter a valid Email ID (e.g. example@gmail.com)");
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(userName: name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "User Name",
               hintText: "vijaykannan",),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: "Email ID",
                hintText: "example@gmail.com",
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: handleLogin,
              child: const Text("Login"),
            )
          ],
        ),
      ),
    );
  }
}