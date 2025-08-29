import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../screens/userScreens/loginScreen.dart';

class AppMaintenanceCheck {
  Future<void> checkMaintenance(BuildContext context) async {
    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection("maintenanceApp")
          .doc("maintenanceApp")
          .get();

      if (snapshot.exists && snapshot["isMaintain"] == true) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => MaintenanceScreen(),
            settings: RouteSettings(name: 'MaintenanceScreen'),
            fullscreenDialog: true,
          ),
        );
      }
    } catch (e, stackTrace) {
      FirebaseCrashlytics.instance.recordError(e, stackTrace);
    }
  }
}


class MaintenanceScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Get screen size using MediaQuery for responsive design
    final screenSize = MediaQuery.of(context).size;
    final double iconSize = screenSize.width * 0.25; // Responsive icon size
    final double padding = screenSize.width * 0.04; // Responsive padding
    final double fontSize = screenSize.width * 0.04; // Responsive font size
    const primaryColor = Color(0xFFF8BF58); // Custom color for icon border and accents

    return WillPopScope(
      onWillPop: () async => false, // Prevent back navigation
      child: Scaffold(
        backgroundColor: Colors.grey[100], // Softer background color
        body: SafeArea(
          child: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection("maintenanceApp")
                .doc("maintenanceApp")
                .snapshots(),
            builder: (context, snapshot) {
              // Check connection state
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              // Check if snapshot has data and maintenance status
              if (snapshot.hasData && snapshot.data!.exists) {
                bool isMaintain = snapshot.data!["isMaintain"] ?? false;
                String maintenanceMessage =
                snapshot.data!["description"]?.isNotEmpty == true
                    ? snapshot.data!["description"]
                    : "The app is currently under maintenance. Please try again later.";

                // If maintenance is false, navigate to LoginScreen
                if (!isMaintain) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => LoginScreen(),
                        settings: RouteSettings(name: 'LoginScreen'),
                      ),
                    );
                  });
                }

                // Maintenance UI
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Maintenance icon with a zoom-in effect
                      ZoomIn(
                        duration: Duration(milliseconds: 1000),
                        child: Container(
                          width: iconSize,
                          height: iconSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Colors.orange[100]!, Colors.orange[50]!],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(color: primaryColor, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.3),
                                blurRadius: 10,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              MovingIcon(
                                icon: Icons.build, // Wrench icon for maintenance
                                size: iconSize * 0.4,
                                color: primaryColor,
                              ),
                              Positioned(
                                top: iconSize * 0.1,
                                left: iconSize * 0.1,
                                child: Icon(Icons.build_circle,
                                    size: iconSize * 0.16, color: primaryColor),
                              ),
                              Positioned(
                                bottom: iconSize * 0.1,
                                right: iconSize * 0.1,
                                child: Icon(Icons.build_circle,
                                    size: iconSize * 0.16, color: primaryColor),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: padding * 1.5),
                      // Maintenance title with a fade-in effect
                      FadeIn(
                        duration: Duration(milliseconds: 1200),
                        child: Text(
                          "Under Maintenance",
                          style: TextStyle(
                            fontSize: fontSize * 1.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      SizedBox(height: padding),
                      // Maintenance message with a subtle fade-in
                      FadeIn(
                        duration: Duration(milliseconds: 1400),
                        child: Text(
                          maintenanceMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: fontSize,
                            color: Color(0xFF262D62),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      SizedBox(height: padding),
                      // Additional info with a subtle fade-in
                      FadeIn(
                        duration: Duration(milliseconds: 1600),
                        child: Text(
                          'Thank you for your patience.',
                          style: TextStyle(
                            fontSize: fontSize * 1,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.bold,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Fallback UI if no data or error
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Error loading maintenance status.",
                    style: TextStyle(
                      fontSize: fontSize * 1.2,
                      color: Colors.red,
                    ),
                  ),
                  SizedBox(height: padding),
                  Text(
                    "Please try again later.",
                    style: TextStyle(
                      fontSize: fontSize,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// Custom widget for the moving icon
class MovingIcon extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color color;

  const MovingIcon({
    required this.icon,
    required this.size,
    required this.color,
  });

  @override
  _MovingIconState createState() => _MovingIconState();
}

class _MovingIconState extends State<MovingIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true); // Repeats the animation back and forth

    _animation = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value), // Moves the icon up and down
          child: Icon(
            widget.icon,
            size: widget.size,
            color: widget.color,
          ),
        );
      },
    );
  }
}

