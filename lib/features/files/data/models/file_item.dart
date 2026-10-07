class FileItem {
  final String id;
  final String name;
  final String type; // design, document, image, api, video, report
  final String size;
  final String uploaderId;
  final String date;
  final String projectId;

  const FileItem({
    required this.id,
    required this.name,
    required this.type,
    required this.size,
    required this.uploaderId,
    required this.date,
    this.projectId = 'p1',
  });

  String get emoji {
    switch (type) {
      case 'design':
        return '🎨';
      case 'document':
        return '📄';
      case 'image':
        return '🖼️';
      case 'api':
        return '🔌';
      case 'video':
        return '🎬';
      case 'report':
        return '📊';
      default:
        return '📁';
    }
  }
}
