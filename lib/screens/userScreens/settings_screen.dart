import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:puremart/provider/sign_in_provider.dart';
import 'package:puremart/screens/userScreens/loginScreen.dart';
import 'package:puremart/utils/colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<SignInProvider>(
      builder: (context, signInProvider, child) {
        return Scaffold(
          backgroundColor: seraBlack,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    child: Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: seraWhite,
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ),

                  // App Version
                  _buildInfoTile('App Version', '1.0.0', null, onTap: null),

                  const SizedBox(height: 8),

                  // Menu items
                  _buildMenuTile(
                    context,
                    'About Us',
                    Icons.info_outline,
                    () => _navigateToContentScreen(
                      context,
                      'aboutUs',
                      'About Us',
                    ),
                  ),

                  _buildMenuTile(
                    context,
                    'Publication',
                    Icons.library_books_outlined,
                    () => _navigateToContentScreen(
                      context,
                      'publication',
                      'Publication',
                    ),
                  ),

                  _buildMenuTile(
                    context,
                    'Event',
                    Icons.event_outlined,
                    () => _navigateToContentScreen(context, 'event', 'Events'),
                  ),

                  _buildMenuTile(
                    context,
                    'Contact',
                    Icons.contact_support_outlined,
                    () => _navigateToContentScreen(
                      context,
                      'contact',
                      'Contact Us',
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Authentication section
                  _buildAuthSection(context, signInProvider),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoTile(
    String title,
    String value,
    IconData? icon, {
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: seraGray.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: seraGray.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: icon != null ? Icon(icon, color: seraGray, size: 24) : null,
        title: Text(
          title,
          style: TextStyle(
            color: seraWhite,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            fontFamily: 'Roboto',
          ),
        ),
        subtitle: Text(
          value,
          style: TextStyle(color: seraGray, fontSize: 14, fontFamily: 'Roboto'),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildMenuTile(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: seraGray.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: seraGray.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: Icon(icon, color: seraGray, size: 24),
        title: Text(
          title,
          style: TextStyle(
            color: seraWhite,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            fontFamily: 'Roboto',
          ),
        ),
        trailing: Icon(Icons.arrow_forward_ios, color: seraGray, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _buildAuthSection(
    BuildContext context,
    SignInProvider signInProvider,
  ) {
    if (!signInProvider.isLoggedIn) {
      // Show login and signup buttons
      return Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: seraOrange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.login, color: seraWhite, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Login',
                    style: TextStyle(
                      color: seraWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Roboto',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: seraOrange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_add, color: seraWhite, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Signup',
                    style: TextStyle(
                      color: seraWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Roboto',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    } else {
      // Show user info and logout button
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: seraGray.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: seraGray.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: seraOrange,
                  child: Text(
                    (signInProvider.displayName?.isNotEmpty == true
                        ? signInProvider.displayName!
                              .substring(0, 1)
                              .toUpperCase()
                        : signInProvider.email?.isNotEmpty == true
                        ? signInProvider.email?.substring(0, 1).toUpperCase() ?? 'U'
                        : 'U'),
                    style: TextStyle(
                      color: seraWhite,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Roboto',
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        signInProvider.displayName ?? 'User',
                        style: TextStyle(
                          color: seraWhite,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Roboto',
                        ),
                      ),
                      if (signInProvider.email != null)
                        Text(
                          signInProvider.email ?? '',
                          style: TextStyle(
                            color: seraGray,
                            fontSize: 14,
                            fontFamily: 'Roboto',
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Logout button
          _buildLogoutButton(context, signInProvider),
        ],
      );
    }
  }

  Widget _buildLogoutButton(
    BuildContext context,
    SignInProvider signInProvider,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: seraOrange,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        onPressed: () => _showLogoutDialog(context, signInProvider),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, color: seraWhite, size: 20),
            const SizedBox(width: 8),
            Text(
              'Logout',
              style: TextStyle(
                color: seraWhite,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: 'Roboto',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, SignInProvider signInProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: seraBlack,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Logout',
            style: TextStyle(
              color: seraWhite,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: seraGray, fontFamily: 'Roboto'),
          ),
          actions: [
            TextButton(
              child: Text(
                'Cancel',
                style: TextStyle(color: seraGray, fontFamily: 'Roboto'),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: seraOrange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Logout',
                style: TextStyle(color: seraWhite, fontFamily: 'Roboto'),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await signInProvider.userSignOut();
                // Optionally show a success message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Successfully logged out',
                      style: TextStyle(color: seraWhite, fontFamily: 'Roboto'),
                    ),
                    backgroundColor: seraOrange,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _navigateToContentScreen(
    BuildContext context,
    String contentType,
    String title,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ContentScreen(contentType: contentType, title: title),
      ),
    );
  }
}

class ContentScreen extends StatelessWidget {
  final String contentType;
  final String title;

  const ContentScreen({
    Key? key,
    required this.contentType,
    required this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: seraBlack,
      appBar: AppBar(
        backgroundColor: seraBlack,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: seraWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: seraWhite,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('content')
            .doc(contentType)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: seraOrange));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, size: 64, color: seraGray),
                  const SizedBox(height: 16),
                  Text(
                    'Content not available',
                    style: TextStyle(
                      color: seraGray,
                      fontSize: 18,
                      fontFamily: 'Roboto',
                    ),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final content = data['content'] ?? 'No content available.';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data['imageUrl'] != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      data['imageUrl'],
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                            color: seraGray.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.image_not_supported,
                            size: 48,
                            color: seraGray,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                Text(
                  content,
                  style: TextStyle(
                    color: seraWhite,
                    fontSize: 16,
                    height: 1.6,
                    fontFamily: 'Roboto',
                  ),
                ),

                // Contact specific content
                if (contentType == 'contact' && data['email'] != null) ...[
                  const SizedBox(height: 20),
                  _buildContactInfo('Email', data['email'], Icons.email),
                ],
                if (contentType == 'contact' && data['phone'] != null) ...[
                  const SizedBox(height: 12),
                  _buildContactInfo('Phone', data['phone'], Icons.phone),
                ],
                if (contentType == 'contact' && data['address'] != null) ...[
                  const SizedBox(height: 12),
                  _buildContactInfo(
                    'Address',
                    data['address'],
                    Icons.location_on,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContactInfo(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: seraGray.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: seraGray.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: seraOrange, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: seraGray,
                    fontSize: 12,
                    fontFamily: 'Roboto',
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: seraWhite,
                    fontSize: 16,
                    fontFamily: 'Roboto',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
