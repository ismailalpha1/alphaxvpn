
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vpn_app/Constant.dart';

class CountDownTimer extends StatefulWidget {
  final bool startTimer;

  const CountDownTimer({
    super.key,
    required this.startTimer,
  });

  @override
  State<CountDownTimer> createState() => CountDownTimerState();
}

class CountDownTimerState extends State<CountDownTimer> {
  Duration _duration = Duration.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    if (widget.startTimer) {
      _startTimer();
    }
  }

  void _startTimer() {
    // Prevent multiple timers from running simultaneously.
    if (_timer != null) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _duration += const Duration(seconds: 1);
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;

    if (_duration != Duration.zero) {
      setState(() {
        _duration = Duration.zero;
      });
    }
  }

  @override
  void didUpdateWidget(covariant CountDownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.startTimer && !oldWidget.startTimer) {
      _startTimer();
    } else if (!widget.startTimer && oldWidget.startTimer) {
      _stopTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String twoDigit(int n) => n.toString().padLeft(2, '0');

    final hours = twoDigit(_duration.inHours);
    final minutes = twoDigit(_duration.inMinutes.remainder(60));
    final seconds = twoDigit(_duration.inSeconds.remainder(60));

    return Text(
      '$hours:$minutes:$seconds',
      style: boldStyle,
    );
  }
}
