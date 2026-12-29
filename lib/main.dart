import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Foodgo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: FoodgoSplashScreen._surroundColor,
        fontFamily: 'Lobster',
      ),
      home: const FoodgoSplashScreen(),
    );
  }
}

class FoodgoSplashScreen extends StatefulWidget {
  const FoodgoSplashScreen({super.key});

  static const _surroundColor = Color(0xFF1D1D1D);
  static const _pink = Color(0xFFFF8290);
  static const _red = Color(0xFFF51535);

  @override
  State<FoodgoSplashScreen> createState() => _FoodgoSplashScreenState();
}

class _FoodgoSplashScreenState extends State<FoodgoSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _largeBurgerOffset;
  late final Animation<Offset> _smallBurgerOffset;
  late final Animation<double> _smallBurgerScale;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      duration: const Duration(milliseconds: 1150),
      vsync: this,
    );
    _logoOpacity = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.10, 0.58, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.86, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.10, 0.66, curve: Curves.easeOutBack),
      ),
    );
    _largeBurgerOffset =
        Tween<Offset>(begin: const Offset(0, 0.34), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.24, 0.86, curve: Curves.easeOutCubic),
          ),
        );
    _smallBurgerOffset =
        Tween<Offset>(begin: const Offset(0, 0.42), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.42, 1, curve: Curves.easeOutCubic),
          ),
        );
    _smallBurgerScale = Tween<double>(begin: 0.9, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.42, 1, curve: Curves.easeOutBack),
      ),
    );
    _entrance.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations && !_entrance.isCompleted) {
      _entrance.value = 1;
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: FoodgoSplashScreen._surroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: LayoutBuilder(
            builder: (context, screenConstraints) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Splash screen',
                    style: TextStyle(
                      color: Color(0xFF858585),
                      fontFamily: 'Roboto',
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: SizedBox(
                          width: screenConstraints.maxWidth,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(25),
                            child: DecoratedBox(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    FoodgoSplashScreen._pink,
                                    FoodgoSplashScreen._red,
                                  ],
                                ),
                              ),
                              child: LayoutBuilder(
                                builder: (context, panelConstraints) {
                                  final width = panelConstraints.maxWidth;
                                  final height = panelConstraints.maxHeight;

                                  return AnimatedBuilder(
                                    animation: _entrance,
                                    builder: (context, child) {
                                      final logoOpacity = reduceMotion
                                          ? 1.0
                                          : _logoOpacity.value;
                                      final logoScale = reduceMotion
                                          ? 1.0
                                          : _logoScale.value;
                                      final largeBurgerOffset = reduceMotion
                                          ? Offset.zero
                                          : _largeBurgerOffset.value;
                                      final smallBurgerOffset = reduceMotion
                                          ? Offset.zero
                                          : _smallBurgerOffset.value;
                                      final smallBurgerScale = reduceMotion
                                          ? 1.0
                                          : _smallBurgerScale.value;

                                      return Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Align(
                                            alignment: const Alignment(
                                              0,
                                              -0.28,
                                            ),
                                            child: Opacity(
                                              opacity: logoOpacity,
                                              child: Transform.scale(
                                                scale: logoScale,
                                                child: const Text(
                                                  'Foodgo',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 42,
                                                    height: 1.15,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 0,
                                            bottom: -1,
                                            width: width * 0.46,
                                            height: height * 0.28,
                                            child: Transform.translate(
                                              offset: Offset(
                                                largeBurgerOffset.dx * width,
                                                largeBurgerOffset.dy * height,
                                              ),
                                              child: const ExcludeSemantics(
                                                child: Image(
                                                  key: ValueKey('large-burger'),
                                                  image: AssetImage(
                                                    'assets/images/burger_stack.png',
                                                  ),
                                                  fit: BoxFit.contain,
                                                  alignment:
                                                      Alignment.bottomLeft,
                                                  filterQuality:
                                                      FilterQuality.high,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: width * 0.36,
                                            bottom: -1,
                                            width: width * 0.42,
                                            height: height * 0.18,
                                            child: Transform.translate(
                                              offset: Offset(
                                                smallBurgerOffset.dx * width,
                                                smallBurgerOffset.dy * height,
                                              ),
                                              child: Transform.scale(
                                                scale: smallBurgerScale,
                                                alignment:
                                                    Alignment.bottomCenter,
                                                child: const ExcludeSemantics(
                                                  child: Image(
                                                    key: ValueKey(
                                                      'small-burger',
                                                    ),
                                                    image: AssetImage(
                                                      'assets/images/burger_classic.png',
                                                    ),
                                                    fit: BoxFit.contain,
                                                    alignment:
                                                        Alignment.bottomCenter,
                                                    filterQuality:
                                                        FilterQuality.high,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
