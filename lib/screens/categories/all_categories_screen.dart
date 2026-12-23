import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../repositories/category_repository.dart';
import '../../services/app_services.dart';
import '../../widgets/category_card.dart';
import '../../widgets/common.dart';
import '../mixed/mixed_categories_screen.dart';
import 'category_details_screen.dart';

class AllCategoriesScreen extends StatefulWidget {
  const AllCategoriesScreen({super.key});

  @override
  State<AllCategoriesScreen> createState() => _AllCategoriesScreenState();
}

class _AllCategoriesScreenState extends State<AllCategoriesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final repo = CategoryRepository.instance;
    final list = repo.search(_query);
    return Scaffold(
      appBar: AppBar(title: Text('All Categories (${repo.all.length})')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search categories',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: context.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No categories match',
                    message: 'Try a different search word.',
                  )
                : ListenableBuilder(
                    listenable: Services.player,
                    builder: (context, _) => ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: list.length + (_query.isEmpty ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (_query.isEmpty && index == list.length) {
                          return MixedCategoriesCard(
                            subtitle: 'MCQ from many categories at once',
                            onTap: () => Nav.push(
                              context,
                              const MixedCategoriesScreen(),
                            ),
                          );
                        }
                        final c = list[index];
                        void open() => Nav.push(
                          context,
                          CategoryDetailsScreen(categoryId: c.id),
                        );
                        return CategoryListCard(
                          category: c,
                          questionCount: repo.questionCount(c.id),
                          stars: Services.player.progressFor(c.id).stars,
                          onTap: open,
                          onPlay: open,
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
