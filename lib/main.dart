import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer();

  final authService = container.read(authServiceProvider);
  await authService.initialize();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const TicketKeeperApp(),
    ),
  );
}
