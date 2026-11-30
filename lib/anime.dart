
class Anime {
  final String id;
  final String name;
  final String desc;
  final String? image;
  final String rating;
  final num? episodeCount;

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
    required this.episodeCount,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    final attributes = data["attributes"] ?? {};

    final id = data["id"]?.toString() ?? "";

    final name =
        attributes["canonicalTitle"]?.toString() ?? "Unknown";

    final description = attributes["description"]?.toString();

    final desc = (description == null || description.trim().isEmpty)
        ? "No description"
        : description;

    final rating =
        attributes["averageRating"]?.toString() ?? "N/A";

    final episodeCount = attributes["episodeCount"] is num
        ? attributes["episodeCount"] as num
        : null;

    final posterImage = attributes["posterImage"];

    final image = posterImage is Map
        ? posterImage["medium"]?.toString()
        : null;

    return Anime(
      id: id,
      name: name,
      desc: desc,
      image: image,
      rating: rating,
      episodeCount: episodeCount,
    );
  }
}
