import 'package:flutter/material.dart';
import '../models/meal_detail.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import '../models/meal_summary.dart';

class MealDetailScreen extends StatefulWidget {
  final MealDetail? meal;
  final String? mealId;

  const MealDetailScreen({super.key, this.meal, this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  MealDetail? meal;

  @override
  void initState() {
    super.initState();
    if (widget.meal != null) {
      meal = widget.meal;
    } else {
      load();
    }
  }

  Future<void> load() async {
    final data = await ApiService.getMealDetail(widget.mealId!);
    setState(() => meal = data);
  }

  @override
  Widget build(BuildContext context) {
    if (meal == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(meal!.name),
        actions: [
          FutureBuilder<bool>(
            future: FavoritesService.isFavorite(meal!.id),
            builder: (context, snapshot) {
              final isFav = snapshot.data ?? false;

              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : Colors.white,
                ),
                onPressed: () async {
                  if (isFav) {
                    await FavoritesService.removeFavorite(meal!.id);
                  } else {
                    await FavoritesService.addFavorite(
                      MealSummary(
                        id: meal!.id,
                        name: meal!.name,
                        thumbnail: meal!.thumbnail,
                      ),
                    );
                  }
                  setState(() {});
                },
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(meal!.thumbnail),
            ),
            const SizedBox(height: 20),

            Text(
              meal!.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              'Ingredients',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),

            ...meal!.ingredients.map(
              (i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text('• $i'),
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              'Instructions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              meal!.instructions,
              textAlign: TextAlign.justify,
            ),

            if (meal!.youtube != null) ...[
              const SizedBox(height: 20),
              const Text(
                'YouTube',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SelectableText(
                meal!.youtube!,
                style: const TextStyle(
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
