import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../views/ping_thing_home.dart';

void main() {
  runApp(const PingThing());
}

class PingThing extends StatelessWidget {
  const PingThing({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ping Thing',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(textTheme: GoogleFonts.latoTextTheme()),
      home: PingThingHome()
    );
  }
}

