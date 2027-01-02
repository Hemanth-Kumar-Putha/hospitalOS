import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../themes/app_theme.dart';
import '../widgets/site_footer.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  static const String email = 'putha.hemanth@gmail.com';
  static const String linkedInUrl =
      'https://www.linkedin.com/in/hemanth-kumar-putha/';
  static const String githubUrl = 'https://github.com/Hemanth-Kumar-Putha';
  static const String githubRepoUrl =
      'https://github.com/Hemanth-Kumar-Putha/hospitalOS';
  static const String instagramUrl =
      'https://www.instagram.com/hemanth_kumar_putha/';

  void _copyValue(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard: $value')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact & Developer Info'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF10141C),
                    Color(0xFF18202C),
                    Color(0xFF0B0E13),
                  ],
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.6),
                          ),
                        ),
                        child: const Text(
                          'CONTACT & CONNECT',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Hemanth Kumar Putha',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Creator & Developer of HospitalOS. Reach out via email or connect on LinkedIn, GitHub, and Instagram.',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 32),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final crossCount = constraints.maxWidth >= 700 ? 2 : 1;
                          return GridView.count(
                            crossAxisCount: crossCount,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: crossCount == 2 ? 2.4 : 2.6,
                            children: [
                              _contactCard(
                                context: context,
                                icon: Icons.email_outlined,
                                title: 'Email',
                                subtitle: email,
                                accent: AppColors.primary,
                              ),
                              _contactCard(
                                context: context,
                                icon: Icons.work_outline,
                                title: 'LinkedIn',
                                subtitle: linkedInUrl,
                                accent: const Color(0xFF4EA8DE),
                              ),
                              _contactCard(
                                context: context,
                                icon: Icons.code,
                                title: 'GitHub',
                                subtitle: githubUrl,
                                accent: AppColors.textPrimary,
                              ),
                              _contactCard(
                                context: context,
                                icon: Icons.camera_alt_outlined,
                                title: 'Instagram',
                                subtitle: instagramUrl,
                                accent: const Color(0xFFE1306C),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.folder_open,
                            color: AppColors.primary,
                          ),
                          title: const Text(
                            'HospitalOS GitHub Repository',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: const SelectableText(githubRepoUrl),
                          trailing: IconButton(
                            tooltip: 'Copy Repository URL',
                            icon: const Icon(Icons.copy),
                            onPressed: () => _copyValue(
                              context,
                              'Repository URL',
                              githubRepoUrl,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SiteFooter(),
          ],
        ),
      ),
    );
  }

  Widget _contactCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accent,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    subtitle,
                    maxLines: 2,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Copy $title',
              icon: const Icon(Icons.copy, size: 20),
              onPressed: () => _copyValue(context, title, subtitle),
            ),
          ],
        ),
      ),
    );
  }
}
