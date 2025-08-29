import 'dart:io';
import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../screens/userScreens/loginScreen.dart';

class AppUpdateCheck {

  Future<void> checkForUpdate(BuildContext context) async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String currentVersion = packageInfo.version.trim();
      String latestVersion = (await fetchLatestVersion()).trim();

      List<int> currentParts = parseVersion(currentVersion);
      List<int> latestParts = parseVersion(latestVersion);

      // Check if the latest version is actually newer
      int comparisonResult = compareVersions(currentParts, latestParts);
      if (comparisonResult >= 0) { // Current is newer or equal
        // print("App is up-to-date. No update needed.");
        return;
      }

      // Proceed to check for force update if latest is newer
      bool forceUpdate = shouldForceUpdate(currentVersion, latestVersion);
      showUpdatePage(context, latestVersion, forceUpdate: forceUpdate);
    } catch (e, stackTrace) {
      FirebaseCrashlytics.instance.recordError(e, stackTrace);
      // print("Error checking for updates: $e");
    }
  }

  int compareVersions(List<int> current, List<int> latest) {
    for (int i = 0; i < current.length; i++) {
      if (i >= latest.length) {
        return 1; // Current has more parts, consider it newer if all preceding are equal
      }
      if (latest[i] > current[i]) {
        return -1; // Latest is newer
      } else if (latest[i] < current[i]) {
        return 1; // Current is newer
      }
    }
    if (latest.length > current.length) {
      return -1; // Latest has more parts and all preceding are equal, so newer
    }
    return 0; // Versions are identical
  }

  Future<String> fetchLatestVersion() async {
    String appVersionPlatform = Platform.isAndroid ? "appVersionAndroid" : "appVersionIos";
    try {
      // Fetch the version from Firestore
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection("newAppUpdate")
          .doc(appVersionPlatform)
          .get();

      if (snapshot.exists) {
        return snapshot["version"]; // Return the version field
      } else {

        throw Exception("Version field not found");
      }
    } catch (e, stackTrace) {
      FirebaseCrashlytics.instance.recordError(e, stackTrace);
      // print("Error fetching version from Firestore: $e");
      return "0.0.0"; // Fallback version in case of error
    }
  }

  bool shouldForceUpdate(String currentVersion, String latestVersion) {
    List<int> currentParts = parseVersion(currentVersion);
    List<int> latestParts = parseVersion(latestVersion);

    // If first digit (major version) is different, force update
    if (latestParts[0] > currentParts[0]) return true;

    // If second digit (minor version) is different, force update
    if (latestParts[1] > currentParts[1]) return true;

    return false;
  }

  List<int> parseVersion(String version) {
    return version.split('.').map((e) => int.tryParse(e) ?? 0).toList();
  }

  void showUpdatePage(BuildContext context, String latestVersion, {required bool forceUpdate}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => UpdateScreen(
          latestVersion: latestVersion,
          forceUpdate: forceUpdate,
          onUpdateNow: () => openStore(),
        ),
        settings: RouteSettings(name: 'UpdatePage'),
        fullscreenDialog: true, // Makes the page feel like a modal
      ),
    );
  }

  Future<void> openStore() async {
    String? storeUrl;
    if (Platform.isAndroid) {
      // Fetch the Android store URL from Firestore
      DocumentSnapshot androidSnapshot = await FirebaseFirestore.instance
          .collection("newAppUpdate")
          .doc("android")
          .get();
      storeUrl = androidSnapshot["url"] as String? ?? "https://play.google.com/store/apps/details?id=com.iam.sliit";
    } else {
      // Fetch the iOS store URL from Firestore
      DocumentSnapshot iosSnapshot = await FirebaseFirestore.instance
          .collection("newAppUpdate")
          .doc("ios")
          .get();
      storeUrl = iosSnapshot["url"] as String? ?? "https://apps.apple.com/lk/app/i-am-sliit/id6740891316";
    }

    if (await canLaunch(storeUrl)) {
      await launch(storeUrl);
    } else {
      throw "Could not launch $storeUrl";
    }
  }
}



class UpdateScreen extends StatelessWidget {
  final String latestVersion;
  final bool forceUpdate;
  final VoidCallback onUpdateNow;

  const UpdateScreen({
    super.key,
    required this.latestVersion,
    required this.forceUpdate,
    required this.onUpdateNow,
  });

  @override
  Widget build(BuildContext context) {
    // Get screen size using MediaQuery for responsive design
    final screenSize = MediaQuery.of(context).size;
    final double iconSize = screenSize.width * 0.25; // Responsive icon size
    final double padding = screenSize.width * 0.04; // Responsive padding
    final double fontSize = screenSize.width * 0.04; // Responsive font size
    final double buttonFontSize = screenSize.width * 0.045; // Responsive button font size
    const primaryColor = Color(0xFFF8BF58); // Custom color for button and icon border

    return WillPopScope(
      onWillPop: () async => !forceUpdate, // Prevent back navigation if forced
      child: Scaffold(
        backgroundColor: Colors.grey[100], // Softer background color
        body: SafeArea(
          child: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection("newAppUpdate")
                .doc(Platform.isAndroid ? "appVersionAndroid" : "appVersionIos")
                .snapshots(),
            builder: (context, snapshot) {
              // Check connection state
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              // Check if snapshot has data
              if (snapshot.hasData && snapshot.data!.exists) {
                String latestVersion = snapshot.data!["version"]?.trim() ?? "0.0.0";

                // Check current app version
                return FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, packageSnapshot) {
                    if (packageSnapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (packageSnapshot.hasData) {
                      String currentVersion = packageSnapshot.data!.version.trim();
                      List<int> currentParts = parseVersion(currentVersion);
                      List<int> latestParts = parseVersion(latestVersion);

                      // Check if the current version is up-to-date
                      int comparisonResult = compareVersions(currentParts, latestParts);
                      if (comparisonResult >= 0) {
                        // App is up-to-date, navigate to LoginScreen
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => LoginScreen(),
                              settings: RouteSettings(name: 'LoginScreen'),
                            ),
                          );
                        });
                      }

                      // Update UI
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Update icon with a zoom-in effect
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
                                    icon: Icons.system_update,
                                    size: iconSize * 0.4,
                                    color: Colors.orange,
                                  ),
                                  Positioned(
                                    top: iconSize * 0.1,
                                    left: iconSize * 0.1,
                                    child: Icon(Icons.star, size: iconSize * 0.16, color: primaryColor),
                                  ),
                                  Positioned(
                                    bottom: iconSize * 0.1,
                                    right: iconSize * 0.1,
                                    child: Icon(Icons.star, size: iconSize * 0.16, color: primaryColor),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: padding * 1.5),
                          // Update title with a fade-in effect
                          FadeIn(
                            duration: Duration(milliseconds: 1200),
                            child: Text(
                              "Update Available",
                              style: TextStyle(
                                fontSize: fontSize * 1.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          SizedBox(height: padding),
                          // Update message with a subtle fade-in
                          FadeIn(
                            duration: Duration(milliseconds: 1400),
                            child: Text(
                              "A new version ($latestVersion) is available. Please update to continue using the app.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: fontSize,
                                color: Color(0xFF262D62),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          SizedBox(height: padding * 2),
                          // Update buttons with enhanced animations and icons, stacked vertically
                          ElasticIn(
                            duration: Duration(milliseconds: 1000),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                FadeInUp(
                                  delay: Duration(milliseconds: 400),
                                  child: ElevatedButton.icon(
                                    onPressed: onUpdateNow,
                                    icon: Icon(
                                      Icons.system_update_alt,
                                      size: buttonFontSize * 1.2,
                                      color: Color(0xFF262D62),
                                    ),
                                    label: Text(
                                      "Update Now",
                                      style: TextStyle(
                                        fontSize: buttonFontSize,
                                        color: Color(0xFF262D62),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: padding * 2,
                                        vertical: padding * 0.75,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(padding * 1.5),
                                      ),
                                      elevation: 5,
                                      shadowColor: primaryColor.withOpacity(0.5),
                                    ),
                                  ),
                                ),
                                if (!forceUpdate) SizedBox(height: padding * 0.5),
                                if (!forceUpdate)
                                  FadeInUp(
                                    delay: Duration(milliseconds: 200),
                                    child: TextButton.icon(
                                      onPressed: () => Navigator.pop(context),
                                      icon: Icon(
                                        Icons.timer,
                                        color: const Color(0xFF262D62),
                                        size: buttonFontSize * 1.2,
                                      ),
                                      label: Text(
                                        "Update Later",
                                        style: TextStyle(
                                          color: const Color(0xFF262D62),
                                          fontSize: buttonFontSize,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: padding * 1.5,
                                          vertical: padding * 0.75,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(padding * 1.5),
                                          side: BorderSide(
                                            color: primaryColor.withOpacity(0.5),
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }

                    // Fallback UI if package info fails
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Error loading app version.",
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
                );
              }

              // Fallback UI if no data or error
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Error loading update status.",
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

  int compareVersions(List<int> current, List<int> latest) {
    for (int i = 0; i < current.length; i++) {
      if (i >= latest.length) {
        return 1; // Current has more parts, consider it newer if all preceding are equal
      }
      if (latest[i] > current[i]) {
        return -1; // Latest is newer
      } else if (latest[i] < current[i]) {
        return 1; // Current is newer
      }
    }
    if (latest.length > current.length) {
      return -1; // Latest has more parts and all preceding are equal, so newer
    }
    return 0; // Versions are identical
  }

  List<int> parseVersion(String version) {
    return version.split('.').map((e) => int.tryParse(e) ?? 0).toList();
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
