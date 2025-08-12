import 'package:flutter/material.dart';
import 'package:Gp_Routing/screens/profile.screen.dart';
import 'package:Gp_Routing/screens/routing.screen.dart';
import 'package:Gp_Routing/screens/routine.screen.dart';
import 'package:Gp_Routing/screens/routineform.screen.dart';

class Sidebar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Color.fromARGB(255, 130, 181, 0),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 130, 181, 0),
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.calendar_today, color: Colors.white),
              title:
                  Text('Interventions', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => RoutinePage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.cloud_upload, color: Colors.white),
              title: Text('Routing', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => RoutingPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.person, color: Colors.white),
              title: Text('Profil', style: TextStyle(color: Colors.white)),
              onTap: () {
                // Logique pour naviguer vers Profil
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProfilePage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
