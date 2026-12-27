import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/glass.dart';
import '../../core/widgets/primary_button.dart';

class PaymentSuccessScreen extends StatefulWidget {
  const PaymentSuccessScreen({super.key});

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final esimId =
        GoRouterState.of(context).uri.queryParameters['esimId'] ?? 'demo';

    return HomeSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                ScaleTransition(
                  scale: _scale,
                  child: const Image(
                    image: AssetImage('assets/images/app_logo.png'),
                    width: 110,
                    height: 110,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Your eSIM is ready!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text(
                  'Install it now to stay connected when you land.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                ),
                const Spacer(),
                PrimaryButton(
                  label: 'Install Now',
                  icon: Icons.qr_code_2,
                  onPressed: () => context.go('/install/$esimId'),
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'Go to My eSIMs',
                  onPressed: () => context.go('/esims'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
