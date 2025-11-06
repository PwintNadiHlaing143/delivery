import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfilePage> {
  String name = 'Mg Mg';
  String phone = '09-123-456789';

  final String staffId = 'DS-000';
  final String address = 'Hlaing';
  final String groupName = 'Hlaing Group';
  final String startDate = '2023-01-15';
  final String authUserId = 'demo-user-1762263910869';

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(color: Colors.white))),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Center(
            //   child: Text('My Profile',
            //       style: TextStyle(
            //         color: Color(0xFF18A06A), 
            //         fontSize: 28, 
            //         fontWeight: FontWeight.bold
            //       ),
            //     ),
            // ),
            // const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white54),
              ),
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: const Color(0xFF18A06A),
                    child: Text(
                      name[0].toUpperCase(),
                      style: const TextStyle(fontSize: 40, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(name, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w600, color:  Color(0xFF18A06A))),
                  
                  const Divider(color:  Color(0xFF18A06A), height: 30),
                  _buildInfoRow('Name', name),
                  const Divider(color: Colors.white24, height: 30),
                  _buildInfoRow('Staff Id', staffId),
                  const Divider(color: Colors.white24, height: 30),
                  _buildInfoRow('Phone Number', phone),
                  const Divider(color: Colors.white24, height: 30),
                  _buildInfoRow('Group Name', groupName),
                  const Divider(color: Colors.white24, height: 30),
                  _buildInfoRow('Address', address),
                ],
              ),
            ),
          ],
        ),
      ),
     
    );
  }
}