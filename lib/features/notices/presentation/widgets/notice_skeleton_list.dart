import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/theme/app_tokens.dart';

/// Placeholder rows shown while notices load. Pulses gently, and holds
/// still when the system asks for reduced motion.
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key, this.rows = 5});

  final int rows;

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.skeletonPulse,
    lowerBound: 0.45,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Semantics(
      label: context.tr(LocaleKeys.notices_loading_a11y),
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _pulse,
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              spacing.lg,
              spacing.sm,
              spacing.lg,
              spacing.xl,
            ),
            itemCount: widget.rows,
            separatorBuilder: (_, _) => SizedBox(height: spacing.lg),
            itemBuilder: (_, _) => const _SkeletonRow(),
          ),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final sizes = context.sizes;
    final spacing = context.spacing;
    return Row(
      children: [
        _Block(
          width: sizes.iconTile + spacing.xs,
          height: sizes.iconTile + spacing.xs,
          radius: context.radii.smAll,
        ),
        SizedBox(width: spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Block(
                width: double.infinity,
                height: sizes.skeletonLine,
                radius: context.radii.pillAll,
              ),
              SizedBox(height: spacing.sm),
              FractionallySizedBox(
                widthFactor: 0.55,
                child: _Block(
                  width: double.infinity,
                  height: sizes.skeletonLine,
                  radius: context.radii.pillAll,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.width,
    required this.height,
    required this.radius,
  });

  final double width;
  final double height;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.appColors.skeleton,
      borderRadius: radius,
    ),
  );
}
