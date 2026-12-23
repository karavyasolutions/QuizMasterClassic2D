import '../data/categories_data.dart';
import '../models/category_model.dart';
import 'question_repository.dart';

/// Shared category source for every game mode.
class CategoryRepository {
  CategoryRepository._();
  static final instance = CategoryRepository._();

  List<QuizCategory> get all => allCategories;

  List<String> get allIds => [for (final c in allCategories) c.id];

  QuizCategory byId(String id) =>
      allCategories.firstWhere((c) => c.id == id, orElse: () => allCategories.first);

  List<QuizCategory> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.description.toLowerCase().contains(q))
        .toList();
  }

  int questionCount(String id) => QuestionRepository.instance.countFor(id);
}
