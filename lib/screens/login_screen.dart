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
  
  bool _isLoginTab = true; // toggle between Login and Signup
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
      setState(() {
        _isLoading = true;
      });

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
        setState(() {
          _isLoading = false;
        });

        if (success) {
          // Navigate to main navigation screen
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const MainNavigation()),
          );
        } else {
          // Show elegant error dialog or snackbar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Authentication failed. Please verify credentials.',
                style: AppStyles.bodySans(color: AppColors.softWhite),
              ),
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
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.warmCream,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 28,
            bottom: MediaQuery.of(context).viewInsets.bottom + 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RESTORE ACCESS',
                style: AppStyles.bodySans(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.mutedGray,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Reset Password',
                style: AppStyles.titleSerif(fontSize: 22),
              ),
              const SizedBox(height: 12),
              Text(
                'Enter your account email below. We will dispatch instructions to restore your journey access.',
                style: AppStyles.bodySans(fontSize: 13, color: AppColors.mutedGray),
              ),
              const SizedBox(height: 20),
              
              // Email Input Field
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  borderRadius: AppStyles.radiusMd,
                  border: Border.all(color: AppColors.softSage.withOpacity(0.5)),
                ),
                child: Center(
                  child: TextField(
                    controller: resetEmailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Enter your email address',
                      hintStyle: AppStyles.bodySans(color: AppColors.mutedGray.withOpacity(0.5), fontSize: 13),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    style: AppStyles.bodySans(fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancel',
                      style: AppStyles.bodySans(color: AppColors.mutedGray, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      final email = resetEmailController.text.trim();
                      if (email.isEmpty || !email.contains('@')) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Please enter a valid email address.', style: AppStyles.bodySans(color: AppColors.softWhite)),
                            backgroundColor: AppColors.terracotta,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Password reset instructions sent to $email.',
                            style: AppStyles.bodySans(color: AppColors.softWhite),
                          ),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sageGreen,
                      foregroundColor: AppColors.softWhite,
                      elevation: 0,
                      shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    child: Text(
                      'Reset Password',
                      style: AppStyles.bodySans(color: AppColors.softWhite, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Travel Imagery
          Opacity(
            opacity: 0.15,
            child: Image.asset(
              'assets/images/auth_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          
          // Outer Scroll View to handle keyboard overflow
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  const GlobeTrotterLogo(
                    fontSize: 22,
                    iconSize: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isLoginTab 
                        ? 'Sign in to access your curated journeys.'
                        : 'Begin planning. Let’s wander the world.',
                    style: AppStyles.bodySans(
                      fontSize: 14,
                      color: AppColors.mutedGray,
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // Premium Tabbed Switcher (Segmented style control)
                  Container(
                    height: 50,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.softSage.withOpacity(0.4),
                      borderRadius: AppStyles.radiusMd,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _isLoginTab = true),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _isLoginTab ? AppColors.softWhite : Colors.transparent,
                                borderRadius: AppStyles.radiusSm,
                                boxShadow: _isLoginTab ? AppStyles.shadowSoft : null,
                              ),
                              child: Text(
                                'Login',
                                style: AppStyles.bodySans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _isLoginTab ? AppColors.deepForest : AppColors.mutedGray,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _isLoginTab = false),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: !_isLoginTab ? AppColors.softWhite : Colors.transparent,
                                borderRadius: AppStyles.radiusSm,
                                boxShadow: !_isLoginTab ? AppStyles.shadowSoft : null,
                              ),
                              child: Text(
                                'Register',
                                style: AppStyles.bodySans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: !_isLoginTab ? AppColors.deepForest : AppColors.mutedGray,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                  
                  // Input Form
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Email Form Field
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
                            border: const OutlineInputBorder(
                              borderRadius: AppStyles.radiusMd,
                              borderSide: BorderSide(color: AppColors.softSage),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius: AppStyles.radiusMd,
                              borderSide: BorderSide(color: AppColors.sageGreen, width: 1.5),
                            ),
                          ),
                          style: AppStyles.bodySans(fontSize: 15, fontWeight: FontWeight.w500),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Enter your email address';
                            if (!val.contains('@')) return 'Enter a valid email address';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        
                        // Password Form Field
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'PASSWORD',
                            labelStyle: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.mutedGray),
                            filled: true,
                            fillColor: AppColors.softWhite,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                color: AppColors.mutedGray,
                                size: 20,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            border: const OutlineInputBorder(
                              borderRadius: AppStyles.radiusMd,
                              borderSide: BorderSide(color: AppColors.softSage),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius: AppStyles.radiusMd,
                              borderSide: BorderSide(color: AppColors.sageGreen, width: 1.5),
                            ),
                          ),
                          style: AppStyles.bodySans(fontSize: 15, fontWeight: FontWeight.w500),
                          validator: (val) {
                            if (val == null || val.isEmpty) return 'Enter your password';
                            if (val.length < 6) return 'Password must be at least 6 characters';
                            return null;
                          },
                        ),
                        
                        // Forgot Password Link (Only shown on Login tab)
                        if (_isLoginTab) ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              onTap: _forgotPassword,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4.0),
                                child: Text(
                                  'Forgot Password?',
                                  style: AppStyles.bodySans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.sageGreen,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        
                        const SizedBox(height: 36),
                        
                        // Primary Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.deepForest,
                              foregroundColor: AppColors.softWhite,
                              shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
                              elevation: 0,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.softWhite),
                                    ),
                                  )
                                : Text(
                                    _isLoginTab ? 'Sign In' : 'Create Account',
                                    style: AppStyles.bodySans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.softWhite,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Editorial bottom note
                        Center(
                          child: Text(
                            'By signing in, you agree to our Terms of Travel.',
                            style: AppStyles.bodySans(
                              fontSize: 11,
                              color: AppColors.mutedGray,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
