import 'package:material_ui/material_ui.dart';

import '../../models/game_mode.dart';
import '../select/select_category_screen.dart';

/// Mixed Categories: pick several (or all) categories, random questions.
class MixedCategoriesScreen extends StatelessWidget {
  const MixedCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) => const SelectCategoryScreen(
    mode: GameMode.mixed,
    title: 'Mixed Categories',
  );
}
