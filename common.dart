import 'package:flutter/material.dart';
import '../theme.dart';
import 'primary_button.dart';

// ---------- navigation helpers ----------
Future<T?> go<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute<T>(builder: (_) => page));

void backToRoot(BuildContext context) => Navigator.of(context).popUntil((r) => r.isFirst);

void toast(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(message),
    action: actionLabel == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
  ));
}

Future<bool> confirmDialog(BuildContext context,
    {required String title, required String text, String confirmLabel = 'Yes', String cancelLabel = 'Cancel'}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(cancelLabel)),
        TextButton(onPressed: () => Navigator.pop(c, true), child: Text(confirmLabel)),
      ],
    ),
  );
  return r == true;
}

// ---------- bars ----------
PreferredSizeWidget appBarFor(BuildContext context, String title) {
  return AppBar(
    backgroundColor: AppColors.surface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    automaticallyImplyLeading: false,
    titleSpacing: 0,
    shape: const Border(bottom: BorderSide(color: AppColors.border)),
    leading: IconButton(
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back, color: AppColors.text),
      onPressed: () => Navigator.maybePop(context),
    ),
    title: Text(title, style: Theme.of(context).textTheme.titleLarge),
  );
}

class TabHeader extends StatelessWidget {
  const TabHeader({super.key, required this.title, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: Gap.md),
      decoration: const BoxDecoration(color: AppColors.surface, border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

// ---------- banner art (replace with exported Figma PNGs if you like) ----------
class ArtBanner extends StatelessWidget {
  const ArtBanner({super.key, required this.art, this.height = 140, this.radius = 0});
  final String art;
  final double height, radius;

  static const _grad = <String, List<Color>>{
    'code': [Color(0xFF4338CA), Color(0xFF1E1B4B)],
    'laptop': [Color(0xFF0F766E), Color(0xFF134E4A)],
    'camera': [Color(0xFFF59E0B), Color(0xFFDB2777)],
    'fair': [Color(0xFF1D4ED8), Color(0xFF0F172A)],
    'auditorium': [Color(0xFF4338CA), Color(0xFF1E1B4B)],
    'seminar': [Color(0xFFB45309), Color(0xFF451A03)],
    'lab': [Color(0xFF0E7490), Color(0xFF083344)],
    'ground': [Color(0xFF15803D), Color(0xFF052E16)],
  };
  static const _icon = <String, IconData>{
    'code': Icons.code,
    'laptop': Icons.laptop_mac,
    'camera': Icons.photo_camera,
    'fair': Icons.work_outline,
    'auditorium': Icons.theater_comedy,
    'seminar': Icons.slideshow,
    'lab': Icons.computer,
    'ground': Icons.park,
  };

  @override
  Widget build(BuildContext context) {
    final colors = _grad[art] ?? _grad['code']!;
    // Figma illustration from assets/images/<art>.png; falls back to the gradient
    // if the file does not exist yet (fair, lab, ground).
    final fallback = Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight)),
      child: Center(child: Icon(_icon[art] ?? Icons.event, size: 64, color: Colors.white70)),
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Image.asset(
            'assets/images/$art.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
          ),
        ),
      ),
    );
  }
}

// ---------- cards and messages ----------
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.all(Gap.md), child: child)),
    );
  }
}

class SelectCard extends StatelessWidget {
  const SelectCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
    this.accent = AppColors.primary,
    this.centered = false,
    this.leadingIcon,
  });
  final String title;
  final String? subtitle;
  final bool selected, centered;
  final VoidCallback onTap;
  final Color accent;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final tint = accent == AppColors.secondary ? const Color(0xFFCCFBF1) : AppColors.primaryTint;
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: Material(
        color: selected ? tint : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? accent : (centered ? accent : AppColors.border), width: selected ? 3 : (centered ? 1.5 : 1)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: 12),
              child: Row(children: [
                if (leadingIcon != null) ...[Icon(leadingIcon, color: accent), const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          textAlign: centered ? TextAlign.center : TextAlign.start,
                          style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700, color: centered ? accent : AppColors.text)),
                      if (subtitle != null) Text(subtitle!, style: t.bodySmall),
                    ],
                  ),
                ),
                if (selected) Icon(Icons.check_circle, color: accent),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.errorBg, borderRadius: BorderRadius.circular(8)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.warning_rounded, size: 20, color: AppColors.error),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppColors.error, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.text, this.icon = Icons.info_outline});
  final String text;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.primaryTint, borderRadius: BorderRadius.circular(8)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 20, color: AppColors.primaryDark),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class StateMessage extends StatelessWidget {
  const StateMessage({super.key, required this.icon, required this.title, required this.text, this.image, this.actionLabel, this.onAction});
  final IconData icon;
  /// Optional Figma illustration (asset path) shown instead of the icon.
  final String? image;
  final String title, text;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.lg),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (image != null)
            ExcludeSemantics(child: Image.asset(image!, height: 120, errorBuilder: (_, __, ___) => Icon(icon, size: 56, color: AppColors.textMuted)))
          else
            Icon(icon, size: 56, color: AppColors.textMuted),
          const SizedBox(height: Gap.md),
          Text(title, style: t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: Gap.sm),
          Text(text, style: t.bodyMedium, textAlign: TextAlign.center),
          if (actionLabel != null) ...[
            const SizedBox(height: Gap.lg),
            SizedBox(width: 220, child: PrimaryButton(label: actionLabel!, onPressed: onAction)),
          ],
        ]),
      ),
    );
  }
}

/// Loads data and shows the loading, error and empty states for us.
class AsyncBody<T> extends StatefulWidget {
  const AsyncBody({
    super.key,
    required this.load,
    required this.builder,
    required this.errorText,
    this.isEmpty,
    this.empty,
  });
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, VoidCallback reload) builder;
  final String errorText;
  final bool Function(T data)? isEmpty;
  final Widget? empty;

  @override
  State<AsyncBody<T>> createState() => _AsyncBodyState<T>();
}

class _AsyncBodyState<T> extends State<AsyncBody<T>> {
  late Future<T> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  void _reload() => setState(() => _future = widget.load());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (snap.hasError) {
          return StateMessage(
            icon: Icons.cloud_off,
            title: widget.errorText,
            text: 'Check your internet connection and try again.',
            actionLabel: 'Try again',
            onAction: _reload,
          );
        }
        final data = snap.data as T;
        if (widget.isEmpty != null && widget.isEmpty!(data)) {
          return widget.empty ?? const SizedBox.shrink();
        }
        return widget.builder(context, data, _reload);
      },
    );
  }
}

/// Status row used on pass cards: icon + word, never colour alone.
class StatusLine extends StatelessWidget {
  const StatusLine({super.key, required this.icon, required this.color, required this.text});
  final IconData icon;
  final Color color;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 6),
      Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 14))),
    ]);
  }
}

Color societyColor(String code) {
  switch (code) {
    case 'ACM':
      return AppColors.primary;
    case 'CC':
      return const Color(0xFF1D4ED8);
    case 'PS':
      return const Color(0xFFDB2777);
    case 'GDG':
      return AppColors.secondary;
    default:
      return AppColors.primaryDark;
  }
}

class SocietyAvatar extends StatelessWidget {
  const SocietyAvatar({super.key, required this.code, this.radius = 16});
  final String code;
  final double radius;
  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: societyColor(code),
      child: Text(code, style: TextStyle(fontSize: radius < 20 ? 10 : 12, fontWeight: FontWeight.w700, color: Colors.white)),
    );
  }
}
