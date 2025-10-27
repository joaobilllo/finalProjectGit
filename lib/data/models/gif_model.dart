import '../../domain/entities/gif_entity.dart';

/// Model class for GIF data from API
class GifModel extends GifEntity {
  GifModel({
    required super.id,
    required super.title,
    required super.url,
    required super.previewUrl,
    required super.width,
    required super.height,
  });

  /// Create GifModel from Giphy API JSON response
  factory GifModel.fromGiphyJson(Map<String, dynamic> json) {
    final images = json['images'] as Map<String, dynamic>;
    final original = images['original'] as Map<String, dynamic>;
    final preview = images['fixed_width'] as Map<String, dynamic>;

    return GifModel(
      id: json['id'] as String,
      title: (json['title'] as String).isEmpty 
          ? 'Untitled GIF' 
          : json['title'] as String,
      url: original['url'] as String,
      previewUrl: preview['url'] as String,
      width: int.tryParse(original['width'].toString()) ?? 0,
      height: int.tryParse(original['height'].toString()) ?? 0,
    );
  }

  /// Convert to JSON
  @override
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

  /// Create from JSON
  factory GifModel.fromJson(Map<String, dynamic> json) {
    return GifModel(
      id: json['id'] as String,
      title: json['title'] as String,
      url: json['url'] as String,
      previewUrl: json['previewUrl'] as String,
      width: json['width'] as int,
      height: json['height'] as int,
    );
  }
}
