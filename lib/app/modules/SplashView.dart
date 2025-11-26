import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/SplashController.dart';
import '../widgets/loading_widget.dart';


class SplashView extends GetView<SplashController> {
  const SplashView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(70),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback widget if logo image is not found
                    return Icon(
                      Icons.local_shipping,
                      size: 60,
                      color: Theme.of(context).primaryColor,
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 40),

            // App Name
            Text(
              'سائق البضائع',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),

            const SizedBox(height: 60),

            // Loading Widget
            const LoadingWidget(
              color: Colors.white,
              message: 'جاري التحميل...',
            ),
          ],
        ),
      ),
    );
  }
}