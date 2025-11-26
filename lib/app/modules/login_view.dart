import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/login_controller.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 60),

              // Logo and Title Section
              _buildHeader(theme),

              const SizedBox(height: 50),

              // Login Form
              _buildLoginForm(controller, theme),

              const SizedBox(height: 30),

              // Register Link
              _buildRegisterLink(controller, theme),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      children: [
        // App Logo
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary,
                theme.colorScheme.primary.withOpacity(0.8)
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(
            Icons.local_shipping,
            size: 60,
            color: theme.colorScheme.onPrimary,
          ),
        ),

        const SizedBox(height: 24),

        // Welcome Text
        Text(
          'مرحباً بك',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onBackground,
          ),
          textDirection: TextDirection.rtl,
        ),

        const SizedBox(height: 8),

        Text(
          'سجل دخولك للمتابعة',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }

  Widget _buildLoginForm(LoginController controller, ThemeData theme) {
    return Form(
      key: controller.formKey,
      child: Column(
        children: [
          // Email Field
          _buildEmailField(controller, theme),

          const SizedBox(height: 20),

          // Password Field
          _buildPasswordField(controller, theme),

          const SizedBox(height: 16),

          // Remember Me & Forgot Password Row
          _buildRememberAndForgotRow(controller, theme),

          const SizedBox(height: 30),

          // Login Button
          _buildLoginButton(controller, theme),
        ],
      ),
    );
  }

  Widget _buildEmailField(LoginController controller, ThemeData theme) {
    return TextFormField(
      controller: controller.emailController,
      validator: controller.validateEmail,
      keyboardType: TextInputType.emailAddress,
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        labelText: 'البريد الإلكتروني',
        hintText: 'example@email.com',
        prefixIcon: Icon(
          Icons.email,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildPasswordField(LoginController controller, ThemeData theme) {
    return Obx(() => TextFormField(
      controller: controller.passwordController,
      validator: controller.validatePassword,
      obscureText: controller.isPasswordHidden.value,
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        labelText: 'كلمة المرور',
        hintText: '••••••••',
        prefixIcon: Icon(
          Icons.lock,
          color: theme.colorScheme.primary,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            controller.isPasswordHidden.value
                ? Icons.visibility_off
                : Icons.visibility,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          onPressed: controller.togglePasswordVisibility,
        ),
      ),
    ));
  }

  Widget _buildRememberAndForgotRow(LoginController controller, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Remember Me
        Obx(() => Row(
          children: [
            Checkbox(
              value: controller.rememberMe.value,
              onChanged: controller.toggleRememberMe,
              activeColor: theme.colorScheme.primary,
            ),
            Text(
              'تذكرني',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textDirection: TextDirection.rtl,
            ),
          ],
        )),

        // Forgot Password
        TextButton(
          onPressed: controller.forgotPassword,
          child: Text(
            'نسيت كلمة المرور؟',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.w500,
            ),
            textDirection: TextDirection.rtl,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginButton(LoginController controller, ThemeData theme) {
    return Obx(() => SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: controller.isLoading.value ? null : controller.login,
        child: controller.isLoading.value
            ? SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.onPrimary,
            ),
          ),
        )
            : Text(
          'تسجيل الدخول',
          style: theme.elevatedButtonTheme.style?.textStyle?.resolve({})?.copyWith(
            color: theme.colorScheme.onPrimary,
          ),
          textDirection: TextDirection.rtl,
        ),
      ),
    ));
  }

  Widget _buildRegisterLink(LoginController controller, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'ليس لديك حساب؟ ',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textDirection: TextDirection.rtl,
        ),
        TextButton(
          onPressed: controller.goToRegister,
          child: Text(
            'إنشاء حساب جديد',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.bold,
            ),
            textDirection: TextDirection.rtl,
          ),
        ),
      ],
    );
  }
}