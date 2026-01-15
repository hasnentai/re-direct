import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'dart:html' as html;

void main() {
  // Use path-based URL strategy instead of hash-based (#)
 usePathUrlStrategy();
  
  runApp(const MyApp());
}

final GoRouter _router = GoRouter(
  // Don't set initialLocation - let it use the current URL
  // This allows the backend redirect to work properly
  routes: [
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/homepage/:page',
      name: 'homepage',
      builder: (context, state) {
        // Get auth data from query parameters (passed from backend redirect)
        final username = state.uri.queryParameters['username'] ?? 'User';
        final token = state.uri.queryParameters['token'] ?? '';
        final page = state.pathParameters['page'] ?? 'chargeSelectionScreen';

        print('username: $username');
        print('token: $token');
        print('page: $page');
        
        return HomeScreen(
          username: username,
          token: token,
          page: page,
        );
      },
    ),
    // Support /home/:page route for cross-origin redirects (e.g., www.tds.com)
    GoRoute(
      path: '/home/:page',
      name: 'home',
      builder: (context, state) {
        // Get auth data from query parameters (passed from backend redirect)
        final username = state.uri.queryParameters['username'] ?? 'User';
        final token = state.uri.queryParameters['token'] ?? '';
        final page = state.pathParameters['page'] ?? 'chargeSelectionScreen';

        print('username: $username');
        print('token: $token');
        print('page: $page');
        
        return HomeScreen(
          username: username,
          token: token,
          page: page,
        );
      },
    ),
  ],
  // Redirect root path to login
  redirect: (context, state) {
    final location = state.uri.path;
    
    // If accessing root, redirect to login
    if (location == '/') {
      return '/login';
    }
    
    // Allow all other routes (homepage routes will handle their own auth)
    return null; // No redirect needed
  },
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Flutter Auth App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isLoading = false;

  // Backend URL - update this for production deployment
  // For local development: 'http://localhost:3000'
  // For production: Replace with your deployed backend URL (e.g., 'https://your-backend.onrender.com')
  static const String backendUrl = 'http://localhost:3000';
  // TODO: Update above to your production backend URL before deploying

  Future<void> _handleLogin() async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (kIsWeb) {
        // For web, get the current origin and construct callback URL
        // Backend will redirect directly to homepage/chargeSelectionScreen
        final currentOrigin = html.window.location.origin;
        final callbackUrl = '$currentOrigin/homepage/chargeSelectionScreen';
        
        // Open Node.js login page in same window
        final loginUrl = Uri.parse(
          '$backendUrl/login?callback=${Uri.encodeComponent(callbackUrl)}',
        );
        
        html.window.location.href = loginUrl.toString();
      } else {
        throw Exception('This app is designed for web only');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.deepPurple.shade400,
              Colors.purple.shade600,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    size: 80,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Welcome',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sign in to continue',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 48),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 48,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.deepPurple,
                              ),
                            ),
                          )
                        : const Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// HomeScreen that displays different pages based on the :page parameter
class HomeScreen extends StatelessWidget {
  final String username;
  final String token;
  final String page;

  const HomeScreen({
    super.key,
    required this.username,
    required this.token,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getPageTitle(page)),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.go('/login');
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _buildPageContent(context),
    );
  }

  String _getPageTitle(String page) {
    switch (page) {
      case 'chargeSelectionScreen':
        return 'Charge Selection';
      default:
        return 'Home';
    }
  }

  Widget _buildPageContent(BuildContext context) {
    switch (page) {
      case 'chargeSelectionScreen':
        return ChargeSelectionScreen(
          username: username,
          token: token,
        );
      default:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 80,
                color: Colors.orange,
              ),
              const SizedBox(height: 24),
              Text(
                'Page "$page" not found',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.go('/homepage/chargeSelectionScreen');
                },
                child: const Text('Go to Charge Selection'),
              ),
            ],
          ),
        );
    }
  }
}

// Charge Selection Screen
class ChargeSelectionScreen extends StatelessWidget {
  final String username;
  final String token;

  const ChargeSelectionScreen({
    super.key,
    required this.username,
    required this.token,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.charging_station,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 24),
            const Text(
              'Charge Selection',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Logged in as: $username',
              style: const TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 32),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Authentication Token:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      token,
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                // Example: Navigate to another sub-route
                context.go('/homepage/chargeSelectionScreen');
              },
              child: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}
