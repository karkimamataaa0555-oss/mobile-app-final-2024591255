class MealCategory {
  final String id;
  final String name;
  final String imageUrl;
  final String description;

  const MealCategory({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
  });

  factory MealCategory.fromJson(Map<String, dynamic> json) {
    return MealCategory(
      id: json['idCategory']?.toString() ?? '',
      name: json['strCategory']?.toString() ?? 'Unknown',
      imageUrl: json['strCategoryThumb']?.toString() ?? '',
      description: json['strCategoryDescription']?.toString() ?? '',
    );
  }
}
