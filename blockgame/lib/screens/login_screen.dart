import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';

/// Login/Register screen — shown before the game.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _nicknameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isRegister = false;
  bool _isLoading = false;
  String? _error;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _animCtrl.forward();

    // Check if already logged in
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryAutoLogin());
  }

  Future<void> _tryAutoLogin() async {
    final game = context.read<GameController>();
    if (game.playerId != null) {
      _goToGame();
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _nicknameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _goToGame() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  Future<void> _submit() async {
    final name = _nicknameCtrl.text.trim();
    final pass = _passwordCtrl.text.trim();

    if (name.length < 2) {
      setState(() => _error = 'Nickname ít nhất 2 ký tự');
      return;
    }
    if (pass.length < 4) {
      setState(() => _error = 'Mật khẩu ít nhất 4 ký tự');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final game = context.read<GameController>();
    final error = _isRegister
        ? await game.registerPlayer(name, pass)
        : await game.loginPlayer(name, pass);

    if (!mounted) return;

    if (error == null) {
      _goToGame();
    } else {
      setState(() {
        _isLoading = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo / Title
                    const Text('🧩', style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 12),
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          Color(0xFFFFD54F),
                          Color(0xFFFFB300),
                          Color(0xFFFFA000),
                        ],
                      ).createShader(bounds),
                      child: const Text(
                        'WOOD BLOCK PUZZLE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: AppTheme.woodPanelDecoration,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _isRegister ? 'Đăng Ký' : 'Đăng Nhập',
                            style: const TextStyle(
                              color: AppTheme.textAccent,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Nickname
                          _buildInput(
                            controller: _nicknameCtrl,
                            hint: 'Nickname',
                            icon: Icons.person_rounded,
                          ),
                          const SizedBox(height: 14),

                          // Password
                          _buildInput(
                            controller: _passwordCtrl,
                            hint: 'Mật khẩu',
                            icon: Icons.lock_rounded,
                            obscure: true,
                          ),
                          const SizedBox(height: 8),

                          // Error
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                '❌ $_error',
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 13,
                                ),
                              ),
                            ),

                          const SizedBox(height: 8),

                          // Submit button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.textAccent,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.black,
                                      ),
                                    )
                                  : Text(
                                      _isRegister ? 'Đăng Ký' : 'Đăng Nhập',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Toggle mode
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _isRegister = !_isRegister;
                                _error = null;
                              });
                            },
                            child: Text(
                              _isRegister
                                  ? 'Đã có tài khoản? Đăng nhập'
                                  : 'Chưa có tài khoản? Đăng ký',
                              style: const TextStyle(
                                color: AppTheme.textAccent,
                                fontSize: 14,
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
          ),
        ),
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: AppTheme.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.textSecondary),
        hintStyle: TextStyle(
          color: AppTheme.textSecondary.withValues(alpha: 0.6),
        ),
        filled: true,
        fillColor: AppTheme.backgroundDark.withValues(alpha: 0.5),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppTheme.dividerColor),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppTheme.textAccent, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      onSubmitted: (_) => _submit(),
    );
  }
}
