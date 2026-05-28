import 'package:flutter/material.dart';
import 'package:geopunch/services/auth_service.dart';
import 'package:geopunch/models/user_model.dart';
import 'package:geopunch/screens/employee/employee_dashboard.dart';
import 'package:geopunch/screens/employer/employer_dashboard.dart';
import 'package:geopunch/widgets/gp_button.dart';
import 'package:geopunch/widgets/gp_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  final _auth = AuthService();

  UserRole role = UserRole.employee;

  Future<void> register() async {

    try {

      final user = await _auth.registerUser(
        email: _email.text.trim(),
        password: _password.text.trim(),
        name: _name.text.trim(),
        role: role,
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
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [

            GpTextField(
              controller: _name,
              label: "Name",
              hint: "Your name",
            ),

            const SizedBox(height: 12),

            GpTextField(
              controller: _email,
              label: "Email",
              hint: "Email",
            ),

            const SizedBox(height: 12),

            GpTextField(
              controller: _password,
              label: "Password",
              hint: "******",
              obscureText: true,
            ),

            const SizedBox(height: 20),

            /// ROLE SELECTION
            Row(
              children: [

                Expanded(
                  child: RadioListTile<UserRole>(
                    title: const Text("Employee"),
                    value: UserRole.employee,
                    groupValue: role,
                    onChanged: (value) {
                      setState(() {
                        role = value!;
                      });
                    },
                  ),
                ),

                Expanded(
                  child: RadioListTile<UserRole>(
                    title: const Text("Employer"),
                    value: UserRole.employer,
                    groupValue: role,
                    onChanged: (value) {
                      setState(() {
                        role = value!;
                      });
                    },
                  ),
                ),

              ],
            ),

            const SizedBox(height: 20),

            GpButton(
              text: "Register",
              onPressed: register,
            )

          ],
        ),
      ),
    );
  }
}