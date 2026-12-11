import 'package:flutter/material.dart';

class WebFooter extends StatelessWidget {
  const WebFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20.0, top: 100),
        child: Column(
          children: [
            const Text(
              'Designed & built using Flutter',
              textAlign: .center,
              style: TextStyle(color: Color(0xFF6A6A80), fontSize: 12),
            ),
            SelectableText(
              'Last updated on ${const String.fromEnvironment('BUILD_TIME')}',
              textAlign: .center,
              style: TextStyle(color: Theme.of(context).scaffoldBackgroundColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
