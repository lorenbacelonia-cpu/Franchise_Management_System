import 'package:flutter/material.dart';
import 'auth_service.dart'; // Import natin ang database logic
import 'register_admin_page.dart';
import 'admin_dashboard_page.dart';

class LoginAdminPage extends StatefulWidget {
  const LoginAdminPage({super.key});

  @override
  State<LoginAdminPage> createState() => _LoginAdminPageState();
}

class _LoginAdminPageState extends State<LoginAdminPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Mga Controllers para makuha ang in-input ng user
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false; // Indicator kung nagve-verify na sa Supabase

  // Function para sa Login Logic
  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return; //

    setState(() => _isLoading = true); //

    final authService = AuthService(); //
    
    // Tinatawag ang login function sa auth_service.dart
    final error = await authService.loginAdmin( //
      email: _emailController.text.trim(), //
      password: _passwordController.text.trim(), //
    );

    if (!mounted) return;
    setState(() => _isLoading = false); //

    if (error == null) {
      // Success! Didiretso na sa Dashboard
      Navigator.pushReplacement( //
        context, //
        MaterialPageRoute(builder: (context) => const AdminDashboardPage()), //
      );
    } else {
      // Error (halimbawa: Invalid credentials)
      ScaffoldMessenger.of(context).showSnackBar( //
        SnackBar( //
          content: Text(error), //
          backgroundColor: Colors.red, //
        ),
      );
    }
  }

  // Modern bottom sheet para sa Forgot Password gamit ang AuthService
  void _showForgotPasswordSheet() {
    final resetEmailController = TextEditingController();
    final sheetFormKey = GlobalKey<FormState>();
    bool isSending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: EdgeInsets.only(
            top: 32,
            left: 40,
            right: 40,
            bottom: MediaQuery.of(context).viewInsets.bottom + 40,
          ),
          child: Form(
            key: sheetFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Reset Password',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter your administrative email to receive a password reset link.',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                const SizedBox(height: 24),
                _buildInputField(
                  label: 'EMAIL ADDRESS',
                  hint: 'admin@franchise.gov.ph',
                  icon: Icons.mail_outline,
                  controller: resetEmailController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email address';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isSending
                        ? null
                        : () async {
                            if (!sheetFormKey.currentState!.validate()) return;
                            
                            setSheetState(() => isSending = true);
                            
                            final authService = AuthService();
                            final error = await authService.resetPassword(
                              email: resetEmailController.text.trim(),
                            );
                            
                            if (!context.mounted) return;
                            setSheetState(() => isSending = false);
                            
                            Navigator.pop(context); // Isara ang sheet
                            
                            if (error == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('A password reset link has been sent to your email.'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(error),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F1424),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            'Send Reset Link',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Upang maiwasan ang memory leaks
    _emailController.dispose(); //
    _passwordController.dispose(); //
    super.dispose(); //
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, //
      body: Row( //
        children: [ //
          // ================= KALIWANG BAHAGI (DARK BLUE SIDE PANEL) =================
          Expanded( //
            flex: 4, //
            child: Container( //
              color: const Color(0xFF0A0E1A), //
              child: Stack( //
                children: [ //
                  Positioned.fill( //
                    child: Opacity( //
                      opacity: 0.05, //
                      child: GridView.builder( //
                        physics: const NeverScrollableScrollPhysics(), //
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount( //
                          crossAxisCount: 20, //
                          mainAxisSpacing: 10, //
                          crossAxisSpacing: 10, //
                        ), //
                        itemCount: 400, //
                        itemBuilder: (context, index) => Container( //
                          decoration: const BoxDecoration( //
                            color: Colors.white, //
                            shape: BoxShape.circle, //
                          ), //
                        ), //
                      ), //
                    ), //
                  ), //
                  SafeArea( //
                    child: SingleChildScrollView( //
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24), //
                      child: ConstrainedBox( //
                        constraints: BoxConstraints( //
                          minHeight: MediaQuery.of(context).size.height - 48, //
                        ), //
                        child: Column( //
                          crossAxisAlignment: CrossAxisAlignment.start, //
                          mainAxisAlignment: MainAxisAlignment.spaceBetween, //
                          children: [ //
                            Container( //
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), //
                              decoration: BoxDecoration( //
                                border: Border.all(color: Colors.greenAccent), //
                                borderRadius: BorderRadius.circular(20), //
                              ), //
                              child: const Row( //
                                mainAxisSize: MainAxisSize.min, //
                                children: [ //
                                  Icon(Icons.security, color: Colors.greenAccent, size: 16), //
                                  SizedBox(width: 8), //
                                  Text( //
                                    'ADMIN ACCESS', //
                                    style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold), //
                                  ), //
                                ], //
                              ), //
                            ), //
                            Padding( //
                              padding: const EdgeInsets.symmetric(vertical: 40), //
                              child: Center( //
                                child: Column( //
                                  mainAxisSize: MainAxisSize.min, //
                                  children: [ //
                                    Container( //
                                      padding: const EdgeInsets.all(20), //
                                      decoration: BoxDecoration( //
                                        shape: BoxShape.circle, //
                                        // ignore: deprecated_member_use
                                        border: Border.all(color: Colors.greenAccent.withOpacity(0.5)), //
                                      ), //
                                      child: const Icon(Icons.shield_outlined, color: Colors.greenAccent, size: 48), //
                                    ), //
                                    const SizedBox(height: 24), //
                                    const Text( //
                                      'TRD Tabaco City', //
                                      textAlign: TextAlign.center, //
                                      style: TextStyle( //
                                        color: Colors.white, //
                                        fontSize: 28, //
                                        fontWeight: FontWeight.bold, //
                                        height: 1.2, //
                                      ), //
                                    ), //
                                    const SizedBox(height: 8), //
                                    Text( //
                                      'Franchise Management with Verifier for\nTransportation Regulation Division', //
                                      textAlign: TextAlign.center, //
                                      style: TextStyle(color: Colors.grey[400], fontSize: 13), //
                                    ), //
                                    const SizedBox(height: 40), //
                                    _buildFeatureCard(Icons.grid_view_rounded, 'Dashboard', 'System overview & analytics'), //
                                    const SizedBox(height: 16), //
                                    _buildFeatureCard(Icons.people_alt_outlined, 'Operators', 'Manage franchise holders'), //
                                    const SizedBox(height: 16), //
                                    _buildFeatureCard(Icons.assignment_outlined, 'Records', 'Verify & audit documents'), //
                                  ], //
                                ), //
                              ), //
                            ), //
                            Text( //
                              '© 2026 Franchise Management Authority — Internal Use Only', //
                              style: TextStyle(color: Colors.grey[600], fontSize: 12), //
                            ), //
                          ], //
                        ), //
                      ), //
                    ), //
                  ), //
                ], //
              ), //
            ), //
          ), //

          // ================= KANAN BAHAGI (SIGN IN FORM) =================
          Expanded( //
            flex: 5, //
            child: SingleChildScrollView( //
              padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 40), //
              child: Form( //
                key: _formKey, // Form key para sa input validations
                child: Column( //
                  crossAxisAlignment: CrossAxisAlignment.start, //
                  children: [ //
                    Container( //
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), //
                      decoration: BoxDecoration( //
                        color: Colors.amber[50], //
                        borderRadius: BorderRadius.circular(12), //
                      ), //
                      child: Text( //
                        '• RESTRICTED ACCESS', //
                        style: TextStyle(color: Colors.amber[800], fontSize: 11, fontWeight: FontWeight.bold), //
                      ), //
                    ), //
                    const SizedBox(height: 16), //
                    const Text( //
                      'Administrator Sign In', //
                      style: TextStyle(color: Colors.black, fontSize: 32, fontWeight: FontWeight.bold), //
                    ), //
                    const SizedBox(height: 8), //
                    Text( //
                      'Enter your credentials to access the admin dashboard.', //
                      style: TextStyle(color: Colors.grey[600], fontSize: 14), //
                    ), //
                    const SizedBox(height: 32), //

                    _buildInputField( //
                      label: 'EMAIL ADDRESS', //
                      hint: 'admin@franchise.gov.ph', //
                      icon: Icons.mail_outline, //
                      controller: _emailController, //
                      validator: (value) { //
                        if (value == null || value.trim().isEmpty) { //
                          return 'Please enter your email address'; //
                        } //
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) { //
                          return 'Please enter a valid email address'; //
                        } //
                        return null; //
                      }, //
                    ), //
                    const SizedBox(height: 20), //
                    
                    _buildInputField( //
                      label: 'PASSWORD', //
                      hint: 'Enter your password', //
                      icon: Icons.lock_outline, //
                      isPassword: true, //
                      obscureText: _obscurePassword, //
                      controller: _passwordController, //
                      onSuffixTap: () => setState(() => _obscurePassword = !_obscurePassword), //
                      validator: (value) { //
                        if (value == null || value.isEmpty) { //
                          return 'Please enter your password'; //
                        } //
                        return null; //
                      }, //
                    ), //
                    const SizedBox(height: 16), //

                    Align( //
                      alignment: Alignment.centerRight, //
                      child: GestureDetector( //
                        onTap: _showForgotPasswordSheet, // Gumagana na sa AuthService
                        child: Text( //
                          'Forgot password?', //
                          style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500), //
                        ), //
                      ), //
                    ), //
                    const SizedBox(height: 24), //

                    SizedBox( //
                      width: double.infinity, //
                      height: 50, //
                      child: ElevatedButton( //
                        onPressed: _isLoading ? null : _handleLogin, //
                        style: ElevatedButton.styleFrom( //
                          backgroundColor: const Color(0xFF0F1424), //
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), //
                        ), //
                        child: _isLoading //
                            ? const SizedBox( //
                                width: 20, //
                                height: 20, //
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2), //
                              ) //
                            : const Text( //
                                'Sign In as Administrator', //
                                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold), //
                              ), //
                      ), //
                    ), //
                    const SizedBox(height: 24), //

                    const Row( //
                      children: [ //
                        Expanded(child: Divider()), //
                        Padding( //
                          padding: EdgeInsets.symmetric(horizontal: 16), //
                          child: Text('admin portal', style: TextStyle(color: Colors.grey, fontSize: 12)), //
                        ), //
                        Expanded(child: Divider()), //
                      ], //
                    ), //
                    const SizedBox(height: 24), //

                    Center( //
                      child: Row( //
                        mainAxisAlignment: MainAxisAlignment.center, //
                        children: [ //
                          Text('Need an admin account? ', style: TextStyle(color: Colors.grey[600])), //
                          GestureDetector( //
                            onTap: () { //
                              Navigator.pushReplacement( //
                                context, //
                                MaterialPageRoute(builder: (context) => const RegisterAdminPage()), //
                              ); //
                            }, //
                            child: const Text( //
                              'Register here', //
                              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold), //
                            ), //
                          ), //
                        ], //
                      ), //
                    ), //
                    const SizedBox(height: 24), //
                  ], //
                ), //
              ), //
            ), //
          ), //
        ], //
      ), //
    );
  }

  Widget _buildFeatureCard(IconData icon, String title, String subtitle) {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        // ignore: deprecated_member_use
        // ignore: deprecated_member_use
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: Colors.greenAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.greenAccent),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required String? Function(String?) validator,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onSuffixTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey[800], fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefixIcon: Icon(icon, color: Colors.grey[600]),
            suffixIcon: isPassword
                ? GestureDetector(
                    onTap: onSuffixTap,
                    child: Icon(
                      obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      color: Colors.grey[600],
                    ),
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
          ),
        ),
      ],
    );
  }
}