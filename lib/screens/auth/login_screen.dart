import 'package:flutter/material.dart';
import 'package:geopunch/services/auth_service.dart';
import 'package:geopunch/models/user_model.dart';
import 'package:geopunch/screens/employee/employee_dashboard.dart';
import 'package:geopunch/screens/employer/employer_dashboard.dart';
import 'package:geopunch/screens/auth/register_screen.dart';
import 'package:geopunch/widgets/gp_button.dart';
import 'package:geopunch/widgets/gp_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthService();

  bool loading = false;

  Future<void> login() async {

    setState(() => loading = true);

    try {

      final user = await _auth.loginUser(
        email: _email.text.trim(),
        password: _password.text,
      );

      if (!mounted) return;

      if (user.role == UserRole.employer) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => EmployerDashboard(user: user),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => EmployeeDashboard(user: user),
          ),
        );
      }

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );

    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            GpTextField(
              controller: _email,
              label: "Email",
              hint: "you@company.com",
            ),

            const SizedBox(height: 16),

            GpTextField(
              controller: _password,
              label: "Password",
              hint: "******",
              obscureText: true,
            ),

            const SizedBox(height: 20),

            GpButton(
              text: "Login",
              onPressed: login,
              isLoading: loading,
            ),

            const SizedBox(height: 20),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RegisterScreen(),
                  ),
                );
              },
              child: const Text("Create account"),
            )

          ],
        ),
      ),
    );
  }
}