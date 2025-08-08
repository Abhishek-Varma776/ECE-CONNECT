import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/settings_provider.dart';

// Import screens
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/auth/profile_setup_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/jobs/job_detail_screen.dart';
import 'screens/jobs/post_job_screen.dart';
import 'screens/jobs/apply_job_screen.dart';
import 'screens/chat/chat_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/achievements/achievements_screen.dart';
import 'screens/courses/courses_screen.dart';
import 'screens/support/contact_support_screen.dart';
import 'screens/support/faqs_screen.dart';
import 'screens/support/terms_policies_screen.dart';

// Import providers
import 'providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await sb.Supabase.initialize(
    url: 'https://ihidnpaqccqwercidtge.supabase.co', // Replace with your Supabase URL
    anonKey: 'sb_publishable_sLoCyIyk-hlZIy2_5KvBMg_EbEvcfqo', // Replace with your Supabase anon key
  );
  
  runApp(const ProviderScope(child: VgntEceConnectApp()));
}

class VgntEceConnectApp extends ConsumerWidget {
  const VgntEceConnectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authStateAsync = ref.watch(authStateProvider);
    final settings = ref.watch(settingsProvider);
    
    return authStateAsync.when(
      data: (authState) {
        final double textScaleFactor = () {
          switch (settings.textSize) {
            case 'small':
              return 0.95;
            case 'large':
              return 1.10;
            default:
              return 1.0;
          }
        }();

        final Color seed = const Color(0xFF1976D2);

        ThemeData buildBaseTheme(Brightness brightness) {
          final colorScheme = ColorScheme.fromSeed(
            seedColor: seed,
            brightness: brightness,
          );
          final base = ThemeData(
            colorScheme: colorScheme,
            useMaterial3: true,
          );
          final textTheme = GoogleFonts.poppinsTextTheme(base.textTheme)
              .apply(fontSizeFactor: textScaleFactor);

          return base.copyWith(
            textTheme: textTheme,
            scaffoldBackgroundColor: colorScheme.surface,
            appBarTheme: AppBarTheme(
              centerTitle: true,
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: colorScheme.surface,
              foregroundColor: colorScheme.onSurface,
            ),
            cardTheme: CardThemeData(
              elevation: 1,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              isDense: true,
              filled: true,
              fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colorScheme.primary, width: 2),
              ),
            ),
            dialogTheme: DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            bottomSheetTheme: BottomSheetThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
        }

        final ThemeData lightTheme = buildBaseTheme(Brightness.light);
        final ThemeData darkTheme = buildBaseTheme(Brightness.dark);

        final ThemeMode themeMode = () {
          switch (settings.theme) {
            case 'dark':
              return ThemeMode.dark;
            case 'system':
              return ThemeMode.system;
            default:
              return ThemeMode.light;
          }
        }();

        return MaterialApp.router(
          title: 'VGNTECECONNECT',
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeMode,
          routerConfig: _createRouter(authState),
        );
      },
      loading: () => const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      error: (error, stackTrace) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Error: $error'),
          ),
        ),
      ),
    );
  }

  GoRouter _createRouter(sb.AuthState authState) {
    return GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final isLoggedIn = authState.session != null;
        final isOnAuthPage = state.matchedLocation == '/login' || 
                            state.matchedLocation == '/signup';
        
        if (!isLoggedIn && !isOnAuthPage) {
          return '/login';
        }
        
        if (isLoggedIn && isOnAuthPage) {
          return '/';
        }
        
        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignupScreen(),
        ),
        GoRoute(
          path: '/profile-setup',
          builder: (context, state) => const ProfileSetupScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/job/:id',
          builder: (context, state) => JobDetailScreen(
            jobId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/post-job',
          builder: (context, state) => const PostJobScreen(),
        ),
        GoRoute(
          path: '/apply-job/:id',
          builder: (context, state) => ApplyJobScreen(
            jobId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/chat/:userId',
          builder: (context, state) => ChatScreen(
            otherUserId: state.pathParameters['userId']!,
          ),
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminDashboardScreen(),
        ),
        GoRoute(
          path: '/achievements',
          builder: (context, state) => const AchievementsScreen(),
        ),
        GoRoute(
          path: '/courses',
          builder: (context, state) => const CoursesScreen(),
        ),
        GoRoute(
          path: '/contact-support',
          builder: (context, state) => const ContactSupportScreen(),
        ),
        GoRoute(
          path: '/faqs',
          builder: (context, state) => const FAQsScreen(),
        ),
        GoRoute(
          path: '/terms-policies',
          builder: (context, state) => const TermsPoliciesScreen(),
        ),
      ],
    );
  }
}
