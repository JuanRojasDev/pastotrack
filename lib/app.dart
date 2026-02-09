import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection_container.dart';
import 'features/pasto/presentation/bloc/pasto_bloc.dart';
import 'features/pasto/presentation/cubit/pasto_entries_cubit.dart';
import 'features/pasto/presentation/cubit/gemini_cubit.dart';
import 'features/pasto/presentation/pages/pasto_form_page.dart';
import 'features/pasto/presentation/pages/settings_page.dart';
import 'features/pasto/presentation/pages/help_page.dart';
import 'features/pasto/presentation/pages/pasto_pending_entries_page.dart';
import 'features/pasto/presentation/pages/pasto_remote_entries_page.dart';
import 'features/pasto/presentation/pages/splash_page.dart';

class PastoApp extends StatelessWidget {
  const PastoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<PastoBloc>()),
        BlocProvider(create: (_) => sl<PastoEntriesCubit>()),
        BlocProvider(create: (_) => sl<GeminiCubit>()),
      ],
      child: MaterialApp(
        title: 'PastoApp',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.light,
          colorScheme:
              ColorScheme.fromSeed(
                seedColor: const Color(0xFF7AC663),
                brightness: Brightness.light,
              ).copyWith(
                primary: const Color(0xFF7AC663),
                secondary: const Color(0xFF1B5E20),
                tertiary: const Color(0xFFFFCF57),
                surface: const Color.fromARGB(255, 255, 255, 255),
                surfaceContainerLow: const Color.fromARGB(255, 255, 255, 255),
                surfaceContainer: const Color(0xFFF2EBDD),
                surfaceContainerHigh: const Color.fromARGB(255, 255, 255, 255),
                onPrimary: Colors.white,
                onSurface: const Color(0xFF2A3B2F),
              ),
          scaffoldBackgroundColor: const Color.fromARGB(255, 255, 255, 255),
          textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme),
          cardTheme: CardThemeData(
            color: const Color.fromARGB(255, 255, 255, 255),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFC9D9C3)),
            ),
          ),
          dividerColor: const Color(0xFFC9D9C3),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: Color(0xFF1F3B27),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color.fromARGB(255, 255, 255, 255),
            hintStyle: const TextStyle(color: Color(0xFF7A8F7F)),
            labelStyle: const TextStyle(color: Color(0xFF5E7A67)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFC9D9C3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFC9D9C3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF7AC663)),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF7AC663),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              minimumSize: const Size.fromHeight(56),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF1B5E20),
              side: const BorderSide(color: Color(0xFF1B5E20)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF1B5E20),
            ),
          ),
          chipTheme: const ChipThemeData(
            backgroundColor: Color(0xFFE7F2E2),
            selectedColor: Color(0xFF7AC663),
            labelStyle: TextStyle(color: Color(0xFF1F3B27)),
            secondaryLabelStyle: TextStyle(color: Color(0xFF1F3B27)),
          ),
          useMaterial3: true,
        ),
        home: const SplashPage(),
        routes: {
          PastoFormPage.routeName: (_) => const PastoFormPage(),
          PastoPendingEntriesPage.routeName: (_) =>
              const PastoPendingEntriesPage(),
          PastoRemoteEntriesPage.routeName: (_) =>
              const PastoRemoteEntriesPage(),
          SettingsPage.routeName: (_) => const SettingsPage(),
          HelpPage.routeName: (_) => const HelpPage(),
        },
      ),
    );
  }
}
