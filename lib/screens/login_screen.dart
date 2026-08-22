import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import '../services/storage_service.dart';
import '../widgets/brand_logo.dart';
import 'main_navigation.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoginTab = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      final storage = StorageService();
      bool success;
      if (_isLoginTab) {
        success = await storage.login(email, password);
      } else {
        success = await storage.signup(email, password);
      }
      if (mounted) {
        setState(() => _isLoading = false);
        if (success) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const MainNavigation()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Authentication failed. Please verify credentials.', style: AppStyles.bodySans(color: AppColors.softWhite)),
              backgroundColor: AppColors.terracotta,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
            ),
          );
        }
      }
    }
  }

  void _forgotPassword() {
    final TextEditingController resetEmailController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.softWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 28, 24, MediaQuery.of(context).viewInsets.bottom + 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reset Password', style: AppStyles.titleSerif(fontSize: 22)),
              const SizedBox(height: 8),
              Text('Enter your email and we will send you a reset link.', style: AppStyles.bodySans(fontSize: 13, color: AppColors.mutedGray)),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(color: AppColors.warmCream, borderRadius: AppStyles.radiusMd, border: Border.all(color: AppColors.softSage)),
                child: TextField(
                  controller: resetEmailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'Your email address',
                    hintStyle: AppStyles.bodySans(color: AppColors.mutedGray.withOpacity(0.6)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  style: AppStyles.bodySans(fontSize: 14),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Cancel', style: AppStyles.bodySans(color: AppColors.mutedGray, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      final email = resetEmailController.text.trim();
                      if (email.isEmpty || !email.contains('@')) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Please enter a valid email address.', style: AppStyles.bodySans(color: AppColors.softWhite)), backgroundColor: AppColors.terracotta, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd)),
                        );
                        return;
                      }
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Password reset instructions sent to $email.', style: AppStyles.bodySans(color: AppColors.softWhite)), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd)),
                      );
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.sageGreen, foregroundColor: AppColors.softWhite, elevation: 0, shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
                    child: Text('Reset Password', style: AppStyles.bodySans(color: AppColors.softWhite, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Shared Auth Form Panel ─────────────────────────────────────────────────
  Widget _buildAuthForm({bool compact = false}) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tab switcher
          Container(
            height: 50,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: AppColors.softSage.withOpacity(0.4), borderRadius: AppStyles.radiusMd),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isLoginTab = true),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: _isLoginTab ? AppColors.softWhite : Colors.transparent, borderRadius: AppStyles.radiusSm, boxShadow: _isLoginTab ? AppStyles.shadowSoft : null),
                      child: Text('Login', style: AppStyles.bodySans(fontSize: 14, fontWeight: FontWeight.w600, color: _isLoginTab ? AppColors.deepForest : AppColors.mutedGray)),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isLoginTab = false),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: !_isLoginTab ? AppColors.softWhite : Colors.transparent, borderRadius: AppStyles.radiusSm, boxShadow: !_isLoginTab ? AppStyles.shadowSoft : null),
                      child: Text('Register', style: AppStyles.bodySans(fontSize: 14, fontWeight: FontWeight.w600, color: !_isLoginTab ? AppColors.deepForest : AppColors.mutedGray)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'EMAIL ADDRESS',
              labelStyle: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.mutedGray),
              hintText: 'explorer@globetrotter.com',
              hintStyle: AppStyles.bodySans(fontSize: 14, color: AppColors.mutedGray.withOpacity(0.5)),
              filled: true,
              fillColor: AppColors.softWhite,
              border: const OutlineInputBorder(borderRadius: AppStyles.radiusMd, borderSide: BorderSide(color: AppColors.softSage)),
              focusedBorder: const OutlineInputBorder(borderRadius: AppStyles.radiusMd, borderSide: BorderSide(color: AppColors.sageGreen, width: 1.5)),
            ),
            style: AppStyles.bodySans(fontSize: 15, fontWeight: FontWeight.w500),
            validator: (val) {
              if (val == null || val.trim().isEmpty) return 'Enter your email address';
              if (!val.contains('@')) return 'Enter a valid email address';
              return null;
            },
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'PASSWORD',
              labelStyle: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.mutedGray),
              filled: true,
              fillColor: AppColors.softWhite,
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: AppColors.mutedGray, size: 20),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              border: const OutlineInputBorder(borderRadius: AppStyles.radiusMd, borderSide: BorderSide(color: AppColors.softSage)),
              focusedBorder: const OutlineInputBorder(borderRadius: AppStyles.radiusMd, borderSide: BorderSide(color: AppColors.sageGreen, width: 1.5)),
            ),
            style: AppStyles.bodySans(fontSize: 15, fontWeight: FontWeight.w500),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Enter your password';
              if (val.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          if (_isLoginTab) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: _forgotPassword,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Text('Forgot Password?', style: AppStyles.bodySans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.sageGreen)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.deepForest, foregroundColor: AppColors.softWhite, shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd), elevation: 0),
              child: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation<Color>(AppColors.softWhite)))
                  : Text(_isLoginTab ? 'Sign In' : 'Create Account', style: AppStyles.bodySans(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.softWhite, letterSpacing: 0.5)),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text('By signing in, you agree to our Terms of Travel.', style: AppStyles.bodySans(fontSize: 11, color: AppColors.mutedGray)),
          ),
        ],
      ),
    );
  }

  // ── Mobile Layout ──────────────────────────────────────────────────────────
  Widget _buildMobile() {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(opacity: 0.15, child: Image.asset('assets/images/auth_bg.png', fit: BoxFit.cover)),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  const GlobeTrotterLogo(fontSize: 22, iconSize: 32),
                  const SizedBox(height: 8),
                  Text(
                    _isLoginTab ? 'Sign in to access your curated journeys.' : 'Begin planning. Let\'s wander the world.',
                    style: AppStyles.bodySans(fontSize: 14, color: AppColors.mutedGray),
                  ),
                  const SizedBox(height: 40),
                  _buildAuthForm(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Desktop Layout ─────────────────────────────────────────────────────────
  Widget _buildDesktop() {
    return Scaffold(
      body: Row(
        children: [
          // Left: Cinematic image panel
          Expanded(
            flex: 55,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset('assets/images/amalfi.png', fit: BoxFit.cover),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, AppColors.deepForest.withOpacity(0.85)],
                    ),
                  ),
                ),
                Positioned(
                  left: 40,
                  right: 40,
                  bottom: 60,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const GlobeTrotterLogo(iconSize: 36, fontSize: 16, color: AppColors.softWhite, showText: true, horizontal: true),
                      const SizedBox(height: 24),
                      Text(
                        'Your World.\nYour Journey.',
                        style: AppStyles.titleSerif(fontSize: 44, color: AppColors.softWhite, height: 1.2),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Craft extraordinary travel experiences with precision, elegance, and a touch of wanderlust.',
                        style: AppStyles.bodySans(fontSize: 16, color: AppColors.softWhite.withOpacity(0.8), height: 1.6),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          _buildStatChip('120+', 'Destinations'),
                          const SizedBox(width: 16),
                          _buildStatChip('50K+', 'Journeys Planned'),
                          const SizedBox(width: 16),
                          _buildStatChip('4.9★', 'Explorer Rating'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Right: Auth panel
          Expanded(
            flex: 45,
            child: Container(
              color: AppColors.warmCream,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 56.0, vertical: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 40),
                    Text(
                      _isLoginTab ? 'Welcome back,' : 'Start your journey,',
                      style: AppStyles.titleSerif(fontSize: 32),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isLoginTab ? 'Sign in to access your curated journeys.' : 'Create your account and wander the world.',
                      style: AppStyles.bodySans(fontSize: 14, color: AppColors.mutedGray),
                    ),
                    const SizedBox(height: 40),
                    _buildAuthForm(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppStyles.titleSerif(fontSize: 20, color: AppColors.softWhite, fontWeight: FontWeight.w700)),
        Text(label, style: AppStyles.bodySans(fontSize: 11, color: AppColors.softWhite.withOpacity(0.7))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth >= 900) return _buildDesktop();
    return _buildMobile();
  }
}
