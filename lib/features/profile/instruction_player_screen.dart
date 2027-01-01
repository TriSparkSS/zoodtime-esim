import 'package:flutter/material.dart';
import 'package:youtube_player/youtube_player.dart';

import '../../core/app_links.dart';
import '../../core/widgets/glass.dart';
import '../../l10n/app_localizations.dart';
import '../../models/instruction.dart';

/// Plays one instruction video inside the app.
class InstructionPlayerScreen extends StatefulWidget {
  const InstructionPlayerScreen({
    super.key,
    required this.instruction,
    required this.videoId,
  });

  final Instruction instruction;
  final String videoId;

  @override
  State<InstructionPlayerScreen> createState() =>
      _InstructionPlayerScreenState();
}

class _InstructionPlayerScreenState extends State<InstructionPlayerScreen> {
  late final _controller = YoutubePlayerController.fromVideoId(
    videoId: widget.videoId,
    autoPlay: true,
    params: const YoutubePlayerParams(
      enableCaption: false,
      strictRelatedVideos: true,
    ),
  );

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final instruction = widget.instruction;

    return HomeSkyBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.instructions), centerTitle: true),
        body: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Leaves room for the text in landscape.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.6,
                ),
                child: Center(
                  heightFactor: 1,
                  child: YoutubePlayer(controller: _controller),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // For example, the owner does not allow embedding.
                    YoutubeValueBuilder(
                      controller: _controller,
                      builder: (context, value) {
                        if (!value.hasError && value.loadError == null) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            children: [
                              Text(
                                l10n.videoCannotPlay,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed: () =>
                                    openAppLink(instruction.videoUrl),
                                child: Text(l10n.openInYoutube),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    Text(
                      instruction.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    if (instruction.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        instruction.description,
                        style: const TextStyle(fontSize: 14.5, height: 1.45),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
