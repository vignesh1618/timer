import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'homepage.dart';
import 'register_page.dart'; // Register page navigate panna ithu venum

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> loginAdmin() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email and Password are required")),
      );
      return;
    }

    try {
      setState(() => isLoading = true);
      
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(
              adminName: userCredential.user!.email!.split('@')[0],
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Login Failed!")),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Login"), 
        backgroundColor: Colors.deepPurple, 
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(Icons.lock_person, size: 80, color: Colors.deepPurple),
              const SizedBox(height: 30),
              
              TextField(
                controller: emailController, 
                decoration: const InputDecoration(
                  labelText: "Admin Email", 
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder()
                )
              ),
              const SizedBox(height: 15),
              
              TextField(
                controller: passwordController, 
                obscureText: true, 
                decoration: const InputDecoration(
                  labelText: "Password", 
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder()
                )
              ),
              const SizedBox(height: 25),
              
              isLoading 
                ? const CircularProgressIndicator() 
                : Column(
                    children: [
                      ElevatedButton(
                        onPressed: loginAdmin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple, 
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("Login", style: TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                      const SizedBox(height: 15),
                      
                      // 🔥 Don't have an account? Register text added here
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context, 
                            MaterialPageRoute(builder: (context) => const RegisterPage())
                          );
                        },
                        child: const Text(
                          "Don't have an admin account? Register here",
                          style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
            ],
          ),
        ),
      ),
    );
  }
}