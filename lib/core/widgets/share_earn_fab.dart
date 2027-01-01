import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../utils/referral_share.dart';

const _fabSize = 72.0;

/// Same yellow Share & Earn control on Local / Regional / Global.
/// Starts at the current home position; the user can drag it anywhere.
class DraggableShareEarnFab extends ConsumerStatefulWidget {
  const DraggableShareEarnFab({super.key});

  @override
  ConsumerState<DraggableShareEarnFab> createState() =>
      _DraggableShareEarnFabState();
}

class _DraggableShareEarnFabState
    extends ConsumerState<DraggableShareEarnFab> {
  Offset? _offset;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final saved =
        await ref.read(sessionStoreProvider).readShareFabOffset();
    if (!mounted || saved == null) return;
    setState(() => _offset = saved);
  }

  Offset _defaultOffset(Size area) {
    const right = 14.0;
    const top = 436.0;
    return Offset(
      (area.width - right - _fabSize).clamp(8.0, area.width - _fabSize - 8),
      top.clamp(8.0, (area.height - _fabSize - 88).clamp(8.0, area.height)),
    );
  }

  Offset _clamp(Offset raw, Size area) {
    return Offset(
      raw.dx.clamp(8.0, (area.width - _fabSize - 8).clamp(8.0, area.width)),
      raw.dy.clamp(8.0, (area.height - _fabSize - 8).clamp(8.0, area.height)),
    );
  }

  Future<void> _share() async {
    final code = ref.read(userProvider).referralCode;
    if (!mounted) return;
    await shareReferralCode(context, code);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final area = Size(constraints.maxWidth, constraints.maxHeight);
        final pos = _clamp(_offset ?? _defaultOffset(area), area);
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: pos.dx,
              top: pos.dy,
              child: GestureDetector(
                onTap: _share,
                onPanUpdate: (details) {
                  setState(() {
                    final current = _offset ?? _defaultOffset(area);
                    _offset = _clamp(current + details.delta, area);
                  });
                },
                onPanEnd: (_) {
                  if (_offset != null) {
                    ref.read(sessionStoreProvider).saveShareFabOffset(_offset!);
                  }
                },
                child: const _ShareEarnFab(),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ShareEarnFab extends StatelessWidget {
  const _ShareEarnFab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: _fabSize,
      height: _fabSize,
      decoration: BoxDecoration(
        color: AppColors.accent,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.accentDeep.withValues(alpha: 0.4),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.share_rounded,
            size: 20,
            color: AppColors.lightText,
          ),
          const SizedBox(height: 2),
          // Shrinks longer words instead of breaking them in the middle.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 64),
              child: Text(
                l10n.shareAndEarn,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                  color: AppColors.lightText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
