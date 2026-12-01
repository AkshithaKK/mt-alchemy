import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/learning/eq_assessment_page.dart';
import 'pages/site/about_page.dart';
import 'pages/site/auth_pages.dart';
import 'pages/site/catalogue_pages.dart';
import 'pages/site/coaching_page.dart';
import 'pages/site/contact_page.dart';
import 'pages/site/dashboard_page.dart';
import 'pages/site/home_page.dart';
import 'pages/site/impact_stories_page.dart';
import 'pages/site/insights_page.dart';
import 'pages/site/organizations_page.dart';
import 'pages/site/programmes_page.dart';
import 'pages/site/services_page.dart';
import 'state/app_state.dart';
import 'state/cart.dart';
import 'theme.dart';
import 'widgets/ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => Cart()),
      ],
      child: const MTAlchemyApp(),
    ),
  );
}

class MTAlchemyApp extends StatelessWidget {
  const MTAlchemyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MT Alchemy',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const MainWebsite(),
    );
  }
}

class MainWebsite extends StatefulWidget {
  const MainWebsite({super.key});

  @override
  State<MainWebsite> createState() => _MainWebsiteState();
}

/// A top-level menu entry. Entries with [children] open a dropdown on wide
/// screens and an expandable group in the drawer.
class _MenuItem {
  final String page;
  final List<String> children;
  const _MenuItem(this.page, [this.children = const []]);
}

class _MainWebsiteState extends State<MainWebsite> {
  String currentPage = 'Home';
  Object? currentArg;

  /// Top-level navigation, in the order given in the employer's scope document.
  static const menu = [
    _MenuItem('Home'),
    _MenuItem('About', ['About', 'Impact Stories']),
    _MenuItem('Services', [
      'Services',
      'Organizations',
      'Corporate Programmes',
      'Individual Coaching',
    ]),
    _MenuItem('Upskilling', ['Upskilling', 'EQ Assessment']),
    _MenuItem('Store'),
    _MenuItem('Insights'),
    _MenuItem('Contact'),
  ];

  /// Friendlier labels inside dropdowns.
  static const labels = {
    'About': 'About MT Alchemy',
    'Services': 'Services for Corporates',
    'Upskilling': 'Learning Hub',
    'EQ Assessment': 'EQ Self-Assessment',
  };

  static const wideBreakpoint = 1100.0;

  @override
  void initState() {
    super.initState();
    AppNav.register(navigate);
  }

  void navigate(String page, [Object? arg]) {
    setState(() {
      currentPage = page;
      currentArg = arg;
    });
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    context.read<Cart>().clear();
    navigate('Home');
  }

  bool _inGroup(_MenuItem item) =>
      item.page == currentPage || item.children.contains(currentPage);

  Widget _buildPage(AppState app) {
    Widget login() => LoginPage(
          onRegister: () => navigate('Register'),
          onLoginSuccess: (_) async {
            await app.refreshProfile();
            navigate('Dashboard');
          },
        );
    switch (currentPage) {
      case 'About':
        return const AboutPage();
      case 'Impact Stories':
        return ImpactStoriesPage(initialFilter: currentArg as String?);
      case 'Services':
        return const ServicesPage();
      case 'Organizations':
        return const OrganizationsPage();
      case 'Corporate Programmes':
        return const ProgrammesPage();
      case 'Individual Coaching':
        return const CoachingPage();
      case 'Upskilling':
        return LearningPage(initialCategory: currentArg as String?);
      case 'EQ Assessment':
        return const EqAssessmentPage();
      case 'Store':
        return StorePage(onCart: () => navigate('Cart'));
      case 'Insights':
        return const InsightsPage();
      case 'Cart':
        return CartPage(onShop: () => navigate('Store'));
      case 'Login':
        return login();
      case 'Register':
        return RegisterPage(onLogin: () => navigate('Login'));
      case 'Dashboard':
        return app.isLoggedIn
            ? DashboardPage(role: app.role, onNavigate: navigate, onSignOut: signOut)
            : login();
      case 'Contact':
        return ContactPage(initialType: currentArg as String?);
      default:
        return const HomePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final cart = context.watch<Cart>();
    final wide = MediaQuery.sizeOf(context).width > wideBreakpoint;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        titleSpacing: 24,
        title: Semantics(
          button: true,
          label: 'MT Alchemy home',
          child: InkWell(
            onTap: () => navigate('Home'),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome, color: purple, size: 30),
                SizedBox(width: 9),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MT ALCHEMY',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'CONSULTANCY • TRAINING',
                      style: TextStyle(fontSize: 9, letterSpacing: 1, color: yellow),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          if (wide) ...[
            for (final item in menu) _desktopItem(item),
            if (app.isLoggedIn) _navButton('Dashboard', 'Dashboard', currentPage == 'Dashboard'),
          ],
          IconButton(
            tooltip: 'Shopping cart',
            onPressed: () => navigate('Cart'),
            icon: Badge(
              label: Text('${cart.count}'),
              isLabelVisible: !cart.isEmpty,
              child: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20, left: 4),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
              ),
              onPressed: () => navigate(app.isLoggedIn ? 'Dashboard' : 'Login'),
              child: Text(app.isLoggedIn ? 'My Dashboard' : 'Sign in'),
            ),
          ),
        ],
      ),
      drawer: wide ? null : _drawer(app),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final slide = Tween<Offset>(
            begin: const Offset(0.025, 0),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
        child: KeyedSubtree(
          key: ValueKey('$currentPage|$currentArg'),
          child: _buildPage(app),
        ),
      ),
    );
  }

  Widget _navButton(String page, String label, bool selected) => TextButton(
        onPressed: () => navigate(page),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? yellow : Colors.white,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      );

  Widget _desktopItem(_MenuItem item) {
    final selected = _inGroup(item);
    if (item.children.isEmpty) return _navButton(item.page, item.page, selected);
    return PopupMenuButton<String>(
      tooltip: '${item.page} menu',
      offset: const Offset(0, 48),
      onSelected: navigate,
      itemBuilder: (_) => [
        for (final child in item.children)
          PopupMenuItem(
            value: child,
            child: Row(children: [
              Icon(_pageIcon(child), size: 18, color: navy),
              const SizedBox(width: 10),
              Text(labels[child] ?? child,
                  style: TextStyle(
                      fontWeight: child == currentPage ? FontWeight.bold : FontWeight.normal)),
            ]),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(
            item.page,
            style: TextStyle(
              color: selected ? yellow : Colors.white,
              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          Icon(Icons.expand_more, size: 18, color: selected ? yellow : Colors.white70),
        ]),
      ),
    );
  }

  Widget _drawer(AppState app) {
    Widget tile(String page, {double indent = 0}) => ListTile(
          contentPadding: EdgeInsets.only(left: 16 + indent, right: 16),
          leading: Icon(_pageIcon(page)),
          title: Text(indent > 0 ? (labels[page] ?? page) : page),
          selected: currentPage == page,
          onTap: () {
            Navigator.pop(context);
            navigate(page);
          },
        );
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            const ListTile(
              leading: Icon(Icons.auto_awesome, color: purple),
              title: Text('MT ALCHEMY', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const Divider(),
            for (final item in menu)
              if (item.children.isEmpty)
                tile(item.page)
              else
                ExpansionTile(
                  leading: Icon(_pageIcon(item.page)),
                  title: Text(item.page),
                  initiallyExpanded: _inGroup(item),
                  shape: const Border(),
                  children: [for (final c in item.children) tile(c, indent: 16)],
                ),
            const Divider(),
            tile('Cart'),
            tile(app.isLoggedIn ? 'Dashboard' : 'Login'),
          ],
        ),
      ),
    );
  }

  IconData _pageIcon(String page) {
    switch (page) {
      case 'Home':
        return Icons.home_outlined;
      case 'About':
        return Icons.info_outline;
      case 'Impact Stories':
        return Icons.auto_stories_outlined;
      case 'Services':
        return Icons.business_center_outlined;
      case 'Organizations':
        return Icons.apartment_outlined;
      case 'Corporate Programmes':
        return Icons.event_note_outlined;
      case 'Individual Coaching':
        return Icons.person_search_outlined;
      case 'Upskilling':
        return Icons.school_outlined;
      case 'EQ Assessment':
        return Icons.psychology_alt_outlined;
      case 'Store':
        return Icons.storefront_outlined;
      case 'Insights':
        return Icons.lightbulb_outline;
      case 'Cart':
        return Icons.shopping_cart_outlined;
      case 'Contact':
        return Icons.mail_outline;
      case 'Dashboard':
        return Icons.dashboard_outlined;
      default:
        return Icons.login;
    }
  }
}
