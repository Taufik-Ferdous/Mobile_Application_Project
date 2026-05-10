class Media {
  final int? id;
  final String title;
  final String type; // movie, series, anime, novel
  final int? year;
  final String? imageUrl;
  final String? description;

  Media({
    this.id,
    required this.title,
    required this.type,
    this.year,
    this.imageUrl,
    this.description,
  });

  factory Media.fromMap(Map<String, dynamic> map) {
    return Media(
      id: map['id'] as int?,
      title: map['title'] as String,
      type: map['type'] as String,
      year: map['year'] as int?,
      imageUrl: map['image_url'] as String?,
      description: map['description'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'type': type,
      'year': year,
      'image_url': imageUrl,
      'description': description,
    };
  }
}
