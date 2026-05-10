class Media {
  final int id;
  final String title;
  final String type; // movie, series, anime, novel
  final int? year;
  final String? imageUrl;
  final String? description;

  Media({
    required this.id,
    required this.title,
    required this.type,
    this.year,
    this.imageUrl,
    this.description,
  });

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      id: json['id'],
      title: json['title'],
      type: json['type'],
      year: json['year'],
      imageUrl: json['image_url'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'year': year,
      'image_url': imageUrl,
      'description': description,
    };
  }
}
