import 'package:flutter/material.dart';
import '../models/meal_detail.dart';
import '../services/api_service.dart';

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
      appBar: AppBar(title: Text(meal!.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(meal!.thumbnail),
            const SizedBox(height: 16),
            Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...meal!.ingredients.map((e) => Text('• $e')),
            const SizedBox(height: 16),
            Text('Instructions', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(meal!.instructions),
            if (meal!.youtube != null) ...[
              const SizedBox(height: 16),
              Text('YouTube:', style: Theme.of(context).textTheme.titleLarge),
              SelectableText(meal!.youtube!),
            ]
          ],
        ),
      ),
    );
  }
}
