
// import 'package:cashewmom/presentation/login/login_page.dart';
// import 'package:cashewmom/state/auth_provider.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// class MorePage extends StatelessWidget {
//   const MorePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AuthProvider>();

//     return Scaffold(
//       backgroundColor: const Color(0xFFF6F7FB),
//       appBar: AppBar(
//         title: const Text("More"),
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           _buildProfileCard(auth),
//           const SizedBox(height: 16),

//           _buildSectionTitle("Management"),
//           _buildTile(
//             icon: Icons.people_alt_outlined,
//             title: "User Management",
//             onTap: () {},
//           ),
//           _buildTile(
//             icon: Icons.badge_outlined,
//             title: "Employee Management",
//             onTap: () {},
//           ),
//           _buildTile(
//             icon: Icons.analytics_outlined,
//             title: "Attendance Reports",
//             onTap: () {},
//           ),
//           _buildTile(
//             icon: Icons.task_alt_outlined,
//             title: "Tasks & Reports",
//             onTap: () {},
//           ),

//           const SizedBox(height: 24),

//           _buildSectionTitle("App & Support"),
//           _buildTile(
//             icon: Icons.settings_outlined,
//             title: "Settings",
//             onTap: () {},
//           ),
//           _buildTile(
//             icon: Icons.help_outline,
//             title: "Help & Support",
//             onTap: () {},
//           ),
//           _buildTile(
//             icon: Icons.phone_outlined,
//             title: "Contact Us",
//             onTap: () {},
//           ),
//           _buildTile(
//             icon: Icons.info_outline,
//             title: "About App",
//             onTap: () {},
//           ),

//           const SizedBox(height: 32),

//           _buildLogoutTile(context, auth),
//         ],
//       ),
//     );
//   }

//   // ---------------- Widgets ----------------

//   Widget _buildProfileCard(AuthProvider auth) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: const [
//           BoxShadow(
//             color: Colors.black12,
//             blurRadius: 10,
//             offset: Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           const CircleAvatar(
//             radius: 32,
//             backgroundColor: Colors.blue,
//             child: Icon(Icons.person, size: 36, color: Colors.white),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   auth.employeeName ?? "User Name",
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   auth.userRole ?? "Role",
//                   style: TextStyle(color: Colors.grey[700]),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   auth.employeeEmail ?? "",
//                   style: TextStyle(color: Colors.grey[600], fontSize: 13),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Text(
//         title,
//         style: const TextStyle(
//           fontSize: 14,
//           fontWeight: FontWeight.w600,
//           color: Colors.grey,
//         ),
//       ),
//     );
//   }

//   Widget _buildTile({
//     required IconData icon,
//     required String title,
//     VoidCallback? onTap,
//   }) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: ListTile(
//         leading: Icon(icon, color: Colors.blue),
//         title: Text(title),
//         trailing: const Icon(Icons.chevron_right),
//         onTap: onTap,
//       ),
//     );
//   }

//   Widget _buildLogoutTile(BuildContext context, AuthProvider auth) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: ListTile(
//         leading: const Icon(Icons.logout, color: Colors.red),
//         title: const Text("Logout", style: TextStyle(color: Colors.red)),
//         onTap: () async {
//           await auth.logout();
//           Navigator.pop(context);
//           Navigator.pushAndRemoveUntil(
//             context,
//             MaterialPageRoute(builder: (_) => const LoginPage()),
//             (route) => false,
//           );
//         },
//       ),
//     );
//   }
// }
