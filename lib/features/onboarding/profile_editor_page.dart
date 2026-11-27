import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/store/app_store.dart';
import 'profile_sections.dart';

/// Edit habit, quit time and reasons after onboarding.
class ProfileEditorPage extends ConsumerStatefulWidget {
  const ProfileEditorPage({super.key});

  @override
  ConsumerState<ProfileEditorPage> createState() => _ProfileEditorPageState();
}

class _ProfileEditorPageState extends ConsumerState<ProfileEditorPage> {
  late Profile _draft;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(appProvider).profile;
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.read(clockProvider)();
    final theme = Theme.of(context);
    void change(Profile p) => setState(() => _draft = p);
    Widget title(String key) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        context.tr(key),
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('profileTitle'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            title('obQuitTitle'),
            QuitTimeSection(value: _draft, now: now, onChanged: change),
            title('obHabitTitle'),
            HabitSection(value: _draft, onChanged: change),
            title('obReasonsTitle'),
            ReasonsSection(value: _draft, onChanged: change),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                ref.read(appProvider.notifier).updateProfile(_draft);
                context.pop();
              },
              child: Text(context.tr('save')),
            ),
          ],
        ),
      ),
    );
  }
}
