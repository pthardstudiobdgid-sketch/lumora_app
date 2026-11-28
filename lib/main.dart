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
SizeBox(height: 16),
              ...presets.map(
                (item) => ListTile(
                  leading: Icon(item.icon, color: Colors.white),
                  judul: Teks(item.judul, gaya: LumoraFonts.heading(ukuran: 11)),
                  subjudul: Teks(
                    item.ratio,
                    gaya: konstanta TextStyle(ukuran font: 11, warna: Warna(0xFF8E8E93)),
                  ),
                  trailing: const Icon(
                    CupertinoIcons.chevron_right,
                    ukuran: 16,
                    warna: Colors.white70,
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickMediaAndOpenEditor(item.title);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHamburgerMenu() {
    item menu akhir = [
      (judul: 'mengatur', ikon: CupertinoIcons.settings, aksi: 'pengaturan'),
      (title: 'Tentang Aplikasi', icon: CupertinoIcons.info_circle, action: 'about'),
      (judul: 'Cara Menggunakan', ikon: CupertinoIcons.book, tindakan: 'panduan'),
      (judul: 'Bantuan', ikon: CupertinoIcons.question_circle, aksi: 'bantuan'),
      (judul: 'Privasi', ikon: CupertinoIcons.shield, aksi: 'privasi'),
      (judul: 'Beri Nilai Aplikasi', ikon: CupertinoIcons.star, aksi: 'beri nilai'),
      (judul: 'Keluar', ikon: CupertinoIcons.square_arrow_right, aksi: 'keluar'),
    ];

    showModalBottomSheet(
      konteks: konteks,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      pembangun: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 40, 16, 20),
        child: LiquidGlassContainer(
          borderRadius: 28,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: menuItems.map((m) {
              final isLogout = m.action == 'logout';
              return ListTile(
                leading: Icon(
                  m.icon,
                  warna: isLogout ? Colors.redAccent : Colors.white,
                ),
                judul: Teks(
                  m.title,
                  style: LumoraFonts.heading(
                    ukuran: 11,
                    warna: isLogout ? Colors.redAccent : Colors.white,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  jika (m.action == 'settings') {
                    Navigator.of(konteks).push(
                      CupertinoPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  } jika tidak (m.action == 'about') {
                    Navigator.of(konteks).push(
                      CupertinoPageRoute(builder: (_) => const AboutAppScreen()),
                    );
                  } else if (m.action == 'logout') {
                    Navigator.of(konteks).pushReplacement(
                      CupertinoPageRoute(builder: (_) => const AuthScreen()),
                    );
                  } else {
                    ScaffoldMessenger.of(konteks).showSnackBar(
                      SnackBar(
                        backgroundColor: const Color(0xFF1C1C1E),
                        konten: Teks('Menu ${m.title} dibuka'),
                      ),
                    );
                  }
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customProvider = context.watch<CustomizationProvider>();
    _syncVideoController(customProvider);

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: _buildDynamicBackground(customProvider)),
          Positioned.fill(
            anak: Kontainer(warna: Warna.hitam.denganNilai(alfa: 0.3)),
          ),
          Area Aman(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Baris(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Baris(
                        children: [
                          const LumoraLogo(size: 36, showGlow: false),
                          const SizeBox(width: 10),
                          Teks('LUMORA', gaya: LumoraFonts.brand(ukuran: 17, spasi: 2)),
                        ],
                      ),
                      GestureDetector(
                        onTap: _showHamburgerMenu,
                        child: const LiquidGlassContainer(
                          borderRadius: 16,
                          padding: EdgeInsets.all(10),
                          child: Icon(
                            CupertinoIcons.line_horizontal_3,
                            warna: Warna.putih,
                            ukuran: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizeBox(height: 22),
                  _buildWelcomeCard(customProvider),
                  const SizeBox(height: 24),
                  Teks(
                    'PRATINJAU MESIN AI',
                    gaya: LumoraFonts.heading(ukuran: 11, warna: Colors.white70),
                  ),
                  const SizeBox(height: 12),
                  _buildDemoBeforeAfterCard(),
                ],
              ),
            ),
          ),
          Diposisikan(
            kanan: 24,
            bawah: 106,
            child: GestureDetector(
              onTap: _showProjectSizeSheet,
              child: const LiquidGlassContainer(
                borderRadius: 28,
                lebar: 62,
                tinggi: 62,
                child: Center(
                  anak: Ikon(CupertinoIcons.add, warna: Colors.white, ukuran: 28),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicBackground(CustomizationProvider provider) {
    jika (provider.homeBgType == HomeBgType.image &&
        provider.homeBgPath != null &&
        File(provider.homeBgPath!).existsSync()) {
      return Image.file(File(provider.homeBgPath!), fit: BoxFit.cover);
    }

    jika (provider.homeBgType == HomeBgType.video &&
        _videoController != null &&
        _videoController!.value.isInitialized) {
      return FittedBox(
        fit: BoxFit.cover,
        child: SizeBox(
          lebar: _videoController!.nilai.ukuran.lebar,
          tinggi: _videoController!.nilai.ukuran.tinggi,
          child: VideoPlayer(_videoController!),
        ),
      );
    }

    kembalikan Kontainer(
      dekorasi: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1,4,
          warna: [Warna(0xFF1C1C1E), Warna(0xFF000000)],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(CustomizationProvider provider) {
    Warna? solidTint;
    DecorationImage? bgImage;

    jika (provider.cardBgType == CardBgType.solidDark) {
      solidTint = penyedia.cardSolidColor.withValues(alpha: 0.92);
    } else if (provider.cardBgType == CardBgType.image &&
        provider.cardImagePath != null &&
        File(provider.cardImagePath!).existsSync()) {
      bgImage = DecorationImage(
        image: FileImage(File(provider.cardImagePath!)),
        fit: BoxFit.cover,
        colorFilter: ColorFilter.mode(
          Warna.hitam.denganNilai(alpha: 0,45),
          BlendMode.darken,
        ),
      );
    }

    return LiquidGlassContainer(
      borderRadius: 26,
      tintColor: solidTint,
      backgroundImage: bgImage,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Kontainer(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            dekorasi: BoxDecoration(
              warna: Warna.putih.denganNilai(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'NEURAL UPSCALER 4.0',
              gaya: Gaya Teks(ukuran huruf: 10, jarak antar huruf: 1,2),
            ),
          ),
          const SizeBox(height: 14),
          Teks(
            'Selamat Datang, ${provider.userName} di LUMORA!',
            gaya: LumoraFonts.heading(ukuran: 14, spasi: 0.8),
          ),
          const SizeBox(height: 8),
          const Text(
            'Tingkatkan kualitas foto & video hingga resolusi Ultra HDR 4K dalam satu sentuhan.',
            gaya: TextStyle(ukuran font: 12, warna: Colors.white70, tinggi: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoBeforeAfterCard() {
    return LiquidGlassContainer(
      borderRadius: 24,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Kotak Berukuran(
            tinggi: 210,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: LayoutBuilder(
                pembangun: (konteks, batasan) {
                  lebar akhir = batasan.lebar maksimum;
                  splitX akhir = lebar * _demoSlider;

                  return GestureDetector(
                    onHorizontalDragUpdate: (detail) {
                      setState(() {
                        _demoSlider = (_demoSlider + details.delta.dx / width)
                            .clamp(0.05, 0.95);
                      });
                    },
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Container(
                            dekorasi: const BoxDecoration(
                              gradient: LinearGradient(
                                warna: [Warna(0xFF2C2C2E), Warna.putih],
                                begin: Alignment.bottomLeft,
                                akhir: Alignment.topRight,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                CupertinoIcons.sparkles,
                                ukuran: 72,
                                warna: Warna.hitam,
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: ClipRect(
                            clipper: _WidthClipper(splitX),
                            child: Container(
                              warna: konstanta Warna(0xFF141416),
                              child: const Center(
                                child: Icon(
                                  CupertinoIcons.sparkles,
                                  ukuran: 72,
                                  warna: Colors.white24,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Diposisikan(
                          kiri: splitX - 1,
                          atas: 0,
                          bawah: 0,
                          anak: Kontainer(lebar: 2, warna: Warna.putih),
                        ),
                        Diposisikan(
                          kiri: splitX - 14,
                          atas: 91,
                          child: Container(
                            lebar: 28,
                            tinggi: 28,
                            dekorasi: const BoxDecoration(
                              warna: Warna.putih,
                              bentuk: BoxShape.circle,
                            ),
                            child: const Icon(
                              CupertinoIcons.arrow_left_right,
                              ukuran: 14,
                              warna: Warna.hitam,
                            ),
                          ),
                        ),
                        Diposisikan(atas: 10, kiri: 10, anak: _badge('SEBELUM')),
                        Diposisikan(atas: 10, kanan: 10, anak: _badge('SETELAH • 4K')),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizeBox(height: 10),
          const Text(
            'Geser garis untuk membandingkan detail AI HD',
            gaya: Gaya Teks(ukuran font: 11, warna: Warna(0xFF8E8E93)),
          ),
        ],
      ),
    );
  }

  Widget _badge(String teks) {
    kembalikan Kontainer(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      dekorasi: BoxDecoration(
        warna: Warna.hitam.denganNilai(alpha: 0,65),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      anak: Teks(teks, gaya: LumoraFonts.judul(ukuran: 8, spasi: 0.6)),
    );
  }
}

kelas _WidthClipper extends CustomClipper<Rect> {
  final double width;
  _WidthClipper(this.width);

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, width, size.height);

  @override
  bool shouldReclip(_WidthClipper oldClipper) => oldClipper.width != width;
}

// ============================================================================
// 8. SETTINGS SCREEN (KUSTOMISASI LATAR BELAKANG RUMAH & KARTU)
// ============================================================================
kelas SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickHomeImage(BuildContext context) async {
    file akhir = await ImagePicker().pickImage(sumber: ImageSource.gallery);
    jika (file != null && context.mounted) {
      tunggu konteks
          .read<CustomizationProvider>()
          .setHomeBackground(HomeBgType.image, file.path);
    }
  }

  Future<void> _pickHomeVideo(BuildContext context) async {
    file akhir = await ImagePicker().pickVideo(sumber: ImageSource.gallery);
    jika (file != null && context.mounted) {
      tunggu konteks
          .read<CustomizationProvider>()
          .setHomeBackground(HomeBgType.video, file.path);
    }
  }

  Future<void> _pickCardImage(BuildContext context) async {
    file akhir = await ImagePicker().pickImage(sumber: ImageSource.gallery);
    jika (file != null && context.mounted) {
      await context.read<CustomizationProvider>().setCardBackground(
            tipe: CardBgType.image,
            imagePath: file.path,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomizationProvider>();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        judul: const Teks('PENGATURAN'),
        leading: IconButton(
          ikon: konstanta Icon(CupertinoIcons.back, warna: Colors.white),
          onPressed: () => Navigator.pop(konteks),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Teks(
            'LATAR BELAKANG GANTI BERANDA',
            gaya: LumoraFonts.heading(ukuran: 10, warna: konstanta Warna(0xFF8E8E93)),
          ),
          const SizeBox(height: 12),
          Wadah Kaca Cair(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(CupertinoIcons.photo, color: Colors.white),
                  title: const Text('Gunakan Gambar (Galeri)', style: TextStyle(Ukuran font: 12)),
                  trailing: provider.homeBgType == HomeBgType.image
                      ? const Icon(CupertinoIcons.checkmark_alt, color: Colors.white)
                      : null,
                  onTap: () => _pickHomeImage(konteks),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(CupertinoIcons.videocam, color: Colors.white),
                  judul: const Text('Video Gunakan (MP4 Loop)', style: TextStyle(fontSize: 12)),
                  trailing: provider.homeBgType == HomeBgType.video
                      ? const Icon(CupertinoIcons.checkmark_alt, color: Colors.white)
                      : null,
                  onTap: () => _pickHomeVideo(konteks),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(CupertinoIcons.refresh, color: Color(0xFF8E8E93)),
                  judul: const Text('Reset ke Default Hitam', style: TextStyle(fontSize: 12)),
                  onTap: () => provider.setHomeBackground(HomeBgType.defaultBlack, null),
                ),
              ],
            ),
          ),
          const SizeBox(height: 26),
          Teks(
            'GANTI LATAR BELAKANG KARTU SELAMAT DATANG',
            gaya: LumoraFonts.heading(ukuran: 10, warna: konstanta Warna(0xFF8E8E93)),
          ),
          const SizeBox(height: 12),
          Wadah Kaca Cair(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(CupertinoIcons.sparkles, color: Colors.white),
                  title: const Text('Efek Liquid Glass Transparan', gaya: TextStyle(Ukuran font: 12)),
                  trailing: provider.cardBgType == CardBgType.liquidGlass
                      ? const Icon(CupertinoIcons.checkmark_alt, color: Colors.white)
                      : null,
                  onTap: () => provider.setCardBackground(type: CardBgType.liquidGlass),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(CupertinoIcons.square_fill, color: Color(0xFF1C1C1E)),
                  judul: const Text('Warna Solid Monokrom (#1C1C1E)', style: TextStyle(fontSize: 12)),
                  trailing: provider.cardBgType == CardBgType.solidDark
                      ? const Icon(CupertinoIcons.checkmark_alt, color: Colors.white)
                      : null,
                  onTap: () => provider.setCardBackground(
                    type: CardBgType.solidDark,
                    solidColor: const Color(0xFF1C1C1E),
                  ),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(CupertinoIcons.photo_on_rectangle, color: Colors.white),
                  title: const Text('Gunakan Gambar Kustom', style: TextStyle(Ukuran font: 12)),
                  trailing: provider.cardBgType == CardBgType.image
                      ? const Icon(CupertinoIcons.checkmark_alt, color: Colors.white)
                      : null,
                  onTap: () => _pickCardImage(konteks),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 8B. LAYAR TENTANG APLIKASI (DIBUAT OLEH; DRIK + TIKTOK LINK + VERSI)
// ============================================================================
kelas AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  Uri akhir statis _tiktokUri = Uri.parse(
    'https://www.tiktok.com/@panggil.drikz.aja?_r=1&_t=ZS-9Bm73sQXVxg',
  );

  Future<void> _openTikTok(BuildContext context) async {
    peluncuran akhir = tunggu launchUrl(
      _tiktokUri,
      mode: LaunchMode.externalApplication,
    );
    jika (!diluncurkan && konteks terpasang) {
      ScaffoldMessenger.of(konteks).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF1C1C1E),
          content: Text('Tidak dapat membuka tautan TikTok.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Teks('TENTANG APLIKASI'),
        leading: IconButton(
          ikon: konstanta Icon(CupertinoIcons.back, warna: Colors.white),
          onPressed: () => Navigator.pop(konteks),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wadah Kaca Cair(
            borderRadius: 28,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const LumoraLogo(size: 76),
                const SizeBox(height: 16),
                Teks('LUMORA', gaya: LumoraFonts.brand(ukuran: 22, spasi: 3)),
                const SizeBox(height: 8),
                Kontainer(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  dekorasi: BoxDecoration(
                    warna: Warna.putih.denganNilai(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Text(
                    'VERSI 1.0.0 (BUILD 1)',
                    gaya: LumoraFonts.heading(ukuran: 9, warna: Colors.white70),
                  ),
                ),
                const SizeBox(height: 16),
                const Text(
                  'AI Photo & Video HD Enhancer dengan antarmuka iOS 18+ Liquid Glass monokrom hitam-putih.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    Ukuran font: 12
                    warna: Warna(0xFF8E8E93),
                    tinggi: 1,5,
                  ),
                ),
              ],
            ),
          ),
          const SizeBox(height: 20),
          Wadah Kaca Cair(
            borderRadius: 28,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
             Baris(
  children: [
    Kontainer(
      lebar: 48,
      tinggi: 48,
      dekorasi: BoxDecoration(
        warna: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: const Icon(
        CupertinoIcons.sparkles,
        warna: Warna.putih,
        ukuran: 22,
      ),
    ),
    const SizedBox(width: 14),
    Diperluas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Teks(
            'DIBUAT OLEH; DRIK',
            gaya: LumoraFonts.heading(ukuran: 13, spasi: 1),
          ),
          const SizedBox(height: 4),
          const Text(
            '@panggil.drikz.aja',
            style: TextStyle(
              Ukuran font: 11,
              warna: Warna(0xFF8E8E93),
            ),
          ),
        ],
      ),
    ),
  ],
),
const SizedBox(height: 20),
          LiquidGlassContainer(
            borderRadius: 28,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Baris(
  children: [
    Kontainer(
      lebar: 48,
      tinggi: 48,
      dekorasi: BoxDecoration(
        warna: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: const Icon(
        CupertinoIcons.sparkles,
        warna: Warna.putih,
        ukuran: 22,
      ),
    ),
    const SizedBox(width: 14),
    Diperluas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Teks(
            'DIBUAT OLEH; DRIK',
            gaya: LumoraFonts.heading(ukuran: 13, spasi: 1),
          ),
          const SizedBox(height: 4),
          const Text(
            '@panggil.drikz.aja',
            style: TextStyle(
              Ukuran font: 11,
              warna: Warna(0xFF8E8E93),
            ),
          ),
        ],
      ),
    ),
  ],
),
```[cite: 2]

**Yang DIPASANG** (ditempel di bekas bagian yang dihapus tadi, tepat sebelum `const SizedBox(height: 18),`)[cite: 2]:
```dart
Row(
  children: [
    ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          border: Border.all(color: Colors.white24),
        ),
        child: Image.asset(
          'assets/tiktok_avatar.png',
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            CupertinoIcons.sparkles,
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
    ),
    const SizedBox(width: 14),
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
               'DIBUAT OLEH; DRIK',
                          style: LumoraText.heading(size: 13, spacing: 1),
                              ),
                              const SizedBox(height: 4),
                            const Text(
                          '@panggil.drikz.aja',
                          style: TextStyle(
                        fontSize: 11,
                      color: Color(0xFF8E8E93),
                      ),
                     ),
                    ],
                   ),
                  ),
                 ],
                ),  
              const SizeBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () => _openTikTok(konteks),
                  ikon: const TikTokSvgIcon(ukuran: 20, warna: Colors.black),
                  label: Teks(
                    'IKUTI AKU TIKTOK AING',
                    style: LumoraFonts.heading(
                      ukuran: 10,
                      warna: Warna.hitam,
                      spasi: 0,8,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    bentuk: Batas Persegi Panjang Membulat(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 9. LAYAR EDITOR (SEBELUM-SESUDAH YANG DAPAT DISETRASI + 10 MODE + SLIDER MANUAL)
// ============================================================================
kelas EditorScreen extends StatefulWidget {
  final String mediaPath;
  final String aspectRatioLabel;

  const EditorScreen({
    super.key,
    diperlukan this.mediaPath,
    diperlukan this.aspectRatioLabel,
  });

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

kelas _EditorScreenState memperluas State<EditorScreen> {
  statis const List<String> _modes = [
    'HD', 'UHD', 'AI HD', 'HDR', 'HDR+',
    'ULTRA HDR', 'EKSTREM', '4K', 'FILM', 'GAME',
  ];

  double _sliderPosition = 0.5;
  String _selectedMode = 'AI HD';
  bool _isProcessing = false;

  ganda _gamma = 1.0;
  nilai _kecerahan_ganda = 0,0;
  kegelapan ganda = 0,0;

  Future<void> _applyAiMode(String mode) async {
    setState(() {
      _selectedMode = mode;
      _isProcessing = true;
    });
    await Future.delayed(const Duration(milliseconds: 900));
    jika (mounted) setState(() => _isProcessing = false);
  }

  Future<void> _exportMedia() async {
    coba {
      await Gal.putImage(widget.mediaPath);
      jika (!mounted) kembalikan;
      ScaffoldMessenger.of(konteks).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF1C1C1E),
          content: Text('Berhasil diekspor ($_selectedMode) ke Galeri!'),
        ),
      );
    } menangkap (_) {
      jika (!mounted) kembalikan;
      ScaffoldMessenger.of(konteks).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF1C1C1E),
          content: Text('Simulasi Ekspor HD Selesai.'),
        ),
      );
    }
  }

  List<double> _buildEnhancementColorMatrix() {
    final double modeContrast = switch (_selectedMode) {
      'HD' => 1.12,
      'UHD' => 1.18,
      'AI HD' => 1,24,
      'HDR' => 1.28,
      'HDR+' => 1.34,
      'ULTRA HDR' => 1.42,
      'EKSTREM' => 1,50,
      '4K' => 1,30,
      'FILM' => 1.20,
      'GAME' => 1.38,
      _ => 1.15,
    };

    kontras ganda akhir = modeKontras * _gamma;
    offset ganda akhir = (_kecerahan - _kegelapan) * 120 + (1 - kontras) * 128;

    return <double>[
      kontras, 0, 0, 0, offset,
      0, kontras, 0, 0, offset,
      0, 0, kontras, 0, offset,
      0, 0, 0, 1, 0,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        judul: Teks(widget.aspectRatioLabel.toUpperCase()),
        leading: IconButton(
          ikon: konstanta Icon(CupertinoIcons.xmark, warna: Colors.putih),
          onPressed: () => Navigator.pop(konteks),
        ),
        tindakan: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: ElevatedButton.icon(
                onPressed: _exportMedia,
                ikon: const Icon(CupertinoIcons.arrow_down_to_line, size: 15),
                label: Teks(
                  'EKSPOR',
                  gaya: LumoraFonts.heading(ukuran: 9, warna: Colors.hitam),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  bentuk: Batas Persegi Panjang Membulat(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Kolom(
        children: [
          Diperluas(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: LayoutBuilder(
                  pembangun: (konteks, batasan) {
                    lebar akhir = batasan.lebar maksimum;
                    tinggi akhir = batasan.tinggi maksimum;
                    splitX akhir = lebar * _posisi slider;

                    return GestureDetector(
                      onHorizontalDragUpdate: (detail) {
                        setState(() {
                          _sliderPosition =
                              (_sliderPosition + details.delta.dx / width)
                                  .clamp(0.03, 0.97);
                        });
                      },
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: ColorFiltered(
                              colorFilter: ColorFilter.matrix(
                                _buildEnhancementColorMatrix(),
                              ),
                              child: Image.file(
                                File(widget.mediaPath),
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: ClipRect(
                              clipper: _WidthClipper(splitX),
                              child: Opacity(
                                opasitas: 0,85,
                                child: Image.file(
                                  File(widget.mediaPath),
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          Diposisikan(
                            kiri: splitX - 1,
                            atas: 0,
                            bawah: 0,
                            anak: Kontainer(lebar: 2, warna: Warna.putih),
                          ),
                          Diposisikan(
                            kiri: splitX - 18,
                            atas: (tinggi / 2) - 18,
                            child: Container(
                              lebar: 36,
                              tinggi: 36,
                              dekorasi: BoxDecoration(
                                warna: Warna.putih,
                                bentuk: BoxShape.circle,
                                batas: Batas.semua(warna: Warna.hitam, lebar: 2),
                              ),
                              child: const Icon(
                                CupertinoIcons.arrow_left_right,
                                ukuran: 16,
                                warna: Warna.hitam,
                              ),
                            ),
                          ),
                          Positioned(top: 14, left: 14, child: _labelChip('Sebelum')),
                          Diposisikan(
                            atas: 14,
                            kanan: 14,
                            anak: _labelChip('Setelah • $_selectedMode'),
                          ),
                          jika (_isProcessing)
                            Positioned.fill(
                              child: Container(
                                warna: Colors.black54,
                                child: const Center(
                                  child: CupertinoActivityIndicator(
                                    radius: 16,
                                    warna: Warna.putih,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Wadah Kaca Cair(
            borderRadius: 28,
            margin: const EdgeInsets.fromLTRB(14, 4, 14, 18),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Kotak Berukuran(
                  tinggi: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    Jumlah item: _modes.length,
                    separatorBuilder: (_, __) => const SizeBox(width: 8),
                    itemBuilder: (_, indeks) {
                      mode akhir = _modes[indeks];
                      aktif akhir = mode == _selectedMode;
                      return GestureDetector(
                        diTap: () => _applyAiMode(mode),
                        child: AnimatedContainer(
                          durasi: konstanta Durasi(milidetik: 220),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          perataan: Perataan.tengah,
                          dekorasi: BoxDecoration(
                            warna: aktif ? Warna.putih : konstanta Warna(0xFF1C1C1E),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              warna: aktif ? Warna.putih : Warna.putih24,
                            ),
                          ),
                          child: Text(
                            mode,
                            style: LumoraFonts.heading(
                              ukuran: 9,
                              warna: aktif ? Warna.hitam : Warna.putih,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizeBox(height: 14),
                _buildManualSlider(
                  label: 'Gamma',
                  nilai: _gamma,
                  min: 0,6,
                  maks: 1,6
                  onChanged: (v) => setState(() => _gamma = v),
                ),
                _buildManualSlider(
                  label: 'Pencahayaan',
                  nilai: _kecerahan,
                  min: -0.5,
                  maks: 0,5,
                  onChanged: (v) => setState(() => _brightness = v),
                ),
                _buildManualSlider(
                  label: 'Kegelapan',
                  nilai: _kegelapan,
                  min: 0.0,
                  maks: 0,6,
                  onChanged: (v) => setState(() => _darkness = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _labelChip(String text) {
    kembalikan Kontainer(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      dekorasi: BoxDecoration(
        warna: Warna.hitam.denganNilai(alpha: 0,65),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      anak: Teks(teks, gaya: const TextStyle(ukuran font: 11, warna: Colors.white)),
    );
  }

  Widget _buildManualSlider({
    Label String yang diperlukan,
    Nilai ganda wajib,
    diperlukan minimal double,
    Diperlukan nilai maksimal ganda,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        Kotak Berukuran(
          lebar: 96,
          anak: Teks(label, gaya: const TextStyle(ukuran font: 11, warna: Colors.white70)),
        ),
        Diperluas(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.white,
              inactiveTrackColor: const Color(0xFF2C2C2E),
              thumbColor: Colors.white,
              trackHeight: 2.5,
              Bentuk ibu jari: konstanta RoundSliderBentukIbuJari(jari-jari ibu jari diaktifkan: 7),
            ),
            anak: Slider(nilai: nilai, min: min, maks: maks, saat berubah: saat berubah),
          ),
        ),
        Kotak Berukuran(
          lebar: 38,
          child: Text(
            value.toStringAsFixed(2),
            textAlign: TextAlign.right,
            gaya: konstanta TextStyle(ukuran font: 10, warna: Warna(0xFF8E8E93)),
          ),
        ),
      ],
    );
  }
} 
