import 'package:flutter/material.dart';
import '../models/meal_summary.dart';
import '../services/favorites_service.dart';

class MealGridItem extends StatefulWidget {
  final MealSummary meal;
  final VoidCallback onTap;

  const MealGridItem({super.key, required this.meal, required this.onTap});

  @override
  State<MealGridItem> createState() => _MealGridItemState();
}

class _MealGridItemState extends State<MealGridItem> {
  bool isFav = false;

  @override
  void initState() {
    super.initState();
    FavoritesService.isFavorite(widget.meal.id).then((v) {
      if (mounted) setState(() => isFav = v);
    });
  }

  Future<void> toggleFavorite() async {
    if (isFav) {
      await FavoritesService.removeFavorite(widget.meal.id);
    } else {
      await FavoritesService.addFavorite(widget.meal);
    }
    setState(() => isFav = !isFav);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      child: Card(
        margin: const EdgeInsets.all(6),
        color: Colors.grey.shade200,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          children: [
            Column(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                  child: Image.network(
                    widget.meal.thumbnail,
                    height: 90,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                  child: Text(
                    widget.meal.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            // Favorite button
            Positioned(
              right: 4,
              top: 4,
              child: GestureDetector(
                onTap: toggleFavorite,
                child: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : Colors.white,
                  shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
