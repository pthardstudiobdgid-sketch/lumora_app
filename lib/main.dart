import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gal/gal.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => CustomizationProvider(),
      child: const LumoraApp(),
    ),
  );
}

// ============================================================================
// 1. STATE MANAGEMENT (SIMPAN BACKGROUND & PROFIL LOKAL)
// ============================================================================
enum HomeBgType { defaultBlack, image, video }
enum CardBgType { liquidGlass, solidDark, image }

class CustomizationProvider extends ChangeNotifier {
  String _userName = 'Creator';
  HomeBgType _homeBgType = HomeBgType.defaultBlack;
  String? _homeBgPath;

  CardBgType _cardBgType = CardBgType.liquidGlass;
  Color _cardSolidColor = const Color(0xFF1C1C1E);
  String? _cardImagePath;

  String get userName => _userName;
  HomeBgType get homeBgType => _homeBgType;
  String? get homeBgPath => _homeBgPath;
  CardBgType get cardBgType => _cardBgType;
  Color get cardSolidColor => _cardSolidColor;
  String? get cardImagePath => _cardImagePath;

  CustomizationProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _userName = prefs.getString('user_name') ?? 'Creator';
    _homeBgType = HomeBgType.values[prefs.getInt('home_bg_type') ?? 0];
    _homeBgPath = prefs.getString('home_bg_path');
    _cardBgType = CardBgType.values[prefs.getInt('card_bg_type') ?? 0];
    _cardSolidColor = Color(prefs.getInt('card_solid_color') ?? 0xFF1C1C1E);
    _cardImagePath = prefs.getString('card_image_path');
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    _userName = name.trim().isEmpty ? 'Creator' : name.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', _userName);
    notifyListeners();
  }

  Future<void> setHomeBackground(HomeBgType type, String? path) async {
    _homeBgType = type;
    _homeBgPath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('home_bg_type', type.index);
    if (path != null) {
      await prefs.setString('home_bg_path', path);
    } else {
      await prefs.remove('home_bg_path');
    }
    notifyListeners();
  }

  Future<void> setCardBackground({
    required CardBgType type,
    Color? solidColor,
    String? imagePath,
  }) async {
    _cardBgType = type;
    if (solidColor != null) _cardSolidColor = solidColor;
    if (imagePath != null) _cardImagePath = imagePath;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('card_bg_type', type.index);
    await prefs.setInt('card_solid_color', _cardSolidColor.toARGB32());
    if (_cardImagePath != null) {
      await prefs.setString('card_image_path', _cardImagePath!);
    }
    notifyListeners();
  }
}

// ============================================================================
// 2. THEME & TYPOGRAPHY
// ============================================================================
class LumoraFonts {
  static TextStyle brand({double size = 22, double spacing = 3}) =>
      GoogleFonts.orbitron(
        fontSize: size,
        fontWeight: FontWeight.w800,
        letterSpacing: spacing,
        color: Colors.white,
      );

  static TextStyle heading({
    double size = 14,
    Color color = Colors.white,
    double spacing = 1.2,
  }) =>
      GoogleFonts.syncopate(
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: spacing,
        color: color,
      );

  static TextStyle body({
    double size = 12,
    Color color = Colors.white,
  }) =>
      GoogleFonts.audiowide(
        fontSize: size,
        color: color,
      );
}

class LumoraApp extends StatelessWidget {
  const LumoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LUMORA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.white,
        textTheme: GoogleFonts.audiowideTextTheme(ThemeData.dark().textTheme),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: LumoraFonts.heading(size: 15),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ============================================================================
// 3. CUSTOM SVG LOGO, TIKTOK ICON & LIQUID GLASS COMPONENTS
// ============================================================================
class LumoraLogo extends StatelessWidget {
  final double size;
  final bool showGlow;

  const LumoraLogo({super.key, this.size = 72, this.showGlow = true});

  static const String _svgData = '''
<svg width="120" height="120" viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="glassGrad" x1="15" y1="10" x2="105" y2="110" gradientUnits="userSpaceOnUse">
      <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.95"/>
      <stop offset="50%" stop-color="#FFFFFF" stop-opacity="0.35"/>
      <stop offset="100%" stop-color="#8E8E93" stop-opacity="0.85"/>
    </linearGradient>
    <linearGradient id="innerPane" x1="30" y1="20" x2="90" y2="100" gradientUnits="userSpaceOnUse">
      <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.28"/>
      <stop offset="100%" stop-color="#1C1C1E" stop-opacity="0.6"/>
    </linearGradient>
  </defs>
  <rect x="10" y="10" width="100" height="100" rx="28" fill="url(#innerPane)" stroke="url(#glassGrad)" stroke-width="2"/>
  <path d="M40 30H54V76H84V90H40V30Z" fill="#FFFFFF"/>
  <path d="M54 30L64 38V76H54V30Z" fill="#FFFFFF" fill-opacity="0.35"/>
  <path d="M84 76L90 82V90H84V76Z" fill="#FFFFFF" fill-opacity="0.45"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: showGlow
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.28),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.18),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ],
            )
          : null,
      child: SvgPicture.string(_svgData, width: size, height: size),
    );
  }
}

class TikTokSvgIcon extends StatelessWidget {
  final double size;
  final Color color;

  const TikTokSvgIcon({
    super.key,
    this.size = 22,
    this.color = Colors.black,
  });

  static const String _tiktokSvg = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M16.6 5.82C15.9165 5.03962 15.5397 4.03743 15.54 3H12.45V15.4C12.4262 16.071 12.1429 16.7066 11.6598 17.1729C11.1767 17.6392 10.5316 17.8998 9.86 17.9C8.44 17.9 7.26 16.74 7.26 15.3C7.26 13.58 8.92 12.29 10.63 12.82V9.66C7.18 9.2 4.16 11.88 4.16 15.3C4.16 18.63 6.92 21 9.85 21C12.99 21 15.54 18.45 15.54 15.3V9.01C16.793 9.90985 18.2974 10.3926 19.84 10.39V7.3C19.84 7.3 17.96 7.39 16.6 5.82Z" fill="CURRENT_COLOR"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    final hex = '#${color.toARGB32().toRadixString(16).substring(2)}';
    return SvgPicture.string(
      _tiktokSvg.replaceAll('CURRENT_COLOR', hex),
      width: size,
      height: size,
    );
  }
}

class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final Color? tintColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final DecorationImage? backgroundImage;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.blurSigma = 18,
    this.tintColor,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.backgroundImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              image: backgroundImage,
              color: tintColor ?? Colors.black.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
                width: 1.0,
              ),
              gradient: backgroundImage == null && tintColor == null
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.14),
                        Colors.white.withValues(alpha: 0.03),
                        Colors.black.withValues(alpha: 0.45),
                      ],
                    )
                  : null,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class LiquidGlassNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const LiquidGlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (icon: CupertinoIcons.house_fill, label: 'Beranda'),
      (icon: CupertinoIcons.square_stack_3d_up_fill, label: 'Project'),
      (icon: CupertinoIcons.person_crop_circle_fill, label: 'Profil'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = constraints.maxWidth / items.length;
                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 340),
                        curve: Curves.easeOutBack,
                        left: currentIndex * itemWidth,
                        top: 0,
                        bottom: 0,
                        width: itemWidth,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            color: Colors.white.withValues(alpha: 0.16),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.32),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: List.generate(items.length, (index) {
                          final isSelected = currentIndex == index;
                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onTap(index),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      items[index].icon,
                                      size: 20,
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF8E8E93),
                                    ),
                                    if (isSelected) ...[
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          items[index].label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: LumoraFonts.heading(
                                            size: 9,
                                            spacing: 0.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 4. SPLASH SCREEN
// ============================================================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );

    _scaleAnim = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward().then((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => const AuthScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LumoraLogo(size: 92),
                const SizedBox(height: 24),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      Color(0xFF8E8E93),
                      Colors.white,
                      Color(0xFF8E8E93),
                    ],
                  ).createShader(bounds),
                  child: Text('LUMORA', style: LumoraFonts.brand(size: 28, spacing: 4)),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: 160,
                  height: 2.5,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) => LinearProgressIndicator(
                      value: _controller.value,
                      backgroundColor: const Color(0xFF1C1C1E),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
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
}

// ============================================================================
// 5. LOGIN / REGISTER SCREEN
// ============================================================================
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLogin = true;
  bool _obscurePassword = true;

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _usernameCtrl.text.trim();
      if (name.isNotEmpty) {
        context.read<CustomizationProvider>().setUserName(name);
      }
      Navigator.of(context).pushReplacement(
        CupertinoPageRoute(builder: (_) => const MainWrapper()),
      );
    }
  }

  void _quickSocialLogin(String providerName) {
    context.read<CustomizationProvider>().setUserName(providerName);
    Navigator.of(context).pushReplacement(
      CupertinoPageRoute(builder: (_) => const MainWrapper()),
    );
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                const LumoraLogo(size: 64),
                const SizedBox(height: 14),
                Text('LUMORA', style: LumoraFonts.brand(size: 22)),
                const SizedBox(height: 26),
                LiquidGlassContainer(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _isLogin ? 'MASUK AKUN' : 'DAFTAR AKUN',
                          textAlign: TextAlign.center,
                          style: LumoraFonts.heading(size: 14),
                        ),
                        const SizedBox(height: 20),
                        _buildGlassField(
                          controller: _usernameCtrl,
                          label: 'Nama Pengguna',
                          icon: CupertinoIcons.person,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nama pengguna wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        _buildGlassField(
                          controller: _emailCtrl,
                          label: 'Email',
                          icon: CupertinoIcons.mail,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Masukkan email valid'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        _buildGlassField(
                          controller: _passwordCtrl,
                          label: 'Kata Sandi (8 Digit)',
                          icon: CupertinoIcons.lock,
                          obscureText: _obscurePassword,
                          suffix: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? CupertinoIcons.eye_slash
                                  : CupertinoIcons.eye,
                              color: const Color(0xFF8E8E93),
                              size: 18,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          validator: (v) => (v == null || v.length != 8)
                              ? 'Kata sandi wajib tepat 8 digit'
                              : null,
                        ),
                        const SizedBox(height: 22),
                        ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            _isLogin ? 'MASUK' : 'DAFTAR',
                            style: LumoraFonts.heading(
                              size: 12,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Row(
                          children: [
                            Expanded(child: Divider(color: Color(0xFF2C2C2E))),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                'ATAU LANJUTKAN DENGAN',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Color(0xFF8E8E93),
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: Color(0xFF2C2C2E))),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _socialButton(
                                label: 'Google',
                                icon: CupertinoIcons.globe,
                                onTap: () => _quickSocialLogin('Google User'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _socialButton(
                                label: 'Gmail',
                                icon: CupertinoIcons.envelope_fill,
                                onTap: () => _quickSocialLogin('Gmail User'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                GestureDetector(
                  onTap: () => setState(() => _isLogin = !_isLogin),
                  child: RichText(
                    text: TextSpan(
                      style: LumoraFonts.body(
                        size: 11,
                        color: const Color(0xFF8E8E93),
                      ),
                      children: [
                        TextSpan(
                          text: _isLogin
                              ? 'Belum punya akun? '
                              : 'Sudah punya akun? ',
                        ),
                        TextSpan(
                          text: _isLogin ? 'Daftar' : 'Masuk',
                          style: const TextStyle(
                            color: Colors.white,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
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

  Widget _buildGlassField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    Widget? suffix,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 13, color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 11, color: Color(0xFF8E8E93)),
        prefixIcon: Icon(icon, size: 18, color: Colors.white70),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFF1C1C1E).withValues(alpha: 0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.white, width: 1.2),
        ),
      ),
    );
  }

  Widget _socialButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: Colors.white),
      label: Text(label, style: LumoraFonts.heading(size: 10)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 13),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

// ============================================================================
// 6. MAIN WRAPPER (FLOATING LIQUID GLASS NAVBAR)
// ============================================================================
class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeScreen(),
      _buildInfoTab(
        icon: CupertinoIcons.square_stack_3d_up,
        title: 'PROJECT TERSIMPAN',
        subtitle: 'Semua hasil render 4K & Ultra HDR akan tersimpan di sini.',
      ),
      _buildInfoTab(
        icon: CupertinoIcons.person_crop_circle,
        title: 'PROFIL LUMORA',
        subtitle: 'AI Neural Upscaler • Mode Monokrom iOS 18+',
      ),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.black,
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: LiquidGlassNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }

  Widget _buildInfoTab({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: LiquidGlassContainer(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: Colors.white),
              const SizedBox(height: 16),
              Text(title, textAlign: TextAlign.center, style: LumoraFonts.heading(size: 13)),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Color(0xFF8E8E93)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 7. HOME SCREEN (DYNAMIC BACKGROUND + WELCOME CARD + DEMO + FAB)
// ============================================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  VideoPlayerController? _videoController;
  String? _loadedVideoPath;
  double _demoSlider = 0.5;

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _syncVideoController(CustomizationProvider provider) {
    if (provider.homeBgType == HomeBgType.video &&
        provider.homeBgPath != null &&
        File(provider.homeBgPath!).existsSync()) {
      if (_loadedVideoPath != provider.homeBgPath) {
        _videoController?.dispose();
        _loadedVideoPath = provider.homeBgPath;
        _videoController = VideoPlayerController.file(File(provider.homeBgPath!))
          ..initialize().then((_) {
            if (!mounted) return;
            _videoController!
              ..setLooping(true)
              ..setVolume(0)
              ..play();
            setState(() {});
          });
      }
    } else if (_videoController != null) {
      _videoController?.dispose();
      _videoController = null;
      _loadedVideoPath = null;
    }
  }

  Future<void> _pickMediaAndOpenEditor(String aspectRatioLabel) async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (!mounted || file == null) return;

    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => EditorScreen(
          mediaPath: file.path,
          aspectRatioLabel: aspectRatioLabel,
        ),
      ),
    );
  }

  void _showProjectSizeSheet() {
    final presets = [
      (title: 'YouTube', ratio: '16:9 • 3840x2160', icon: CupertinoIcons.play_rectangle),
      (title: 'TikTok', ratio: '9:16 • 1080x1920', icon: CupertinoIcons.device_phone_portrait),
      (title: 'Instagram', ratio: '4:5 • 1080x1350', icon: CupertinoIcons.camera),
      (title: 'Custom Size', ratio: 'Bebas / Original', icon: CupertinoIcons.slider_horizontal_3),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: LiquidGlassContainer(
          borderRadius: 28,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white30,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 16),
              Text('PILIH UKURAN PROJECT', style: LumoraFonts.heading(size: 12)),
