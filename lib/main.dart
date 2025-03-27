

import 'package:flutter/material.dart';
import 'package:tab_tester/landingpage/Homescreen.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
 MobileAds.instance.initialize();
  runApp(
     MaterialApp(
      debugShowCheckedModeBanner: false,

      home: Home(),
    ),
  );
}
