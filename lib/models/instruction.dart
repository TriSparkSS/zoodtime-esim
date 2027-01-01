/// A how-to video managed in the admin panel.
class Instruction {
  const Instruction({
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.sortOrder,
  });

  factory Instruction.fromApi(Map<String, dynamic> json) {
    return Instruction(
      title: '${json['title'] ?? ''}'.trim(),
      description: '${json['description'] ?? ''}'.trim(),
      videoUrl: '${json['video_url'] ?? ''}'.trim(),
      sortOrder: int.tryParse('${json['sort_order']}') ?? 0,
    );
  }

  final String title;
  final String description;
  final String videoUrl;
  final int sortOrder;
}
