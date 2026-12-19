import 'package:flutter/material.dart';

const bool kIsTesting = bool.fromEnvironment('IS_TESTING');

class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: TickerMode(
        enabled: !kIsTesting,
        child: CircularProgressIndicator(),
      ),
    );
  }
}
