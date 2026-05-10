import 'package:flutter/material.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("A propos")),
      body: Center(
        child: Column(
          children: [
            Text("A propos de l'application"),
            Text(
              'Ceci est une Application SImple pour enregistrer mes taches ',
              style: TextStyle(fontSize: 16),
            ),
            Text("Version 1.0.0"),
          ],
        ),
      ),
    );
  }
}
