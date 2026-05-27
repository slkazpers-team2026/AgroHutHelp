import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../controllers/auth_controller.dart';
import 'login_view.dart';
import 'pending_approval_view.dart';
import '../../farm_management/views/farmer_dashboard.dart';
import '../../farm_management/views/consultant_dashboard.dart';

class AuthChecker extends ConsumerWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return const LoginView();
        }
        if (user.role == 'consultant') {
          if (!user.isApproved) {
            return const PendingApprovalView();
          }
          return const ConsultantDashboard();
        } else {
          return const FarmerDashboard();
        }
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) {
        if (FirebaseAuth.instance.currentUser == null) {
          return const LoginView();
        }
        return Scaffold(
          body: Center(child: Text('Error: $error')),
        );
      },
    );
  }
}
