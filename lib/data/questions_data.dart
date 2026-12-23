import '../models/question_model.dart';
import 'questions/animals_nature.dart';
import 'questions/art_culture.dart';
import 'questions/biology.dart';
import 'questions/chemistry.dart';
import 'questions/computer_science.dart';
import 'questions/english.dart';
import 'questions/food_cuisine.dart';
import 'questions/general_knowledge.dart';
import 'questions/geography.dart';
import 'questions/history.dart';
import 'questions/human_body.dart';
import 'questions/indian_gk.dart';
import 'questions/inventions.dart';
import 'questions/landmarks.dart';
import 'questions/literature.dart';
import 'questions/logical_reasoning.dart';
import 'questions/mathematics.dart';
import 'questions/movies_entertainment.dart';
import 'questions/music.dart';
import 'questions/mythology.dart';
import 'questions/physics.dart';
import 'questions/science_tech.dart';
import 'questions/space_astronomy.dart';
import 'questions/sports.dart';
import 'questions/world_capitals.dart';
import 'questions/world_knowledge.dart';
import 'questions_more/animals_nature_more.dart';
import 'questions_more/art_culture_more.dart';
import 'questions_more/biology_more.dart';
import 'questions_more/chemistry_more.dart';
import 'questions_more/computer_science_more.dart';
import 'questions_more/english_more.dart';
import 'questions_more/food_cuisine_more.dart';
import 'questions_more/general_knowledge_more.dart';
import 'questions_more/geography_more.dart';
import 'questions_more/history_more.dart';
import 'questions_more/human_body_more.dart';
import 'questions_more/indian_gk_more.dart';
import 'questions_more/inventions_more.dart';
import 'questions_more/landmarks_more.dart';
import 'questions_more/literature_more.dart';
import 'questions_more/logical_reasoning_more.dart';
import 'questions_more/mathematics_more.dart';
import 'questions_more/movies_entertainment_more.dart';
import 'questions_more/music_more.dart';
import 'questions_more/mythology_more.dart';
import 'questions_more/physics_more.dart';
import 'questions_more/science_tech_more.dart';
import 'questions_more/space_astronomy_more.dart';
import 'questions_more/sports_more.dart';
import 'questions_more/world_capitals_more.dart';
import 'questions_more/world_knowledge_more.dart';
import 'questions_mcq/animals_nature_mcq.dart';
import 'questions_mcq/art_culture_mcq.dart';
import 'questions_mcq/biology_mcq.dart';
import 'questions_mcq/chemistry_mcq.dart';
import 'questions_mcq/computer_science_mcq.dart';
import 'questions_mcq/english_mcq.dart';
import 'questions_mcq/food_cuisine_mcq.dart';
import 'questions_mcq/general_knowledge_mcq.dart';
import 'questions_mcq/geography_mcq.dart';
import 'questions_mcq/history_mcq.dart';
import 'questions_mcq/human_body_mcq.dart';
import 'questions_mcq/indian_gk_mcq.dart';
import 'questions_mcq/inventions_mcq.dart';
import 'questions_mcq/landmarks_mcq.dart';
import 'questions_mcq/literature_mcq.dart';
import 'questions_mcq/logical_reasoning_mcq.dart';
import 'questions_mcq/mathematics_mcq.dart';
import 'questions_mcq/movies_entertainment_mcq.dart';
import 'questions_mcq/music_mcq.dart';
import 'questions_mcq/mythology_mcq.dart';
import 'questions_mcq/physics_mcq.dart';
import 'questions_mcq/science_tech_mcq.dart';
import 'questions_mcq/space_astronomy_mcq.dart';
import 'questions_mcq/sports_mcq.dart';
import 'questions_mcq/world_capitals_mcq.dart';
import 'questions_mcq/world_knowledge_mcq.dart';
import 'questions_words/animals_nature_words.dart';
import 'questions_words/art_culture_words.dart';
import 'questions_words/biology_words.dart';
import 'questions_words/chemistry_words.dart';
import 'questions_words/computer_science_words.dart';
import 'questions_words/english_words.dart';
import 'questions_words/food_cuisine_words.dart';
import 'questions_words/general_knowledge_words.dart';
import 'questions_words/geography_words.dart';
import 'questions_words/history_words.dart';
import 'questions_words/human_body_words.dart';
import 'questions_words/indian_gk_words.dart';
import 'questions_words/inventions_words.dart';
import 'questions_words/landmarks_words.dart';
import 'questions_words/literature_words.dart';
import 'questions_words/logical_reasoning_words.dart';
import 'questions_words/mathematics_words.dart';
import 'questions_words/movies_entertainment_words.dart';
import 'questions_words/music_words.dart';
import 'questions_words/mythology_words.dart';
import 'questions_words/physics_words.dart';
import 'questions_words/science_tech_words.dart';
import 'questions_words/space_astronomy_words.dart';
import 'questions_words/sports_words.dart';
import 'questions_words/world_capitals_words.dart';
import 'questions_words/world_knowledge_words.dart';

/// Offline question bank, keyed by category id.
const Map<String, List<QuestionSeed>> questionBank = {
  'general_knowledge': [...generalKnowledgeQuestions, ...generalKnowledgeMoreQuestions, ...generalKnowledgeWordQuestions, ...generalKnowledgeMcqQuestions],
  'science_tech': [...scienceTechQuestions, ...scienceTechMoreQuestions, ...scienceTechWordQuestions, ...scienceTechMcqQuestions],
  'mathematics': [...mathematicsQuestions, ...mathematicsMoreQuestions, ...mathematicsWordQuestions, ...mathematicsMcqQuestions],
  'english': [...englishQuestions, ...englishMoreQuestions, ...englishWordQuestions, ...englishMcqQuestions],
  'history': [...historyQuestions, ...historyMoreQuestions, ...historyWordQuestions, ...historyMcqQuestions],
  'geography': [...geographyQuestions, ...geographyMoreQuestions, ...geographyWordQuestions, ...geographyMcqQuestions],
  'biology': [...biologyQuestions, ...biologyMoreQuestions, ...biologyWordQuestions, ...biologyMcqQuestions],
  'physics': [...physicsQuestions, ...physicsMoreQuestions, ...physicsWordQuestions, ...physicsMcqQuestions],
  'chemistry': [...chemistryQuestions, ...chemistryMoreQuestions, ...chemistryWordQuestions, ...chemistryMcqQuestions],
  'computer_science': [...computerScienceQuestions, ...computerScienceMoreQuestions, ...computerScienceWordQuestions, ...computerScienceMcqQuestions],
  'sports': [...sportsQuestions, ...sportsMoreQuestions, ...sportsWordQuestions, ...sportsMcqQuestions],
  'literature': [...literatureQuestions, ...literatureMoreQuestions, ...literatureWordQuestions, ...literatureMcqQuestions],
  'animals_nature': [...animalsNatureQuestions, ...animalsNatureMoreQuestions, ...animalsNatureWordQuestions, ...animalsNatureMcqQuestions],
  'space_astronomy': [...spaceAstronomyQuestions, ...spaceAstronomyMoreQuestions, ...spaceAstronomyWordQuestions, ...spaceAstronomyMcqQuestions],
  'art_culture': [...artCultureQuestions, ...artCultureMoreQuestions, ...artCultureWordQuestions, ...artCultureMcqQuestions],
  'movies_entertainment': [...moviesEntertainmentQuestions, ...moviesEntertainmentMoreQuestions, ...moviesEntertainmentWordQuestions, ...moviesEntertainmentMcqQuestions],
  'music': [...musicQuestions, ...musicMoreQuestions, ...musicWordQuestions, ...musicMcqQuestions],
  'indian_gk': [...indianGkQuestions, ...indianGkMoreQuestions, ...indianGkWordQuestions, ...indianGkMcqQuestions],
  'world_knowledge': [...worldKnowledgeQuestions, ...worldKnowledgeMoreQuestions, ...worldKnowledgeWordQuestions, ...worldKnowledgeMcqQuestions],
  'logical_reasoning': [...logicalReasoningQuestions, ...logicalReasoningMoreQuestions, ...logicalReasoningWordQuestions, ...logicalReasoningMcqQuestions],
  'world_capitals': [...worldCapitalsQuestions, ...worldCapitalsMoreQuestions, ...worldCapitalsWordQuestions, ...worldCapitalsMcqQuestions],
  'food_cuisine': [...foodCuisineQuestions, ...foodCuisineMoreQuestions, ...foodCuisineWordQuestions, ...foodCuisineMcqQuestions],
  'mythology': [...mythologyQuestions, ...mythologyMoreQuestions, ...mythologyWordQuestions, ...mythologyMcqQuestions],
  'human_body': [...humanBodyQuestions, ...humanBodyMoreQuestions, ...humanBodyWordQuestions, ...humanBodyMcqQuestions],
  'inventions': [...inventionsQuestions, ...inventionsMoreQuestions, ...inventionsWordQuestions, ...inventionsMcqQuestions],
  'landmarks': [...landmarksQuestions, ...landmarksMoreQuestions, ...landmarksWordQuestions, ...landmarksMcqQuestions],
};
