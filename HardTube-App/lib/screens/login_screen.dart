import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {

  final emailController =
      TextEditingController();

  final usernameController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  bool isLogin = true;

  final AuthService _authService =
      AuthService();

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text(
          isLogin ? "Login" : "Signup",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            if (!isLogin)
              TextField(
                controller: emailController,
                decoration:
                    const InputDecoration(
                  hintText: "Email",
                ),
              ),

            TextField(
              controller: usernameController,
              decoration:
                  const InputDecoration(
                hintText: "Username",
              ),
            ),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration:
                  const InputDecoration(
                hintText: "Password",
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {

                bool success = false;

                if (isLogin) {

                  success =
                      await _authService.login(
                    usernameController.text,
                    passwordController.text,
                  );

                } else {

                  success =
                      await _authService.register(
                    emailController.text,
                    usernameController.text,
                    passwordController.text,
                  );
                }

                if (success) {

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const HomeScreen(),
                    ),
                  );

                } else {

                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(
                      content:
                          Text("Auth Failed"),
                    ),
                  );
                }
              },
              child: Text(
                isLogin
                    ? "Login"
                    : "Signup",
              ),
            ),

            TextButton(
              onPressed: () {

                setState(() {
                  isLogin = !isLogin;
                });
              },
              child: Text(
                isLogin
                    ? "Create Account"
                    : "Already have account?",
              ),
            ),
          ],
        ),
      ),
    );
  }
}