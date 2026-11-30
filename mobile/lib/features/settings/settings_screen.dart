/// Server address, language, units, theme and log out.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/units.dart';
import '../../state/providers.dart';
import '../../widgets/common.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final _url = TextEditingController(text: ref.read(settingsProvider).apiBaseUrl);
  bool _testing = false;
  String? _status;
  bool _ok = false;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _saveAndTest() async {
    final l = context.l10n;
    setState(() {
      _testing = true;
      _status = null;
    });
    await ref.read(settingsProvider.notifier).setApiUrl(_url.text);
    if (!mounted) return;
    _url.text = ref.read(settingsProvider).apiBaseUrl;
    try {
      ref.invalidate(healthProvider);
      final health = await ref.read(healthProvider.future);
      if (!mounted) return;
      setState(() {
        _ok = true;
        _status = health.status == 'ok' ? l.connectionOk : l.connectionDegraded;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _ok = false;
          _status = '${l.connectionFailed}. ${errorText(l, e)}';
        });
      }
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final loggedIn = ref.watch(authProvider.select((s) => s.loggedIn));

    Widget choice<T>(
      String title,
      List<(T, String)> options,
      T selected,
      ValueChanged<T> onSelected,
      String keyPrefix,
    ) => SectionCard(
      title: title,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (value, label) in options)
            ChoiceChip(
              key: Key('$keyPrefix-$label'),
              label: Text(label),
              selected: value == selected,
              onSelected: (_) => onSelected(value),
            ),
        ],
      ),
    );

    return AgriScaffold(
      title: l.settings,
      body: PageList(
        children: [
          SectionCard(
            title: l.serverSettings,
            icon: Icons.dns_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('api-url'),
                  controller: _url,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(labelText: l.apiUrl, helperText: l.apiUrlHelp, helperMaxLines: 3),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('test-connection'),
                  onPressed: _testing ? null : _saveAndTest,
                  icon: const Icon(Icons.wifi_tethering),
                  label: Text('${l.save} · ${l.testConnection}'),
                ),
                if (_status != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _status!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _ok ? context.colors.primary : context.colors.error),
                    ),
                  ),
              ],
            ),
          ),
          choice<String>(
            l.language,
            [('', l.languageSystem), ('en', 'English'), ('ur', 'اردو')],
            settings.languageCode ?? '',
            (v) => controller.setLanguage(v.isEmpty ? null : v),
            'lang',
          ),
          choice<AreaUnit>(
            l.areaUnit,
            [(AreaUnit.acre, l.acre), (AreaUnit.hectare, l.hectare)],
            settings.areaUnit,
            controller.setAreaUnit,
            'area',
          ),
          choice<YieldUnit>(
            l.yieldUnit,
            [(YieldUnit.maundPerAcre, l.maundPerAcre), (YieldUnit.tonnePerHectare, l.tonnePerHectare)],
            settings.yieldUnit,
            controller.setYieldUnit,
            'yield',
          ),
          Text(l.maundNote, style: context.text.bodySmall),
          choice<ThemeMode>(
            l.theme,
            [(ThemeMode.system, l.themeSystem), (ThemeMode.light, l.themeLight), (ThemeMode.dark, l.themeDark)],
            settings.themeMode,
            controller.setThemeMode,
            'theme',
          ),
          if (loggedIn) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const Key('logout'),
              onPressed: () => ref.read(authProvider.notifier).logout(),
              icon: const Icon(Icons.logout),
              label: Text(l.logout),
            ),
          ],
        ],
      ),
    );
  }
}
