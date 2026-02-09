class Recipe {
  final String id;
  final String title;
  final String imageUrl;
  final int calories;
  final String prepTime;
  final String cookingTime;
  final List<String> ingredients;
  final List<String> instructions;
  final double rating;
  bool isFavorite;

  Recipe({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.calories,
    required this.prepTime,
    required this.cookingTime,
    required this.ingredients,
    required this.instructions,
    this.rating = 0.0,
    this.isFavorite = false,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['_id'],
      title: json['title'],
      imageUrl: json['imageUrl'],
      calories: json['calories'],
      prepTime: json['prepTime'],
      cookingTime: json['cookingTime'],
      ingredients: List<String>.from(json['ingredients']),
      instructions: List<String>.from(json['instructions']),
      rating: (json['rating'] as num).toDouble(),
    );
  }
}
