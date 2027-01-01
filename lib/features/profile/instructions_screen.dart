import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player/youtube_player.dart';

import '../../core/app_links.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/instruction.dart';
import 'instruction_player_screen.dart';

final _instructionsProvider = FutureProvider.autoDispose<List<Instruction>>((
  ref,
) {
  // The server answers in the app language.
  ref.watch(localeProvider);
  return ref.watch(apiClientProvider).instructions();
});

/// How-to videos from the server.
class InstructionsScreen extends ConsumerWidget {
  const InstructionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final instructions = ref.watch(_instructionsProvider);

    return HomeSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.instructions), centerTitle: true),
        body: SafeArea(
          top: false,
          child: instructions.when(
            skipLoadingOnRefresh: false,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => _Message(
              text: error is ApiException
                  ? error.messageFor(l10n)
                  : l10n.instructionsNotLoaded,
              onRetry: () => ref.invalidate(_instructionsProvider),
            ),
            data: (items) => items.isEmpty
                ? _Message(text: l10n.noInstructions)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (_, i) => _InstructionCard(items[i]),
                  ),
          ),
        ),
      ),
    );
  }
}

class _InstructionCard extends StatelessWidget {
  const _InstructionCard(this.instruction);

  final Instruction instruction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final url = instruction.videoUrl;
    final videoId = YoutubePlayerController.convertUrlToId(url);

    void open() {
      if (videoId == null) {
        openAppLink(url);
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => InstructionPlayerScreen(
            instruction: instruction,
            videoId: videoId,
          ),
        ),
      );
    }

    return Material(
      color: AppColors.cardFill(isDark),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: url.isEmpty ? null : open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (url.isNotEmpty)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ColoredBox(color: Color(0xFF0B3A5C)),
                    if (videoId != null)
                      Image.network(
                        YoutubePlayerController.getThumbnail(
                          videoId: videoId,
                          quality: ThumbnailQuality.high,
                        ),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    const Center(
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: Color(0xB3000000),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          size: 38,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    instruction.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  if (instruction.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      instruction.description,
                      maxLines: url.isEmpty ? null : 3,
                      overflow: url.isEmpty ? null : TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13.5, height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.4),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
            ],
          ],
        ),
      ),
    );
  }
}
