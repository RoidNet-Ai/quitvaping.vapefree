import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/strings.dart';
import '../../core/store/app_store.dart';

const _nhsUrl =
    'https://www.nhs.uk/live-well/quit-smoking/nhs-stop-smoking-services-help-you-quit/';
const _esUrl =
    'https://www.sanidad.gob.es/areas/promocionPrevencion/tabaco/ciudadania/dejarDeFumar/home.htm';
const _whoUrl =
    'https://www.who.int/campaigns/world-no-tobacco-day/2021/quitting-toolkit/toll-free-quitlines';

/// Quit lines (public, free) and a private support-buddy shortcut.
class SupportPage extends ConsumerStatefulWidget {
  const SupportPage({super.key});

  @override
  ConsumerState<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends ConsumerState<SupportPage> {
  late final TextEditingController _name;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final p = ref.read(appProvider).profile;
    _name = TextEditingController(text: p.buddyName);
    _phone = TextEditingController(text: p.buddyPhone);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  void _save() {
    final ctrl = ref.read(appProvider.notifier);
    final p = ref.read(appProvider).profile;
    ctrl.updateProfile(
      p.copyWith(buddyName: _name.text.trim(), buddyPhone: _phone.text.trim()),
    );
    FocusScope.of(context).unfocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = ref.watch(appProvider).profile;
    final hasBuddy = profile.buddyPhone.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('supportTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(context.tr('supportIntro'), style: theme.textTheme.bodyLarge),
          const SizedBox(height: 20),
          Text(
            context.tr('supportBuddy'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('supportBuddyHint'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: context.tr('buddyName')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: context.tr('buddyPhone')),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _save,
            child: Text(context.tr('buddySave')),
          ),
          if (hasBuddy) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _open('tel:${profile.buddyPhone}'),
              icon: const Icon(Icons.call_rounded),
              label: Text(
                context.tr('buddyCall', {
                  'name': profile.buddyName.isEmpty
                      ? profile.buddyPhone
                      : profile.buddyName,
                }),
              ),
            ),
          ],
          const SizedBox(height: 28),
          Text(
            context.tr('supportLines'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final line in _linesFor(
                  Localizations.localeOf(context).languageCode,
                ))
                  _LineTile(
                    text: context.tr(line.key),
                    icon: line.url == null
                        ? Icons.call_rounded
                        : Icons.open_in_new_rounded,
                    onTap: () => _open(line.url ?? 'tel:${line.tel}'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('supportDisclaimer'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({
    required this.text,
    required this.icon,
    required this.onTap,
  });
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
    title: Text(text),
    onTap: onTap,
  );
}

class _Line {
  const _Line(this.key, {this.tel, this.url});
  final String key;
  final String? tel;
  final String? url;
}

const _generalLines = [
  _Line('lineUs', tel: '18007848669'),
  _Line('lineCa', tel: '18663663667'),
  _Line('lineUk', url: _nhsUrl),
  _Line('lineWho', url: _whoUrl),
];

/// The user's own country line first (by app language), then the rest.
List<_Line> _linesFor(String lang) {
  final local = switch (lang) {
    'tr' => const _Line('lineTr', tel: '171'),
    'de' => const _Line('lineDe', tel: '08008313131'),
    'fr' => const _Line('lineFr', tel: '3989'),
    'es' => const _Line('lineEs', url: _esUrl),
    _ => null,
  };
  return [?local, ..._generalLines];
}
