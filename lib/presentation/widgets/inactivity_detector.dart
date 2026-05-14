import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gestion_archive/presentation/cubit/auth/auth_cubit.dart';
import 'package:provider/provider.dart';

class InactivityDetector extends StatefulWidget {
  final Widget child;
  final Duration inactivityDuration;
  const InactivityDetector({
    super.key,
    required this.child,
    this.inactivityDuration = const Duration(minutes: 60),
  });

  @override
  State<InactivityDetector> createState() => _InactivityDetectorState();
}

class _InactivityDetectorState extends State<InactivityDetector> {
  Timer? _inactivityTimer;

  @override
  void initState() {
    super.initState();
    _startInactivityTimer();
  }

  void _startInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(widget.inactivityDuration, () {
      context.read<AuthCubit>().loggedOut();
    });
  }

  void _resetTimer() {
    _startInactivityTimer();
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _resetTimer,
      onPanDown: (_) => _resetTimer(),
      onPanUpdate: (_) => _resetTimer(),
      child: Listener(
        onPointerDown: (_) => _resetTimer(),
        onPointerMove: (_) => _resetTimer(),
        child: widget.child,
      ),
    );
  }
}
