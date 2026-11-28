import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/providers.dart';
import 'services/notifications.dart';
import 'theme/tokens.dart';
import 'ui/home_screen.dart';

class OiyaApp extends ConsumerStatefulWidget {
  const OiyaApp({super.key});

  @override
  ConsumerState<OiyaApp> createState() => _OiyaAppState();
}

class _OiyaAppState extends ConsumerState<OiyaApp> {
  StreamSubscription<String>? _taps;

  @override
  void initState() {
    super.initState();
    _taps = Notifications.taps.stream.listen(_open);
    final launch = Notifications.launchPayload;
    if (launch != null) {
      Notifications.launchPayload = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _open(launch));
    }
  }

  void _open(String id) => ref.read(pendingOiyaProvider.notifier).state = id;

  @override
  void dispose() {
    _taps?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'oiya',
      debugShowCheckedModeBanner: false,
      theme: OiyaTheme.light(),
      darkTheme: OiyaTheme.dark(),
      themeMode: ThemeMode.system,
      builder: (context, child) {
        final colors = OiyaColors.of(context);
        final icons = Theme.of(context).brightness == Brightness.dark ? Brightness.light : Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: colors.canvas,
            statusBarIconBrightness: icons,
            systemNavigationBarColor: colors.canvas,
            systemNavigationBarIconBrightness: icons,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const HomeScreen(),
    );
  }
}
