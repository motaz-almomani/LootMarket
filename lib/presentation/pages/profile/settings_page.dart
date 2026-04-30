import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../l10n/app_localizations.dart';
import 'edit_profile_page.dart';
import '../auth/login_page.dart';
import '../../blocs/language/language_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        title: Text(l10n.settings),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 10),
          
          // Edit Profile
          ListTile(
            leading: const Icon(Icons.person, color: Colors.blueAccent),
            title: Text(l10n.editProfile, style: const TextStyle(color: Colors.white)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white24),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EditProfilePage(),
                ),
              );
            },
          ),
          
          const Divider(color: Colors.white10),

          // Language
          ListTile(
            leading: const Icon(Icons.language, color: Colors.blueAccent),
            title: Text(l10n.language, style: const TextStyle(color: Colors.white)),
            trailing: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                dropdownColor: const Color(0xFF1A1A2E),
                value: context.watch<LanguageCubit>().state.languageCode,
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(value: "en", child: Text("English")),
                  DropdownMenuItem(value: "ar", child: Text("العربية")),
                ],
                onChanged: (value) {
                  if (value != null) {
                    context.read<LanguageCubit>().changeLanguage(value);
                  }
                },
              ),
            ),
          ),

          const Divider(color: Colors.white10),

          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: Text(l10n.logout, style: const TextStyle(color: Colors.redAccent)),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
