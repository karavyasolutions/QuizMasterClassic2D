import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Disclaimer & Privacy Policy (opened from Settings). Same text as the
/// Sudoku and Jigsaw apps.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _intro =
      'This application is designed strictly for entertainment purposes only.';

  static const _sections = [
    (
      '1. User Responsibility',
      'You use this application entirely at your own risk. We are not responsible for any loss, damage or harm '
          'resulting from its use, to the extent permitted by applicable law.',
    ),
    (
      '2. Advertisements',
      'This application may display advertisements provided by third-party advertising partners. We are not '
          'responsible for third-party advertisements, products, services or external links.',
    ),
    (
      '3. Privacy',
      'We respect your privacy. The application or its third-party partners may collect certain information for '
          'advertising, analytics and app functionality, as described in the applicable privacy policy.',
    ),
    (
      '4. No Guarantee',
      'We do not guarantee uninterrupted, error-free operation or availability of the application. We are not '
          'liable for technical issues, device problems or data loss, to the extent permitted by law.',
    ),
    (
      '5. Acceptance',
      'By using this application, you agree to this disclaimer and applicable terms.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          Semantics(
            header: true,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Disclaimer & Privacy Policy',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: context.textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _intro,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.4,
              color: context.subtextColor,
            ),
          ),
          const SizedBox(height: 18),
          for (final (title, body) in _sections) ...[
            Semantics(
              header: true,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: context.textColor,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              style: TextStyle(height: 1.45, color: context.subtextColor),
            ),
            const SizedBox(height: 18),
          ],
          Text(
            'Thank you for playing! Enjoy responsibly.',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: context.textColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '© All Rights Reserved',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: context.subtextColor,
            ),
          ),
        ],
      ),
    );
  }
}
