import 'package:flutter/material.dart';
import 'package:geopunch/models/user_model.dart';
import 'package:geopunch/screens/employer/employee_management_screen.dart';
import 'package:geopunch/screens/employer/office_locations_screen.dart';
import 'package:geopunch/screens/employer/requests_screen.dart';
import 'package:geopunch/screens/employer/reports_screen.dart';
import 'package:geopunch/screens/employer/qr_generator_screen.dart';
import 'package:geopunch/services/auth_service.dart';
import 'package:geopunch/screens/auth/login_screen.dart';
class EmployerDashboard extends StatelessWidget {

  final UserModel user;

  const EmployerDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

        appBar: AppBar(
          title: const Text("Employer Dashboard"),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await AuthService().logout();

                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LoginScreen(),
                    ),
                        (_) => false,
                  );
                }
              },
            )
          ],
        ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          _tile(
            context,
            "Employees",
            EmployeeManagementScreen(employerId: user.uid),
          ),

          _tile(
            context,
            "Office Locations",
            OfficeLocationsScreen(employerId: user.uid),
          ),

          _tile(
            context,
            "Manual Requests",
            RequestsScreen(employerId: user.uid),
          ),

          _tile(
            context,
            "Reports",
            ReportsScreen(employerId: user.uid),
          ),

          _tile(
            context,
            "QR Generator",
            QrGeneratorScreen(employerId: user.uid),
          ),

        ],
      ),
    );
  }

  Widget _tile(BuildContext context, String title, Widget page) {

    return Card(
      child: ListTile(
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {

          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );

        },
      ),
    );
  }
}