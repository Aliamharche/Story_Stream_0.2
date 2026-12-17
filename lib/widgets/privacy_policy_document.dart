import 'package:material_ui/material_ui.dart';

import '../data/privacy_policy.dart';

class PrivacyPolicyDocument extends StatelessWidget {
  const PrivacyPolicyDocument({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lines = privacyPolicyText.split('\n');
    return SelectionArea(
      child: ListView.builder(
        key: const Key('privacy-policy-scroll'),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
        itemCount: lines.length,
        itemBuilder: (context, index) {
          final line = lines[index];
          if (line.isEmpty) return const SizedBox(height: 10);
          if (line.startsWith('### ')) {
            return Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 5),
              child: Text(
                line.substring(4),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            );
          }
          if (line.startsWith('- ')) {
            return Padding(
              padding: const EdgeInsets.only(left: 5, bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(
                    child: SelectableText(
                      line.substring(2),
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
                    ),
                  ),
                ],
              ),
            );
          }

          final isEmphasized = line.startsWith('**') && line.endsWith('**');
          final displayLine = isEmphasized
              ? line.substring(2, line.length - 2)
              : line;
          return Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: SelectableText(
              displayLine,
              style:
                  (index < 3
                          ? theme.textTheme.titleMedium
                          : theme.textTheme.bodySmall)
                      ?.copyWith(
                        height: 1.5,
                        fontWeight: isEmphasized || index < 3
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
            ),
          );
        },
      ),
    );
  }
}
