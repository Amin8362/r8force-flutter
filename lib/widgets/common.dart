import 'package:flutter/material.dart';

import '../core/theme.dart';

/// صفحات موبایلی را روی پنجره‌های بزرگ دسکتاپ (PC) هم خوب نشان می‌دهد:
/// به‌جای کشیده‌شدن محتوا در کل عرض یک مانیتور، آن را در یک ستون با عرض
/// بیشینه در وسط صفحه قرار می‌دهد — نه به کوچکی یک قاب گوشی (آن‌طور که در
/// نسخهٔ اول پایتون بود)، بلکه یک ستون بزرگ و راحت برای خواندن روی PC.
Widget responsiveMobileBody(BuildContext context, Widget child) {
  final width = MediaQuery.of(context).size.width;
  if (width <= 640) return child;
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: child,
    ),
  );
}

/// کارت تپ‌شوندهٔ رنگی برای «حالت سرعتی» و «حالت بازی» در داشبورد.
class GradientActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const GradientActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          height: 128,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: colors.last.withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: Colors.white, size: 26),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// برچسب کوچک گرد — معادل Pill در نسخهٔ پایتون.
class Pill extends StatelessWidget {
  final String text;
  final Color background;
  final Color foreground;

  const Pill({
    super.key,
    required this.text,
    required this.background,
    this.foreground = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

/// کارت ساده با زمینهٔ surface و سایهٔ ملایم.
class Card2 extends StatelessWidget {
  final Widget child;
  final Palette palette;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const Card2({
    super.key,
    required this.child,
    required this.palette,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(palette.isDark ? 0.25 : 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: content,
    );
  }
}

/// نوار پایین با ۴ آیکن — معادل BottomNav.
class BottomNav extends StatelessWidget {
  final int currentIndex;
  final Palette palette;
  final ValueChanged<int> onChanged;

  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.palette,
    required this.onChanged,
  });

  static const _icons = [
    Icons.map_rounded,
    Icons.person_rounded,
    Icons.groups_rounded,
    Icons.settings_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: palette.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(_icons.length, (i) {
          final active = i == currentIndex;
          return IconButton(
            icon: Icon(_icons[i]),
            color: active ? palette.primary : palette.textMuted,
            onPressed: () => onChanged(i),
          );
        }),
      ),
    );
  }
}

/// نوار بالای صفحه با دکمهٔ بازگشت اختیاری و عنوان بلند که به‌طور خودکار
/// الیپس می‌شود (معادل TopBar._ElidingLabel).
class TopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Palette palette;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  const TopBar({
    super.key,
    required this.title,
    required this.palette,
    this.showBack = false,
    this.onBack,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: palette.surface,
      elevation: 0,
      foregroundColor: palette.text,
      leading: showBack
          ? IconButton(
              icon: const Icon(Icons.arrow_forward_rounded), // RTL: فلش رو به جلو یعنی بازگشت
              onPressed: onBack,
            )
          : null,
      automaticallyImplyLeading: false,
      title: Text(
        title,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
        style: TextStyle(fontWeight: FontWeight.w800, color: palette.text, fontSize: 16),
      ),
      actions: actions,
    );
  }
}

/// حباب گفتگوی مسکات (روباه در دبستان، ربات در بقیه).
class MascotBubble extends StatelessWidget {
  final String text;
  final String emoji;
  final Palette palette;

  const MascotBubble({
    super.key,
    required this.text,
    required this.palette,
    this.emoji = '🤖',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: palette.primary.withOpacity(0.15),
          child: Text(emoji, style: const TextStyle(fontSize: 18)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(text, style: TextStyle(color: palette.text, fontSize: 13)),
          ),
        ),
      ],
    );
  }
}
