
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 🔥 for persistence
import '../fullScreenImage/fullScreenImage.dart';
import '../log_in/login.dart';

class AppDrawer extends StatefulWidget {
  final String userEmail;
  final File? imageFile;
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;

  const AppDrawer({
    super.key,
    required this.userEmail,
    required this.imageFile,
    required this.onCameraTap,
    required this.onGalleryTap,
  });

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  bool _isDarkDrawer = false;

  @override
  void initState() {
    super.initState();
    _loadTheme(); // 🔥 Load saved drawer theme on startup
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkDrawer = prefs.getBool("drawerTheme") ?? false;
    });
  }

  Future<void> _saveTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("drawerTheme", value);
  }

  void _showImageSourceOptions(BuildContext context) {
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  "Select Image Source",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.blue),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(context);
                  widget.onCameraTap();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.green),
                title: const Text("Gallery"),
                onTap: () {
                  Navigator.pop(context);
                  widget.onGalleryTap();
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Theme colors only for Drawer
    final bgColor = _isDarkDrawer ? Colors.black87 : Colors.white;
    final textColor = _isDarkDrawer ? Colors.white70 : Colors.black87;

    return Drawer(
      child: Container(
        color: bgColor,
        child: Column(
          children: [
            // Glassy header
            Container(
              height: 220,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isDarkDrawer
                      ? [Colors.grey.shade900, Colors.black]
                      : [Colors.blue.shade200.withOpacity(0.4), Colors.teal.shade200.withOpacity(0.3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: Container(color: Colors.black.withOpacity(0)),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Profile + edit
                        Stack(
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (widget.imageFile != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          FullScreenImagePage(image: widget.imageFile!),
                                    ),
                                  );
                                } else {
                                  _showImageSourceOptions(context);
                                }
                              },
                              child: CircleAvatar(
                                radius: 45,
                                backgroundColor: Colors.white,
                                backgroundImage: widget.imageFile != null
                                    ? FileImage(widget.imageFile!)
                                    : const AssetImage('assets/image.png') as ImageProvider,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () {
                                  _showImageSourceOptions(context);
                                },
                                child: const CircleAvatar(
                                  radius: 14,
                                  backgroundColor: Colors.white,
                                  child: Icon(Icons.edit, size: 16, color: Colors.blueAccent),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Welcome 👋",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
                        ),
                        const SizedBox(height: 4),
                        Text(widget.userEmail, style: TextStyle(color: textColor)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Drawer items
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(height: 10),
                  ListTile(
                    leading: Icon(Icons.person, color: textColor),
                    title: Text("Profile", style: TextStyle(color: textColor)),
                    onTap: () => Navigator.pop(context),
                  ),
                  ListTile(
                    leading: Icon(Icons.brightness_6, color: Colors.orange),
                    title: Text("Drawer Theme", style: TextStyle(color: textColor)),
                    trailing: Switch(
                      value: _isDarkDrawer,
                      onChanged: (value) {
                        setState(() {
                          _isDarkDrawer = value;
                        });
                        _saveTheme(value); // 🔥 persist choice
                      },
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.info, color: textColor),
                    title: Text("About App", style: TextStyle(color: textColor)),
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: "Expense Tracker",
                        applicationVersion: "1.0.0",
                        applicationLegalese: "© 2025 Your Company",
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: Text(
                      "Logout",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => LoginPage()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

