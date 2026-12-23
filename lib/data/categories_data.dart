import 'package:material_ui/material_ui.dart';

import '../models/category_model.dart';

/// Single source of truth for every category in the game.
/// Used by Play by Category, Word Guess, True or False, Mixed, Daily
/// Challenge and Battle Mode.
const List<QuizCategory> allCategories = [
  QuizCategory(
      id: 'general_knowledge',
      name: 'General Knowledge',
      description: 'Facts from every corner of the world',
      icon: Icons.public_rounded,
      colors: [Color(0xFFFF8A00), Color(0xFFE52E71)]),
  QuizCategory(
      id: 'science_tech',
      name: 'Science & Technology',
      description: 'Discoveries, gadgets and how things work',
      icon: Icons.biotech_rounded,
      colors: [Color(0xFF2563EB), Color(0xFF06B6D4)]),
  QuizCategory(
      id: 'mathematics',
      name: 'Mathematics',
      description: 'Numbers, shapes and problem solving',
      icon: Icons.calculate_rounded,
      colors: [Color(0xFF7C3AED), Color(0xFFC026D3)]),
  QuizCategory(
      id: 'english',
      name: 'English',
      description: 'Grammar, vocabulary and spelling',
      icon: Icons.translate_rounded,
      colors: [Color(0xFF0EA5E9), Color(0xFF6366F1)]),
  QuizCategory(
      id: 'history',
      name: 'History',
      description: 'Empires, revolutions and great events',
      icon: Icons.account_balance_rounded,
      colors: [Color(0xFFB45309), Color(0xFFF59E0B)]),
  QuizCategory(
      id: 'geography',
      name: 'Geography',
      description: 'Rivers, mountains, countries and maps',
      icon: Icons.terrain_rounded,
      colors: [Color(0xFF059669), Color(0xFF84CC16)]),
  QuizCategory(
      id: 'biology',
      name: 'Biology',
      description: 'Cells, plants, genes and life',
      icon: Icons.spa_rounded,
      colors: [Color(0xFF16A34A), Color(0xFF22D3EE)]),
  QuizCategory(
      id: 'physics',
      name: 'Physics',
      description: 'Forces, energy, light and motion',
      icon: Icons.bolt_rounded,
      colors: [Color(0xFF4F46E5), Color(0xFF0EA5E9)]),
  QuizCategory(
      id: 'chemistry',
      name: 'Chemistry',
      description: 'Elements, reactions and compounds',
      icon: Icons.science_rounded,
      colors: [Color(0xFF9333EA), Color(0xFF14B8A6)]),
  QuizCategory(
      id: 'computer_science',
      name: 'Computer Science',
      description: 'Code, hardware, internet and algorithms',
      icon: Icons.memory_rounded,
      colors: [Color(0xFF0F172A), Color(0xFF3B82F6)]),
  QuizCategory(
      id: 'sports',
      name: 'Sports',
      description: 'Games, rules and sporting history',
      icon: Icons.sports_soccer_rounded,
      colors: [Color(0xFFEA580C), Color(0xFFFACC15)]),
  QuizCategory(
      id: 'literature',
      name: 'Literature',
      description: 'Classic books, authors and poetry',
      icon: Icons.menu_book_rounded,
      colors: [Color(0xFF92400E), Color(0xFFD97706)]),
  QuizCategory(
      id: 'animals_nature',
      name: 'Animals & Nature',
      description: 'Wildlife, habitats and the natural world',
      icon: Icons.pets_rounded,
      colors: [Color(0xFF65A30D), Color(0xFF10B981)]),
  QuizCategory(
      id: 'space_astronomy',
      name: 'Space & Astronomy',
      description: 'Planets, stars and space exploration',
      icon: Icons.rocket_launch_rounded,
      colors: [Color(0xFF1E1B4B), Color(0xFF7C3AED)]),
  QuizCategory(
      id: 'art_culture',
      name: 'Art & Culture',
      description: 'Painters, art movements and traditions',
      icon: Icons.palette_rounded,
      colors: [Color(0xFFDB2777), Color(0xFFF97316)]),
  QuizCategory(
      id: 'movies_entertainment',
      name: 'Movies & Entertainment',
      description: 'Classic films, animation and TV',
      icon: Icons.movie_creation_rounded,
      colors: [Color(0xFFBE123C), Color(0xFF7C3AED)]),
  QuizCategory(
      id: 'music',
      name: 'Music',
      description: 'Instruments, composers and genres',
      icon: Icons.music_note_rounded,
      colors: [Color(0xFFC026D3), Color(0xFF6366F1)]),
  QuizCategory(
      id: 'indian_gk',
      name: 'Indian General Knowledge',
      description: 'India\'s history, states and constitution',
      icon: Icons.flag_rounded,
      colors: [Color(0xFFFF9933), Color(0xFF138808)]),
  QuizCategory(
      id: 'world_knowledge',
      name: 'World Knowledge',
      description: 'Countries, currencies and organisations',
      icon: Icons.language_rounded,
      colors: [Color(0xFF0284C7), Color(0xFF22C55E)]),
  QuizCategory(
      id: 'logical_reasoning',
      name: 'Logical Reasoning',
      description: 'Series, analogies and brain teasers',
      icon: Icons.psychology_rounded,
      colors: [Color(0xFF7E22CE), Color(0xFFEC4899)]),
  QuizCategory(
      id: 'world_capitals',
      name: 'Capitals & Flags',
      description: 'Capital cities and national flags',
      icon: Icons.location_city_rounded,
      colors: [Color(0xFF0891B2), Color(0xFF4F46E5)]),
  QuizCategory(
      id: 'food_cuisine',
      name: 'Food & Cuisine',
      description: 'Dishes, ingredients and cooking',
      icon: Icons.restaurant_rounded,
      colors: [Color(0xFFEF4444), Color(0xFFF59E0B)]),
  QuizCategory(
      id: 'mythology',
      name: 'Mythology',
      description: 'Gods, heroes and legends',
      icon: Icons.auto_awesome_rounded,
      colors: [Color(0xFFA16207), Color(0xFF7C3AED)]),
  QuizCategory(
      id: 'human_body',
      name: 'Human Body & Health',
      description: 'Organs, vitamins and staying healthy',
      icon: Icons.favorite_rounded,
      colors: [Color(0xFFE11D48), Color(0xFFFB7185)]),
  QuizCategory(
      id: 'inventions',
      name: 'Inventions & Discoveries',
      description: 'Inventors and breakthroughs',
      icon: Icons.lightbulb_rounded,
      colors: [Color(0xFFCA8A04), Color(0xFFF97316)]),
  QuizCategory(
      id: 'landmarks',
      name: 'Famous Landmarks',
      description: 'Monuments and wonders of the world',
      icon: Icons.castle_rounded,
      colors: [Color(0xFF0D9488), Color(0xFF2563EB)]),
];
