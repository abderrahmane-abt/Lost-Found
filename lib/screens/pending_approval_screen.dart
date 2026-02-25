import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../theme/app_theme.dart';

class PendingApprovalScreen extends StatefulWidget {
  final String postId;
  const PendingApprovalScreen({super.key, required this.postId});

  @override
  State<PendingApprovalScreen> createState() => _PendingApprovalScreenState();
}

class _PendingApprovalScreenState extends State<PendingApprovalScreen> {
  late Timer _timer;
  int _countdown = 8;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        _timer.cancel();
        _simulateAdminApproval();
      }
    });
  }

  void _simulateAdminApproval() {
    if (!mounted) return;
    // FIX: Changed from approvePost to updatePostStatus
    context.read<PostProvider>().updatePostStatus(widget.postId, 'approved');
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Votre publication a été approuvée !'),
        backgroundColor: AppColors.found,
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('En attente')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.0),
              child: Text(
                'Votre publication est en attente d\'approbation.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text('Approbation automatique dans: $_countdown secondes', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}