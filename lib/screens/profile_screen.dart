import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ▼▼▼ THE FIX IS HERE ▼▼▼
    // Removed the Scaffold and the extra backgroundColor property.
    // The main screen's Scaffold will handle the background color.
    // We just return the content that goes inside the body.
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // --- PROFILE HEADER ---
            _buildProfileHeader(context),
            const SizedBox(height: 30),

            // --- PERFORMANCE STATS ---
            _buildStatsCard(),
            const SizedBox(height: 30),

            // --- CONTACT & SETTINGS ---
            _buildInfoSection(context),
            const SizedBox(height: 40),

            // --- LOGOUT BUTTON ---
            _buildLogoutButton(context),
          ],
        ),
      ),
    );
  }

  /// Builds the top section with the user's avatar and name.
  Widget _buildProfileHeader(BuildContext context) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 60,
          backgroundColor: Colors.white24,
          child: CircleAvatar(
            radius: 56,
            backgroundImage: NetworkImage(
              'https://cdn-icons-png.flaticon.com/512/147/147144.png',
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Eshwar S',
          // --- REMOVED GoogleFonts ---
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'KSEB Field Officer | ID: 7781',
          // --- REMOVED GoogleFonts ---
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: Colors.white70),
        ),
      ],
    );
  }

  /// Builds a card displaying mock performance statistics.
  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1B263B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Resolved', '128', Colors.greenAccent),
          _buildStatItem('Pending', '14', Colors.orangeAccent),
          _buildStatItem('Team Rank', '#3', Colors.cyanAccent),
        ],
      ),
    );
  }

  /// Helper for individual stat items.
  Widget _buildStatItem(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(
          value,
          // --- REMOVED GoogleFonts ---
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          // --- REMOVED GoogleFonts ---
          style: const TextStyle(fontSize: 14, color: Colors.white70),
        ),
      ],
    );
  }

  /// Builds the section containing contact details and other options.
  Widget _buildInfoSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1B263B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildInfoTile(
            icon: Icons.email_outlined,
            title: 'Email Address',
            subtitle: 'eshwar.s@kseb.in',
            onTap: () {},
          ),
          const Divider(color: Colors.white12, indent: 20, endIndent: 20),
          _buildInfoTile(
            icon: Icons.phone_outlined,
            title: 'Contact Number',
            subtitle: '+91 98765 43210',
            onTap: () {},
          ),
          const Divider(color: Colors.white12, indent: 20, endIndent: 20),
          _buildInfoTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Enabled',
            trailing: Switch(
              value: true,
              onChanged: (val) {},
              thumbColor: WidgetStateProperty.resolveWith<Color>((
                Set<WidgetState> states,
              ) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.cyanAccent; // Color when the switch is ON
                }
                return Colors.grey; // Color when the switch is OFF
              }),
            ),
          ),
        ],
      ),
    );
  }

  /// A styled list tile for displaying profile information.
  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(
        title,
        // --- REMOVED GoogleFonts ---
        style: const TextStyle(color: Colors.white70, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        // --- REMOVED GoogleFonts ---
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }

  /// Builds the styled logout button.
  Widget _buildLogoutButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logout functionality not implemented.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      },
      icon: const Icon(Icons.logout),
      label: const Text(
        'Logout',
        // --- REMOVED GoogleFonts ---
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        backgroundColor: Colors.red.shade800.withAlpha(204),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
