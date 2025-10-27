/// Entity representing a GIF
class GifEntity {
  final String id;
  final String title;
  final String url;
  final String previewUrl;
  final int width;
  final int height;

  GifEntity({
    required this.id,
    required this.title,
    required this.url,
    required this.previewUrl,
    required this.width,
    required this.height,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'url': url,
      'previewUrl': previewUrl,
      'width': width,
      'height': height,
    };
  }

  factory GifEntity.fromJson(Map<String, dynamic> json) {
    return GifEntity(
      id: json['id'] as String,
      title: json['title'] as String,
      url: json['url'] as String,
      previewUrl: json['previewUrl'] as String,
      width: json['width'] as int,
      height: json['height'] as int,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GifEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
