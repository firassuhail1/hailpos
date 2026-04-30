import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/controller/auth_controller.dart';
import 'package:pos/widgets/wrapper/auth_wrapper.dart';

class LoginPage extends StatefulWidget {
  final String? kodeToko;

  const LoginPage({Key? key, this.kodeToko}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final AuthController _authController = AuthController();

  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  // Color scheme
  static const Color primaryColor = Color(0xFF00BCD4);
  static const Color backgroundColor = Colors.white;
  static const Color textColor = Color(0xFF424242);
  static const Color lightGreyColor = Color(0xFFEEEEEE);

  @override
  void initState() {
    super.initState();
    _authController.addListener(_onAuthStateChanged);
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthStateChanged);
    _authController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onAuthStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _attemptLogin() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final result = await _authController.login(
      identifier: _identifierController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;

    await _showResponse(result['success'], result['message']);

    if (result['success']) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => AuthWrapper()),
        (route) => false,
      );
    }

    setState(() {
      _authController.setLoading(false);
    });
  }

  Future<void> _showResponse(bool status, String message) async {
    return await Flushbar(
      margin: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(12),
      backgroundColor: status ? Color(0xFF10B981) : Colors.red.shade600,
      icon: Icon(
        status ? Icons.check_circle : Icons.error,
        color: Colors.white,
      ),
      duration: const Duration(seconds: 2),
      messageText: Text(message, style: const TextStyle(color: Colors.white)),
    ).show(context);
  }

  // Helper method untuk mendapatkan responsive values
  double _getResponsiveValue(
    BuildContext context, {
    required double mobile,
    required double tablet,
    required double desktop,
  }) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return mobile;
    if (width < 1024) return tablet;
    return desktop;
  }

  // Helper method untuk mendapatkan max width container
  double _getMaxWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return double.infinity; // Mobile: full width
    if (width < 1024) return 500; // Tablet: 500px
    return 450; // Desktop: 450px
  }

  // Helper method untuk mendapatkan horizontal padding
  double _getHorizontalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return 24.0; // Mobile
    if (width < 1024) return 48.0; // Tablet
    return 24.0; // Desktop (karena sudah ada max width)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: _getMaxWidth(context)),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: _getHorizontalPadding(context),
                    vertical: 24.0,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(),
                      SizedBox(
                        height: _getResponsiveValue(
                          context,
                          mobile: 36,
                          tablet: 48,
                          desktop: 48,
                        ),
                      ),
                      _buildLoginForm(),
                      const SizedBox(height: 20),
                      _buildFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final logoSize = _getResponsiveValue(
      context,
      mobile: 100,
      tablet: 120,
      desktop: 120,
    );

    final titleFontSize = _getResponsiveValue(
      context,
      mobile: 28,
      tablet: 32,
      desktop: 32,
    );

    final subtitleFontSize = _getResponsiveValue(
      context,
      mobile: 16,
      tablet: 18,
      desktop: 18,
    );

    return Column(
      children: [
        Container(
          height: logoSize,
          width: logoSize,
          // padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            // shape: BoxShape.circle,
          ),
          child: Image.asset('assets/logo.png', fit: BoxFit.cover),
        ),
        const SizedBox(height: 24),
        Text(
          'Selamat Datang',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Silahkan login untuk melanjutkan',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: subtitleFontSize,
            color: textColor.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildIdentifierField(),
          SizedBox(
            height: _getResponsiveValue(
              context,
              mobile: 20,
              tablet: 24,
              desktop: 24,
            ),
          ),
          _buildPasswordField(),
          const SizedBox(height: 12),
          _buildForgotPassword(),
          SizedBox(
            height: _getResponsiveValue(
              context,
              mobile: 24,
              tablet: 32,
              desktop: 32,
            ),
          ),
          _buildLoginButton(),
        ],
      ),
    );
  }

  Widget _buildIdentifierField() {
    final fontSize = _getResponsiveValue(
      context,
      mobile: 16,
      tablet: 17,
      desktop: 17,
    );

    return Theme(
      data: Theme.of(context).copyWith(
        textSelectionTheme: const TextSelectionThemeData(
          selectionHandleColor: Colors.cyan,
        ),
      ),
      child: TextFormField(
        controller: _identifierController,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        cursorColor: primaryColor,
        style: TextStyle(fontSize: fontSize),
        decoration: InputDecoration(
          labelText: 'Email / Phone',
          hintText: 'Masukkan email atau no.hp anda',
          prefixIcon: const Icon(Icons.person_outline, color: primaryColor),
          filled: true,
          fillColor: lightGreyColor.withOpacity(0.3),
          contentPadding: EdgeInsets.symmetric(
            vertical: _getResponsiveValue(
              context,
              mobile: 16,
              tablet: 18,
              desktop: 18,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
          labelStyle: TextStyle(
            color: textColor.withOpacity(0.7),
            fontSize: fontSize,
          ),
          floatingLabelStyle: TextStyle(
            color: primaryColor,
            fontSize: fontSize,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Email atau No.Hp tidak boleh kosong';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildPasswordField() {
    final fontSize = _getResponsiveValue(
      context,
      mobile: 16,
      tablet: 17,
      desktop: 17,
    );

    return TextFormField(
      controller: _passwordController,
      obscureText: !_authController.isPasswordVisible,
      textInputAction: TextInputAction.done,
      cursorColor: primaryColor,
      onFieldSubmitted: (_) => _attemptLogin(),
      style: TextStyle(fontSize: fontSize),
      decoration: InputDecoration(
        labelText: 'Password',
        hintText: 'Masukkan password anda',
        prefixIcon: const Icon(Icons.lock_outline, color: primaryColor),
        suffixIcon: IconButton(
          icon: Icon(
            _authController.isPasswordVisible
                ? Icons.visibility
                : Icons.visibility_off,
            color: primaryColor,
          ),
          onPressed: _authController.togglePasswordVisibility,
        ),
        filled: true,
        fillColor: lightGreyColor.withOpacity(0.3),
        contentPadding: EdgeInsets.symmetric(
          vertical: _getResponsiveValue(
            context,
            mobile: 16,
            tablet: 18,
            desktop: 18,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        labelStyle: TextStyle(
          color: textColor.withOpacity(0.7),
          fontSize: fontSize,
        ),
        floatingLabelStyle: TextStyle(color: primaryColor, fontSize: fontSize),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Password tidak boleh kosong';
        }
        return null;
      },
    );
  }

  Widget _buildForgotPassword() {
    final fontSize = _getResponsiveValue(
      context,
      mobile: 14,
      tablet: 15,
      desktop: 15,
    );

    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: () {
          // TODO: Implement forgot password functionality
        },
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
        child: Text(
          'Lupa Password?',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: fontSize),
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    final fontSize = _getResponsiveValue(
      context,
      mobile: 16,
      tablet: 17,
      desktop: 17,
    );

    final verticalPadding = _getResponsiveValue(
      context,
      mobile: 16,
      tablet: 18,
      desktop: 18,
    );

    return ElevatedButton(
      onPressed: _authController.isLoading ? null : _attemptLogin,
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        disabledBackgroundColor: primaryColor.withOpacity(0.5),
        elevation: 2,
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child:
          _authController.isLoading
              ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
              : Text(
                'MASUK',
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
    );
  }

  Widget _buildFooter() {
    final fontSize = _getResponsiveValue(
      context,
      mobile: 12,
      tablet: 13,
      desktop: 13,
    );

    return Column(
      children: [
        SizedBox(
          height: _getResponsiveValue(
            context,
            mobile: 32,
            tablet: 48,
            desktop: 48,
          ),
        ),
        Text(
          'Aplikasi Hailpos',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: fontSize,
            color: textColor.withOpacity(0.5),
          ),
        ),
      ],
    );
  }
}
