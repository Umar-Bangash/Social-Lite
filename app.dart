import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_lite/features/auth/data/firebase_auth_repo.dart';
import 'package:social_lite/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_lite/features/auth/presentation/cubits/auth_states.dart';
import 'package:social_lite/features/auth/presentation/pages/auth_page.dart';
import 'package:social_lite/features/home/presentation/pages/home_page.dart';
import 'package:social_lite/features/profile/data/fire_and_supabase_profile_repo.dart';
import 'package:social_lite/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:social_lite/features/search/data/firebase_search_repo.dart';
import 'package:social_lite/features/search/presentation/cubits/search_cubit.dart';
import 'package:social_lite/features/storage/data/supabase_storage_repo.dart';
import 'package:social_lite/features/post/data/fire_supabase_post_repo.dart';
import 'package:social_lite/features/post/presentation/cubits/post_cubit.dart';
import 'package:social_lite/themes/theme_cubit.dart';

/* 

 APP - Root level
 -------------------------------------------------------------------------------
 Repositories for the DataBase (DB/db)
   - firebase
   - supabase

 Bloc provider: for the State Managment
   - auth
   - profile
   - post
   - search
   - theme

 Check Auth State:
   - unauthenticated -> AuthPage (login/register)
   - authenticated -> HomePage
 */

class SocialLite extends StatelessWidget {
  // auth repo
  final firebaseAuthRepo = FirebaseAuthRepo();
  // profile repo
  final firebaseProfileRepo = FireAndSupabaseProfileRepo();
  // storage repo
  final supabaseStorageRepo = SupabaseStorageRepo();
  // post repo
  final postRepo = FireSupabasePostRepo();
  // search repo
  final firebaseSearchRepo = FirebaseSearchRepo();
  SocialLite({super.key});

  @override
  Widget build(BuildContext context) {
    // provide cubit to app
    return MultiBlocProvider(
      // passing all cubits of app ..... !!
      providers: [
        // Auth Cubit
        BlocProvider<AuthCubit>(
          create:
              (context) => AuthCubit(authRepo: firebaseAuthRepo)..checkAuth(),
        ),
        // Profile Cubit
        BlocProvider<ProfileCubit>(
          create:
              (context) => ProfileCubit(
                profileRepo: firebaseProfileRepo,
                storageRepo: supabaseStorageRepo,
              ),
        ),
        // Post Cubit
        BlocProvider<PostCubit>(
          create:
              (context) => PostCubit(
                postRepo: postRepo,
                storageRepo: supabaseStorageRepo,
              ),
        ),
        // Search cubit
        BlocProvider<SearchCubit>(
          create: (context) => SearchCubit(searchRepo: firebaseSearchRepo),
        ),
        // Theme Cubit
        BlocProvider<ThemeCubit>(create: (context) => ThemeCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeData>(
        builder:
            (context, currentTheme) => MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: currentTheme,
              home: Scaffold(
                body: BlocConsumer<AuthCubit, AuthState>(
                  builder: (context, authState) {
                    debugPrint(authState.toString());

                    if (authState is UnAuthenticated) {
                      return AuthPage();
                    }

                    if (authState is Authenticated) {
                      return HomePage();
                    } else {
                      return const Center(child: CircularProgressIndicator());
                    }
                  },
                  // listen for any errors ... !!
                  listener: (context, state) {
                    if (state is AuthErrors) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(state.message)));
                    }
                  },
                ),
              ),
            ),
      ),
    );
  }
}
