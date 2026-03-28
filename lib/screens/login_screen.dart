import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  final void Function(String) onLoginSuccess;
  const LoginScreen({Key? key, required this.onLoginSuccess}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  void _login() async {
    setState(() => _isLoading = true);
    final user = await _authService.signInWithEmailPassword(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );
    setState(() => _isLoading = false);
    
    // Pass everything left of the "@" symbol up to be the mapped username, or fallback to CHAMP
    final emailPrefix = _emailController.text.split('@').first.toUpperCase();
    widget.onLoginSuccess(emailPrefix.isNotEmpty ? emailPrefix : 'CHAMP');
  }

  void _googleLogin() async {
    setState(() => _isLoading = true);
    await _authService.signInWithGoogle();
    setState(() => _isLoading = false);
    
    // Explicitly pass Google username prototype proxy
    widget.onLoginSuccess('GYM BRO');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.bolt, size: 80, color: Color(0xFFB3E600)),
              const SizedBox(height: 16),
              const Text(
                'WELCOME BACK',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'LOG IN TO CONTINUE YOUR GAINS',
                style: TextStyle(color: Color(0xFFA1A1AA), fontWeight: FontWeight.bold, letterSpacing: 1.0),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              _buildTextField(_emailController, 'EMAIL', Icons.email_outlined),
              const SizedBox(height: 16),
              _buildTextField(_passwordController, 'PASSWORD', Icons.lock_outline, obscureText: true),
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB3E600),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: _isLoading ? null : _login,
                child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                    : const Text('LOG IN', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)),
              ),
              const SizedBox(height: 24),
              Row(
                children: const [
                  Expanded(child: Divider(color: Color(0xFF27272A))),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('OR', style: TextStyle(color: Color(0xFFA1A1AA), fontWeight: FontWeight.bold)),
                  ),
                  Expanded(child: Divider(color: Color(0xFF27272A))),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color(0xFF27272A)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                // Using an alternative simple icon for Google logo approximation
                icon: const Icon(Icons.account_circle_outlined, color: Colors.white, size: 28),
                label: const Text('CONTINUE WITH GOOGLE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                onPressed: _isLoading ? null : _googleLogin,
              ),
              const SizedBox(height: 32),
              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => SignupScreen(onSignupSuccess: widget.onLoginSuccess)));
                },
                child: RichText(
                  text: const TextSpan(
                    text: 'DON\'T HAVE AN ACCOUNT? ',
                    style: TextStyle(color: Color(0xFFA1A1AA), fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(
                        text: 'SIGN UP',
                        style: TextStyle(color: Color(0xFFB3E600), fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool obscureText = false}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF52525B)),
        prefixIcon: Icon(icon, color: const Color(0xFFA1A1AA)),
        filled: true,
        fillColor: const Color(0xFF18181B), // Zinc-900
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFB3E600))),
      ),
    );
  }
}
