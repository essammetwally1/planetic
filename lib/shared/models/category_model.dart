// lib/shared/models/category_model.dart
class CategoryModel {
  final String id; // e.g., '1'
  final String label; // e.g., 'Sport'
  const CategoryModel({required this.id, required this.label});

  static const List<CategoryModel> list = [
    CategoryModel(id: '1', label: 'Sport'),
    CategoryModel(id: '2', label: 'Birthday'),
    CategoryModel(id: '3', label: 'Book Club'),
    CategoryModel(id: '4', label: 'Eating'),
    CategoryModel(id: '5', label: 'Exhibition'),
    CategoryModel(id: '6', label: 'Gaming'),
    CategoryModel(id: '7', label: 'Holiday'),
    CategoryModel(id: '8', label: 'Meeting'),
    CategoryModel(id: '9', label: 'Work Shop'),
  ];
}
