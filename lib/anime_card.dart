
import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/auth_service.dart';

class AnimeCard extends StatefulWidget {
  final Anime anime;
  final ValueChanged<bool>? onFavoriteChanged;

  const AnimeCard({
    super.key,
    required this.anime,
    this.onFavoriteChanged,
  });

  @override
  State<AnimeCard> createState() => _AnimeCardState();
}

class _AnimeCardState extends State<AnimeCard> {
  bool isFavorite = false;
  bool isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    final result = await AuthService.isFavorite(widget.anime.id);

    if (!mounted) return;

    setState(() {
      isFavorite = result;
      isChecking = false;
    });
  }

  Future<void> _toggleFavorite() async {
    if (isChecking) return;

    final newValue = !isFavorite;

    if (newValue) {
      await AuthService.addFavorite(widget.anime.id);
    } else {
      await AuthService.removeFavorite(widget.anime.id);
    }

    if (!mounted) return;

    setState(() {
      isFavorite = newValue;
    });

    widget.onFavoriteChanged?.call(newValue);
  }

  Widget _imagePlaceholder(double width, double height) {
    return Container(
      width: width / 5,
      height: height / 5,
      color: Colors.grey.shade300,
      child: const Center(
        child: Icon(
          Icons.image_not_supported,
          size: 40,
          color: Colors.grey,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final anime = widget.anime;
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Container(
      width: height / 4,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).colorScheme.onPrimary,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              if (anime.image != null && anime.image!.isNotEmpty)
                Image.network(
                  anime.image!,
                  fit: BoxFit.fill,
                  width: width / 2,
                  height: height / 2,
                  webHtmlElementStrategy:
                  WebHtmlElementStrategy.prefer,
                  errorBuilder: (context, error, stackTrace) {
                    return _imagePlaceholder(width, height);
                  },
                )
              else
                _imagePlaceholder(width, height),

              Positioned(
                top: 10,
                left: 10,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.all(3),
                  ),
                  onPressed: _toggleFavorite,
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey,
                  ),
                ),
              ),

              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.red),
                    color: Colors.red,
                  ),
                  child: Text(
                    anime.rating,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Text(
            anime.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            anime.desc,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
