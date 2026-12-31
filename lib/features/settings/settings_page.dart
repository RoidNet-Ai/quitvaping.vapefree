import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/purchases/pro.dart';
import '../../core/purchases/purchase_service.dart';
import '../../core/reminders.dart';
import '../../core/risk.dart';
import '../../core/store/app_store.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final ok = await ref.read(purchaseServiceProvider).restore();
    if (!context.mounted) return;
    if (ok) ref.read(proProvider.notifier).set(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr(ok ? 'pwRestored' : 'pwNothingToRestore')),
      ),
    );
  }

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _rearm(WidgetRef ref, BuildContext context) async {
    final a = ref.read(appProvider);
    await ref
        .read(reminderServiceProvider)
        .schedule(
          enabled: a.reminderOn,
          minutesOfDay: a.reminderMinutes,
          langCode: Localizations.localeOf(context).languageCode,
          profile: a.profile,
          now: ref.read(clockProvider)(),
          riskHours: a.riskOn
              ? riskHours(a.cravings, ref.read(clockProvider)())
              : const [],
        );
  }

  Future<void> _toggleReminder(
    BuildContext context,
    WidgetRef ref,
    bool on,
  ) async {
    final ctrl = ref.read(appProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final denied = context.tr('remDenied');
    if (on) {
      final ok = await ref.read(reminderServiceProvider).requestPermission();
      if (!ok) {
        messenger.showSnackBar(SnackBar(content: Text(denied)));
        return;
      }
    }
    ctrl.setReminder(on: on);
    if (context.mounted) await _rearm(ref, context);
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref) async {
    final a = ref.read(appProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: a.reminderMinutes ~/ 60,
        minute: a.reminderMinutes % 60,
      ),
    );
    if (picked == null) return;
    ref
        .read(appProvider.notifier)
        .setReminder(on: true, minutes: picked.hour * 60 + picked.minute);
    if (context.mounted) await _rearm(ref, context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final ctrl = ref.read(appProvider.notifier);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    Widget header(String text) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settingsTitle'))),
      body: SafeArea(
        child: ListView(
          children: [
            if (ref.watch(purchaseServiceProvider).configured)
              ListTile(
                leading: const Icon(Icons.workspace_premium_rounded),
                title: Text(context.tr('setProTitle')),
                subtitle: Text(
                  context.tr(
                    ref.watch(proProvider) ? 'setProActive' : 'setProUpsell',
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => ref.watch(proProvider)
                    ? _open(
                        Theme.of(context).platform == TargetPlatform.iOS
                            ? 'https://apps.apple.com/account/subscriptions'
                            : 'https://play.google.com/store/account/subscriptions',
                      )
                    : context.push('/paywall?t=settings'),
              ),
            if (ref.watch(purchaseServiceProvider).configured)
              ListTile(
                leading: const Icon(Icons.restore_rounded),
                title: Text(context.tr('pwRestore')),
                subtitle: Text(context.tr('setRestoreSub')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _restore(context, ref),
              ),
            header(context.tr('sectionJourney')),
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: Text(context.tr('profileTitle')),
              subtitle: Text(context.tr('profileSub')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/profile'),
            ),
            ListTile(
              leading: const Icon(Icons.trending_down_rounded),
              title: Text(context.tr('taperTitle')),
              subtitle: Text(context.tr('taperSub')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/taper'),
            ),
            header(context.tr('sectionGeneral')),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_active_outlined),
              title: Text(context.tr('remTitle')),
              subtitle: Text(context.tr('remSub')),
              value: app.reminderOn,
              onChanged: (on) => _toggleReminder(context, ref, on),
            ),
            if (app.reminderOn)
              ListTile(
                leading: const SizedBox(width: 24),
                title: Text(context.tr('remTime')),
                trailing: Text(
                  // Latin digits in every language (owner rule).
                  '${(app.reminderMinutes ~/ 60).toString().padLeft(2, '0')}:'
                  '${(app.reminderMinutes % 60).toString().padLeft(2, '0')}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => _pickTime(context, ref),
              ),
            if (app.reminderOn)
              SwitchListTile(
                secondary: const Icon(Icons.schedule_rounded),
                title: Text(context.tr('riskSetTitle')),
                subtitle: Text(context.tr('riskSetSub')),
                value: app.riskOn,
                onChanged: (on) async {
                  ref.read(appProvider.notifier).setRisk(on);
                  await _rearm(ref, context);
                },
              ),
            ListTile(
              leading: const Icon(Icons.language_rounded),
              title: Text(context.tr('language')),
              subtitle: Text(
                app.localeCode == 'system'
                    ? context.tr('langSystem')
                    : context.tr(_langKey(app.localeCode)),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => SafeArea(
                    child: RadioGroup<String>(
                      groupValue: app.localeCode,
                      onChanged: (v) {
                        ctrl.setLocale(v ?? 'system');
                        Navigator.pop(context);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<String>(
                            value: 'system',
                            title: Text(context.tr('langSystem')),
                          ),
                          for (final code in Strings.supported)
                            RadioListTile<String>(
                              value: code,
                              title: Text(context.tr(_langKey(code))),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: Text(context.tr('theme')),
              subtitle: Text(switch (app.themeCode) {
                'light' => context.tr('themeLight'),
                'dark' => context.tr('themeDark'),
                _ => context.tr('themeSystem'),
              }),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => SafeArea(
                    child: RadioGroup<String>(
                      groupValue: app.themeCode,
                      onChanged: (v) {
                        ctrl.setTheme(v ?? 'system');
                        Navigator.pop(context);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<String>(
                            value: 'system',
                            title: Text(context.tr('themeSystem')),
                          ),
                          RadioListTile<String>(
                            value: 'light',
                            title: Text(context.tr('themeLight')),
                          ),
                          RadioListTile<String>(
                            value: 'dark',
                            title: Text(context.tr('themeDark')),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            header(context.tr('sectionData')),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: Text(context.tr('resetData')),
              subtitle: Text(context.tr('resetDataSub')),
              onTap: () => _confirmErase(context, ctrl),
            ),
            header(context.tr('sectionSupport')),
            ListTile(
              leading: const Icon(Icons.support_agent_rounded),
              title: Text(context.tr('supportTile')),
              subtitle: Text(context.tr('supportTileSub')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/support'),
            ),
            ListTile(
              leading: const Icon(Icons.star_outline_rounded),
              title: Text(context.tr('rateApp')),
              onTap: () async {
                final review = InAppReview.instance;
                if (await review.isAvailable()) {
                  await review.requestReview();
                } else {
                  await review.openStoreListing(
                    appStoreId: AppConfig.appStoreId,
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: Text(context.tr('shareApp')),
              onTap: () {
                final box = context.findRenderObject() as RenderBox?;
                SharePlus.instance.share(
                  ShareParams(
                    text: context.tr('shareText', {
                      'name': context.tr('appName'),
                      'url': Platform.isIOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl,
                    }),
                    sharePositionOrigin: box == null
                        ? null
                        : box.localToGlobal(Offset.zero) & box.size,
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.feedback_outlined),
              title: Text(context.tr('feedback')),
              onTap: () => _feedbackSheet(context),
            ),
            ListTile(
              leading: const Icon(Icons.apps_rounded),
              title: Text(context.tr('ourApps')),
              onTap: () => _open(AppConfig.ourAppsUrl),
            ),
            ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: Text(context.tr('ourChannel')),
              subtitle: Text(context.tr('ourChannelSub')),
              onTap: () => _open(AppConfig.whatsappChannelUrl),
            ),
            header(context.tr('sectionLegal')),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(context.tr('privacyPolicy')),
              onTap: () => _open(AppConfig.privacyPolicyUrl),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(context.tr('termsOfUse')),
              onTap: () => _open(AppConfig.termsOfUseUrl),
            ),
            ListTile(
              leading: const Icon(Icons.health_and_safety_outlined),
              title: Text(context.tr('medicalNotice')),
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(context.tr('medicalNotice')),
                  content: Text(context.tr('medicalNoticeBody')),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(context.tr('close')),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.gavel_rounded),
              title: Text(context.tr('licenses')),
              onTap: () => showLicensePage(
                context: context,
                applicationName: context.tr('appName'),
              ),
            ),
            // ── Developer branding card (RoidNet standard) ──
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('developedBy'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('customAppPitch'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        children: [
                          TextButton.icon(
                            onPressed: () =>
                                _open(AppConfig.getWhatsappUrl(lang)),
                            icon: const Icon(Icons.chat_rounded, size: 18),
                            label: Text(context.tr('contactWhatsapp')),
                          ),
                          TextButton.icon(
                            onPressed: () => _open(AppConfig.roidnetUrl),
                            icon: const Icon(Icons.public_rounded, size: 18),
                            label: Text(context.tr('website')),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      FutureBuilder<PackageInfo>(
                        future: PackageInfo.fromPlatform(),
                        builder: (context, snap) => Text(
                          context.tr('version', {
                            'version': snap.hasData
                                ? '${snap.data!.version}+${snap.data!.buildNumber}'
                                : '—',
                          }),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmErase(BuildContext context, AppController ctrl) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('resetDataQ')),
        content: Text(context.tr('resetDataBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('delete')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ctrl.eraseAll();
      if (context.mounted) context.go('/onboarding');
    }
  }

  Future<void> _feedbackSheet(BuildContext context) async {
    final controller = TextEditingController();
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsetsDirectional.only(
          start: 20,
          end: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('feedback'),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 4,
              autofocus: true,
              decoration: InputDecoration(hintText: context.tr('feedbackHint')),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                final text = controller.text.trim();
                if (text.isEmpty) return;
                // Feedback goes to RoidNet support email via the user's
                // mail client: no backend, no account needed.
                final uri = Uri(
                  scheme: 'mailto',
                  path: AppConfig.supportEmail,
                  queryParameters: {
                    'subject': '${AppConfig.appNameEn} feedback',
                    'body': text,
                  },
                );
                await launchUrl(uri);
                if (context.mounted) Navigator.pop(context, true);
              },
              child: Text(context.tr('send')),
            ),
          ],
        ),
      ),
    );
    if (sent == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('feedbackThanks'))));
    }
  }
}

/// String key holding a language's own name, e.g. `langTr`.
String _langKey(String code) =>
    'lang${code[0].toUpperCase()}${code.substring(1)}';
