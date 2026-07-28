import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_admin_page.dart'; // Siguraduhing katabi ito ng main.dart sa lib folder

Future<void> main() async {
  // 1. Sinisigurado nito na initialized ang Flutter bindings bago mag-run ang Supabase
  WidgetsFlutterBinding.ensureInitialized();

  // 2. I-initialize ang Supabase gamit ang iyong totoong Project ID at URL
  await Supabase.initialize(
    url: 'https://ccbbbskddldpfhelqgqw.supabase.co', // ✅ CONFIGURADO NA: Galing sa iyong Project ID
   publishableKey:'sb_publishable_R0QNBRgddJXgOuygtCwCVg_n7f-4TqV', 
  );

  runApp(const AdminFranchiseApp());}

// Global variable para magamit ang Supabase Client kahit saang dako ng app
final supabase = Supabase.instance.client;

class AdminFranchiseApp extends StatelessWidget {
  const AdminFranchiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Franchise Management - TRD Tabaco City',
      debugShowCheckedModeBanner: false, // Tinatanggal ang "Debug" banner sa screen
      theme: ThemeData(
        useMaterial3: true, // Para sa mas modernong hitsura ng UI
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F1424), // Tugma sa madilim na asul ng iyong brand/UI theme
          brightness: Brightness.light,
        ),
      ),
      home: const LoginAdminPage(), // Unang screen na bubukas kapag ni-run ang app
    );
  }
}