import 'package:cloud_firestore/cloud_firestore.dart';

/// Media model for handling images and videos
class MediaModel {
  final String url;
  final MediaType type;
  final String? thumbnail;
  final Map<String, dynamic>? metadata;
  final DateTime uploadedAt;
  final String? caption;

  const MediaModel({
    required this.url,
    required this.type,
    this.thumbnail,
    this.metadata,
    required this.uploadedAt,
    this.caption,
  });

  factory MediaModel.fromMap(Map<String, dynamic> map) {
    return MediaModel(
      url: map['url'] ?? '',
      type: MediaType.fromString(map['type'] ?? 'image'),
      thumbnail: map['thumbnail'],
      metadata: map['metadata'],
      uploadedAt: (map['uploadedAt'] as Timestamp).toDate(),
      caption: map['caption'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'url': url,
      'type': type.toString().split('.').last,
      'thumbnail': thumbnail,
      'metadata': metadata,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
      'caption': caption,
    };
  }

  bool get isImage => type == MediaType.image;
  bool get isVideo => type == MediaType.video;
  bool get isAudio => type == MediaType.audio;

  String get displayUrl => thumbnail ?? url;

  MediaModel copyWith({
    String? url,
    MediaType? type,
    String? thumbnail,
    Map<String, dynamic>? metadata,
    DateTime? uploadedAt,
    String? caption,
  }) {
    return MediaModel(
      url: url ?? this.url,
      type: type ?? this.type,
      thumbnail: thumbnail ?? this.thumbnail,
      metadata: metadata ?? this.metadata,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      caption: caption ?? this.caption,
    );
  }
}

enum MediaType {
  image,
  video,
  audio;

  static MediaType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'image':
        return MediaType.image;
      case 'video':
        return MediaType.video;
      case 'audio':
        return MediaType.audio;
      default:
        return MediaType.image;
    }
  }
}

/// Collection of media items
class MediaCollection {
  final List<MediaModel> items;
  final String? primaryImageUrl;

  const MediaCollection({required this.items, this.primaryImageUrl});

  factory MediaCollection.fromMap(Map<String, dynamic> map) {
    final items = (map['items'] as List<dynamic>? ?? [])
        .map((item) => MediaModel.fromMap(item))
        .toList();

    return MediaCollection(
      items: items,
      primaryImageUrl: map['primaryImageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'items': items.map((item) => item.toMap()).toList(),
      'primaryImageUrl': primaryImageUrl,
    };
  }

  List<MediaModel> get images => items.where((item) => item.isImage).toList();
  List<MediaModel> get videos => items.where((item) => item.isVideo).toList();
  List<MediaModel> get audio => items.where((item) => item.isAudio).toList();

  int get imageCount => images.length;
  int get videoCount => videos.length;
  int get audioCount => audio.length;

  String? get primaryImage {
    if (primaryImageUrl != null) {
      return primaryImageUrl;
    }
    final firstImage = images.isNotEmpty ? images.first.url : null;
    return firstImage;
  }

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  MediaCollection copyWith({List<MediaModel>? items, String? primaryImageUrl}) {
    return MediaCollection(
      items: items ?? this.items,
      primaryImageUrl: primaryImageUrl ?? this.primaryImageUrl,
    );
  }
}
