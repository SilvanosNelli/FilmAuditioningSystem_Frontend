import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateBasedOnAuth();
  }

  void _navigateBasedOnAuth() async {
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    await authProvider.initialization;

    if (!mounted) return;
    
    if (authProvider.isLoggedIn) {
      // Route based on role
      final role = authProvider.userRole;
      
      if (role == 'TALENT') {
        Navigator.of(context).pushReplacementNamed('/talent_home');
      } else if (role == 'FILMMAKER') {
        Navigator.of(context).pushReplacementNamed('/filmmaker_home');
      } else if (role == 'ADMIN') {
        Navigator.of(context).pushReplacementNamed('/admin_dashboard');
      }
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.primary.withOpacity(0.12),
              colors.surface,
              colors.surface,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Film clapboard icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primary.withOpacity(0.12),
                  border: Border.all(
                    color: colors.primary.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.movie_creation_outlined,
                    size: 80,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Logo text
              Text(
                'CineFrame',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 16),
              // Subtitle
              Text(
                'Professional Film Auditions',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
