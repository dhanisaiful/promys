import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../custom/custom_colors.dart';

class AboutInfoView extends StatefulWidget {
  const AboutInfoView({super.key});

  @override
  State<AboutInfoView> createState() => _AboutInfoViewState();
}

class _AboutInfoViewState extends State<AboutInfoView> {
  String appName = '';
  String version = '';
  String developer = 'Mohammad Farhan Hidayat';
  String supportEmail = 'mfarhanhide@icloud.com';

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
  }

  Future<void> _loadAppInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      appName = info.appName;
      version = info.version;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.colorBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: CustomColors.colorPrimer),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    'About',
                    style: TextStyle(color: CustomColors.colorPrimer, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Image.asset(
              'assets/logo.png', // make sure to add to pubspec.yaml
              width: 200,
              height: 200,
            ),
            const SizedBox(height: 20),
            Text(
              '$appName – AI Prompt Library',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  _infoRow('Version', version),
                  _infoRow('Developer', developer),
                  _infoRow('Support', supportEmail),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.only(bottom: 24.0),
              child: Text(
                '© ${DateTime.now().year} Mohammad Farhan Hidayat. All rights reserved.',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$title :',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
