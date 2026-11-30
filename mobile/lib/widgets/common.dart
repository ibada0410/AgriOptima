/// Shared building blocks: page scaffold with the demo badge, loading / empty /
/// error states and the "last updated" line.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/api_client.dart';
import '../core/theme.dart';
import '../data/repository.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/models.dart';
import '../state/providers.dart';
import 'brand.dart';

extension Localised on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}

String errorText(AppLocalizations l, Object error) {
  if (error is! ApiException) return l.errorGeneric;
  return switch (error.kind) {
    ApiErrorKind.offline => l.errorOffline,
    ApiErrorKind.server => l.errorServer,
    ApiErrorKind.notReady => l.errorNotReady,
    // a failed log-in carries its own explanation
    ApiErrorKind.unauthorized => error.message.isEmpty ? l.errorUnauthorized : error.message,
    ApiErrorKind.validation => error.message,
  };
}

/// Persistent, unobtrusive notice shown while the API reports synthetic data.
class DemoBanner extends ConsumerWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(healthProvider); // makes the flags known as early as possible
    final flags = ref.watch(demoFlagsProvider);
    final synthetic = [
      for (final e in flags.entries)
        if (e.value) e.key,
    ];
    if (synthetic.isEmpty) return const SizedBox.shrink();
    return Material(
      key: const Key('demo-badge'),
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(context.l10n.demoTitle),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.demoExplain),
                  const SizedBox(height: 12),
                  for (final key in synthetic)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text('• ${context.l10n.demoInput(key)}'),
                    ),
                ],
              ),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.close))],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: wheatGold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: wheatGold.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                const Icon(Icons.science_outlined, size: 16, color: wheatGold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.demoStrip,
                    style: context.text.labelMedium?.copyWith(color: const Color(0xFFFCE7B6)),
                  ),
                ),
                const Icon(Icons.info_outline, size: 16, color: wheatGold),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AgriScaffold extends StatelessWidget {
  const AgriScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.floatingActionButton,
    this.showSettings = false,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final bool showSettings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: nightField,
      appBar: AppBar(
        title: Text(title),
        flexibleSpace: const FieldBackground(),
        actions: [
          ...actions,
          if (showSettings)
            IconButton(
              key: const Key('open-settings'),
              tooltip: context.l10n.settings,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/settings'),
            ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: floatingActionButton,
      body: Column(
        children: [
          const DemoBanner(),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.xl)),
              child: Material(
                color: context.colors.surface,
                child: SafeArea(top: false, child: body),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Scrollable page content, centred and limited in width on large screens.
class PageList extends StatelessWidget {
  const PageList({super.key, required this.children, this.onRefresh});

  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 40),
      children: [
        for (final child in children)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
      ],
    );
    return onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, this.title, required this.child, this.onTap, this.icon});

  final String? title;
  final IconData? icon;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) ...[
                Row(
                  children: [
                    if (icon != null) ...[IconTile(icon: icon!, size: 40), const SizedBox(width: 12)],
                    Expanded(child: Text(title!, style: context.text.titleMedium)),
                    if (onTap != null)
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: context.colors.surfaceContainer, shape: BoxShape.circle),
                        child: Icon(
                          Directionality.of(context).name == 'rtl' ? Icons.chevron_left : Icons.chevron_right,
                          size: 20,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.body, this.action});

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTile(icon: icon, size: 88),
            const SizedBox(height: 20),
            Text(title, style: context.text.titleLarge, textAlign: TextAlign.center),
            if (body != null) ...[const SizedBox(height: 8), Text(body!, textAlign: TextAlign.center)],
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, this.onRetry, this.compact = false});

  final Object error;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final retry = onRetry == null
        ? null
        : FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: Text(context.l10n.retry));
    if (!compact) {
      return EmptyState(icon: Icons.cloud_off_outlined, title: errorText(context.l10n, error), action: retry);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Text(
            errorText(context.l10n, error),
            textAlign: TextAlign.center,
            style: TextStyle(color: context.colors.error),
          ),
          if (retry != null) ...[const SizedBox(height: 8), retry],
        ],
      ),
    );
  }
}

class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
  );
}

class LastUpdated extends StatelessWidget {
  const LastUpdated(this.result, {super.key, this.onDark = false});

  final Cached<Object?> result;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('d MMM, HH:mm', 'en').format(result.updatedAt);
    final style = context.text.bodySmall?.copyWith(
      color: onDark ? const Color(0xFFB9CBBE) : context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (result.fromCache) ...[
            Icon(Icons.wifi_off, size: 16, color: context.colors.error),
            Text(context.l10n.offlineShowing, style: style?.copyWith(color: context.colors.error)),
          ],
          Text(context.l10n.lastUpdated(time), style: style),
        ],
      ),
    );
  }
}

/// Loading / error / data switch for a cached API result.
class CachedView<T> extends StatelessWidget {
  const CachedView({
    super.key,
    required this.value,
    required this.builder,
    required this.onRetry,
    this.compact = false,
  });

  final AsyncValue<Cached<T>> value;
  final Widget Function(Cached<T>) builder;
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) => value.when(
    skipLoadingOnRefresh: false,
    data: builder,
    loading: () => const Loading(),
    error: (e, _) => ErrorState(error: e, onRetry: onRetry, compact: compact),
  );
}

/// Farm drop-down used by the screens that need a location.
class FarmPicker extends ConsumerWidget {
  const FarmPicker({super.key, required this.farm});

  final Farm farm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farms = ref.watch(farmsProvider).value?.data ?? [farm];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DropdownButtonFormField<int>(
        key: ValueKey('farm-picker-${farm.id}'),
        initialValue: farm.id,
        isExpanded: true,
        decoration: InputDecoration(labelText: context.l10n.chooseFarm, prefixIcon: const Icon(Icons.grass)),
        items: [
          for (final f in farms)
            DropdownMenuItem(
              value: f.id,
              child: Text('${f.name} · ${context.l10n.district(f.nearestDistrict)}', overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (id) {
          if (id != null) ref.read(selectedFarmIdProvider.notifier).select(id);
        },
      ),
    );
  }
}

/// Shows [builder] for the selected farm, or how to add one.
class WithFarm extends ConsumerWidget {
  const WithFarm({super.key, required this.builder});

  final Widget Function(Farm farm) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(selectedFarmProvider)
        .when(
          data: (farm) => farm == null ? const NoFarm() : builder(farm),
          loading: () => const Loading(),
          error: (e, _) => ErrorState(error: e, onRetry: () => ref.invalidate(farmsProvider)),
        );
  }
}

class NoFarm extends StatelessWidget {
  const NoFarm({super.key});

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.add_location_alt_outlined,
    title: context.l10n.noFarmTitle,
    body: context.l10n.noFarmBody,
    action: FilledButton.icon(
      key: const Key('add-first-farm'),
      onPressed: () => context.push('/farm'),
      icon: const Icon(Icons.add),
      label: Text(context.l10n.addFarm),
    ),
  );
}
