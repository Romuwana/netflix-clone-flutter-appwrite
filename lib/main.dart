import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:netflix_clone_app/home_page.dart'; 


Client client = Client()
    .setEndpoint('http://localhost/v1')
    .setProject('690bafd300141b778f21') 
    .setSelfSigned(status: true);


Account account = Account(client);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false; 

  
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  
  Future<void> signUp() async {
    
    setState(() => _isLoading = true);

    try {
      // 2. Create the user
      await account.create(
        userId: ID.unique(), 
        email: _emailController.text,
        password: _passwordController.text,
      );

      // 3. If successful, log them in immediately
      await logIn(isSigningUp: true);

    } on AppwriteException catch (e) {
      _showSnackBar(e.message ?? 'An error occurred', isError: true);
    }
    // 4. Hide the loading spinner
    setState(() => _isLoading = false);
  }

  // ---  Log In function ---
  Future<void> logIn({bool isSigningUp = false}) async {
    if (!isSigningUp) { // Don't show loading if we just signed up
      setState(() => _isLoading = true);
    }

    try {
      // 1. Create a session
      await account.createEmailPasswordSession(
        email: _emailController.text,
        password: _passwordController.text,
      );

      // 2. If successful, navigate to the HomePage
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomePage()),
      );

    } on AppwriteException catch (e) {
      _showSnackBar(e.message ?? 'An error occurred', isError: true);
    }
    
    if (!isSigningUp) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 60.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              
              const Text(
                'ROMU-FLIX',
                textAlign: TextAlign.left,
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 60),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email or phone number',
                  labelStyle: TextStyle(color: Colors.grey[500]),
                  filled: true,
                  fillColor: Colors.grey[850],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide.none,
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'Password',
                  labelStyle: TextStyle(color: Colors.grey[500]),
                  filled: true,
                  fillColor: Colors.grey[850],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide.none,
                  ),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 30),

              // --- UPDATED: Login Button shows a spinner ---
              ElevatedButton(
                onPressed: _isLoading ? null : logIn, // Disable when loading
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder
                  (
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Sign In',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {},
                child: Text(
                  'Need help?',
                  style: TextStyle(color: Colors.grey[400]),
                ),
              ),
              const SizedBox(height: 40),

              
              TextButton(
                onPressed: _isLoading ? null : signUp,
                child: const Text(
                  'New to Romu-flix? Sign up now.',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              
              // Educational Disclaimer 
              const SizedBox(height: 40),
              const Text(
                'This project is for educational purposes only.\nNot affiliated with Netflix.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey, 
                  fontSize: 12,
                ),
              ),
              
            ], 
          ),
        ),
      ),
    );
  }
}