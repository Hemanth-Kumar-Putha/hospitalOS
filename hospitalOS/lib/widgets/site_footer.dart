import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../pages/contact_page.dart';
import '../themes/app_theme.dart';

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  void _copy(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied: $value')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 36),
      decoration: const BoxDecoration(
        color: AppColors.sidebar,
        border: Border(
          top: BorderSide(color: Color(0xFF252C38), width: 1),
        ),
      ),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 820;

              final brandCol = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'HospitalOS',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Next-Generation Hospital Management & Scheduling Platform.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Developed by Hemanth Kumar Putha',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );

              final linksCol = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'QUICK LINKS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _footerNav(context, 'Home', '/'),
                  _footerNav(context, 'Doctors', '/doctors'),
                  _footerNav(context, 'Contact', '/contact'),
                  _footerNav(context, 'Portal Login', '/login'),
                ],
              );

              final contactCol = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CONNECT WITH ME',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _footerInfoRow(
                    context,
                    Icons.email_outlined,
                    'Email',
                    ContactPage.email,
                  ),
                  _footerInfoRow(
                    context,
                    Icons.work_outline,
                    'LinkedIn',
                    ContactPage.linkedInUrl,
                  ),
                  _footerInfoRow(
                    context,
                    Icons.code,
                    'GitHub',
                    ContactPage.githubUrl,
                  ),
                  _footerInfoRow(
                    context,
                    Icons.camera_alt_outlined,
                    'Instagram',
                    ContactPage.instagramUrl,
                  ),
                ],
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: brandCol),
                    const SizedBox(width: 32),
                    Expanded(flex: 1, child: linksCol),
                    const SizedBox(width: 32),
                    Expanded(flex: 2, child: contactCol),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  brandCol,
                  const SizedBox(height: 24),
                  linksCol,
                  const SizedBox(height: 24),
                  contactCol,
                ],
              );
            },
          ),
          const Divider(height: 36),
          const Text(
            '© 2027 HospitalOS • Hemanth Kumar Putha',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _footerNav(BuildContext context, String label, String route) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _footerInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return InkWell(
      onTap: () => _copy(context, label, value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$label: $value',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
