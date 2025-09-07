import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:social_lite/app.dart';
import 'package:social_lite/config/firebase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase Setup
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Supabase Setup
  Supabase.initialize(
    url: 'https://yakahlcdkrxahukymbmq.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inlha2FobGNka3J4YWh1a3ltYm1xIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU0NTYwNjgsImV4cCI6MjA3MTAzMjA2OH0.kxuCiivHKF0b8pWVlKNs1bPLoX6QI3CRdRJv4wNpEbo',
  );
  runApp(SocialLite());
}
