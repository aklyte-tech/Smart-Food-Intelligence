import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:convert';
import '../services/auth_service.dart';

class FeatureHubScreen extends StatelessWidget {
  const FeatureHubScreen({super.key});
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('AKFOOD • Smart Food Intelligence')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Explore AKFOOD', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6), const Text('Food insights, storage, recipes and reports.'),
      const SizedBox(height: 18),
      _tile(context, Icons.restaurant, 'Nutrition', 'Food insights and nutrition estimates', const NutritionScreen()),
      _tile(context, Icons.kitchen, 'Smart Fridge', 'Track stored food and expiry dates', const SmartFridgeScreen()),
      _tile(context, Icons.menu_book, 'Recipes', 'Meal suggestions from ingredients', const RecipesScreen()),
      _tile(context, Icons.analytics_outlined, 'Analytics', 'Your food analysis statistics', const AnalyticsScreen()),
      _tile(context, Icons.picture_as_pdf, 'PDF Reports', 'Create a downloadable analysis report', const PdfReportsScreen()),
    ]));
  Widget _tile(BuildContext c, IconData i, String t, String d, Widget page) => Card(child: ListTile(
    leading: Icon(i, color: const Color(0xFF16845B), size: 30), title: Text(t), subtitle: Text(d), trailing: const Icon(Icons.chevron_right),
    onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => page))));
}

class NutritionScreen extends StatefulWidget { const NutritionScreen({super.key}); @override State<NutritionScreen> createState()=>_NutritionScreenState(); }
class _NutritionScreenState extends State<NutritionScreen> {
  final food=TextEditingController(); final portion=TextEditingController(text:'100');
  String result='Enter a food and portion to view a cautious nutrition estimate.';
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Nutrition')),
    body:ListView(padding:const EdgeInsets.all(20),children:[const Text('Nutrition estimator',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
      const Text('Estimates are indicative. For packaged foods, use the product label.'), const SizedBox(height:16),
      TextField(controller:food,decoration:const InputDecoration(labelText:'Food name (e.g. apple)')),
      const SizedBox(height:10),TextField(controller:portion,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Portion in grams')),
      const SizedBox(height:12),FilledButton(onPressed:(){final grams=double.tryParse(portion.text)??100; final name=food.text.trim().toLowerCase();
        final kcal=name.contains('apple')?52*grams/100:name.contains('banana')?89*grams/100:name.contains('orange')?47*grams/100:null;
        setState(()=>result=kcal==null?'No built-in reference for this food. Add verified nutrition data or check its food label.':'Approx. ${kcal.toStringAsFixed(0)} kcal for ${grams.toStringAsFixed(0)} g. This is a general reference estimate, not image-derived lab data.');},child:const Text('Estimate nutrition')),
      const SizedBox(height:18),Card(child:Padding(padding:const EdgeInsets.all(18),child:Text(result))) ]));
}

class SmartFridgeScreen extends StatefulWidget { const SmartFridgeScreen({super.key}); @override State<SmartFridgeScreen> createState()=>_SmartFridgeScreenState(); }
class _SmartFridgeScreenState extends State<SmartFridgeScreen> {
  final name=TextEditingController(); final qty=TextEditingController(text:'1'); final date=TextEditingController(); List<Map<String,String>> items=[];
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {final p=await SharedPreferences.getInstance(); final raw=p.getString('akfood_fridge')??'[]'; setState(()=>items=List<Map<String,String>>.from((jsonDecode(raw) as List).map((e)=>Map<String,String>.from(e))));}
  Future<void> _save() async {final p=await SharedPreferences.getInstance();await p.setString('akfood_fridge',jsonEncode(items));}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Smart Fridge')),floatingActionButton:FloatingActionButton(onPressed:_add,child:const Icon(Icons.add)),
    body:items.isEmpty?const Center(child:Text('No stored food yet. Tap + to add an item.')):ListView(children:items.asMap().entries.map((e)=>ListTile(leading:const Icon(Icons.kitchen),title:Text(e.value['name']??''),subtitle:Text('Qty: ${e.value['qty']} • Best before: ${e.value['date']}'),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{setState(()=>items.removeAt(e.key));await _save();}))).toList()));
  Future<void> _add() async {name.clear();qty.text='1';date.clear();await showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('Add food item'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:const InputDecoration(labelText:'Food item')),TextField(controller:qty,decoration:const InputDecoration(labelText:'Quantity')),TextField(controller:date,decoration:const InputDecoration(labelText:'Expiry / best-before date'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancel')),FilledButton(onPressed:()async{if(name.text.trim().isNotEmpty){setState(()=>items.add({'name':name.text.trim(),'qty':qty.text,'date':date.text}));await _save();}if(c.mounted)Navigator.pop(c);},child:const Text('Save'))]));}
}


class Recipe {
  final String id;
  final String name;
  final String description;
  final String category;
  final int minutes;
  final int servings;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final List<String> keywords;
  final List<String> ingredients;
  final List<String> steps;

  const Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.keywords,
    required this.ingredients,
    required this.steps,
  });
}

const List<Recipe> akfoodRecipes = [
  Recipe(
    id: 'apple_oats',
    name: 'Apple Oats Bowl',
    description: 'A simple and filling breakfast with fruit and oats.',
    category: 'Breakfast',
    minutes: 10,
    servings: 1,
    calories: 280,
    protein: 9,
    carbs: 48,
    fat: 6,
    keywords: ['apple', 'oats', 'milk', 'honey', 'banana'],
    ingredients: [
      '1/2 cup rolled oats',
      '1 medium apple, chopped',
      '150 ml milk',
      '1 teaspoon honey',
      'A pinch of cinnamon',
    ],
    steps: [
      'Add oats and milk to a saucepan.',
      'Cook over low heat for 5 minutes, stirring occasionally.',
      'Chop the apple into small pieces.',
      'Transfer the cooked oats into a bowl.',
      'Add apple, honey and cinnamon. Serve warm.',
    ],
  ),
  Recipe(
    id: 'fruit_salad',
    name: 'Fresh Fruit Salad',
    description: 'A refreshing combination of seasonal fruits.',
    category: 'Healthy',
    minutes: 10,
    servings: 2,
    calories: 150,
    protein: 2,
    carbs: 36,
    fat: 1,
    keywords: ['apple', 'banana', 'orange', 'mango', 'grapes'],
    ingredients: [
      '1 apple',
      '1 banana',
      '1 orange',
      '1/2 cup grapes',
      '1 teaspoon lemon juice',
    ],
    steps: [
      'Wash all fruits thoroughly.',
      'Peel the orange and banana.',
      'Cut the fruits into bite-sized pieces.',
      'Combine everything in a bowl.',
      'Add lemon juice, mix gently and serve fresh.',
    ],
  ),
  Recipe(
    id: 'banana_smoothie',
    name: 'Banana Oat Smoothie',
    description: 'A creamy drink for breakfast or a snack.',
    category: 'Drinks',
    minutes: 5,
    servings: 1,
    calories: 240,
    protein: 8,
    carbs: 42,
    fat: 5,
    keywords: ['banana', 'milk', 'oats', 'honey'],
    ingredients: [
      '1 ripe banana',
      '200 ml milk',
      '2 tablespoons oats',
      '1 teaspoon honey',
      'Ice cubes as needed',
    ],
    steps: [
      'Peel and slice the banana.',
      'Add banana, milk and oats to a blender.',
      'Add honey and ice cubes.',
      'Blend until smooth.',
      'Pour into a glass and serve immediately.',
    ],
  ),
  Recipe(
    id: 'yogurt_bowl',
    name: 'Apple Yogurt Bowl',
    description: 'A quick snack with yogurt, fruit and nuts.',
    category: 'Healthy',
    minutes: 5,
    servings: 1,
    calories: 210,
    protein: 10,
    carbs: 29,
    fat: 7,
    keywords: ['apple', 'yogurt', 'nuts', 'honey', 'banana'],
    ingredients: [
      '150 g plain yogurt',
      '1/2 apple, chopped',
      '1 tablespoon mixed nuts',
      '1 teaspoon honey',
    ],
    steps: [
      'Place yogurt in a serving bowl.',
      'Wash and chop the apple.',
      'Add apple pieces and mixed nuts.',
      'Drizzle honey over the top.',
      'Serve chilled.',
    ],
  ),
  Recipe(
    id: 'tomato_rice',
    name: 'Easy Tomato Rice',
    description: 'A simple savoury rice dish with tomatoes.',
    category: 'Lunch',
    minutes: 25,
    servings: 2,
    calories: 320,
    protein: 7,
    carbs: 58,
    fat: 7,
    keywords: ['tomato', 'rice', 'onion', 'oil'],
    ingredients: [
      '1 cup cooked rice',
      '2 medium tomatoes',
      '1 onion, chopped',
      '1 tablespoon cooking oil',
      'Salt and spices to taste',
    ],
    steps: [
      'Heat oil in a pan.',
      'Add chopped onion and cook until soft.',
      'Add chopped tomatoes and spices.',
      'Cook until the tomatoes become soft.',
      'Add cooked rice and mix gently.',
      'Heat thoroughly and serve.',
    ],
  ),
  Recipe(
    id: 'vegetable_stir_fry',
    name: 'Vegetable Stir-fry',
    description: 'A quick meal using fresh vegetables.',
    category: 'Dinner',
    minutes: 20,
    servings: 2,
    calories: 190,
    protein: 5,
    carbs: 25,
    fat: 8,
    keywords: ['carrot', 'potato', 'onion', 'tomato', 'vegetables'],
    ingredients: [
      '1 cup mixed vegetables',
      '1 small onion',
      '1 tablespoon cooking oil',
      'Salt and pepper',
      'Spices of your choice',
    ],
    steps: [
      'Wash and chop the vegetables.',
      'Heat oil in a pan.',
      'Add onion and cook until soft.',
      'Add vegetables and seasonings.',
      'Stir-fry until tender and cooked through.',
      'Serve hot.',
    ],
  ),
];

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final ingredients = TextEditingController();
  final searchController = TextEditingController();

  Set<String> favourites = {};
  List<Recipe> suggestions = [];
  bool searched = false;
  bool showFavourites = false;

  static const green = Color(0xFF16845B);

  @override
  void initState() {
    super.initState();
    _loadFavourites();
  }

  @override
  void dispose() {
    ingredients.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFavourites() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      favourites = (prefs.getStringList('akfood_recipe_favourites') ?? [])
          .toSet();
    });
  }

  Future<void> _toggleFavourite(Recipe recipe) async {
    setState(() {
      if (favourites.contains(recipe.id)) {
        favourites.remove(recipe.id);
      } else {
        favourites.add(recipe.id);
      }
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'akfood_recipe_favourites',
      favourites.toList(),
    );
  }

  void _suggestRecipes() {
    final input = ingredients.text
        .toLowerCase()
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter at least one ingredient.')),
      );
      return;
    }

    final matched = akfoodRecipes.where((recipe) {
      return recipe.keywords.any((keyword) =>
          input.any((item) =>
              item.contains(keyword) || keyword.contains(item)));
    }).toList();

    setState(() {
      suggestions = matched;
      searched = true;
      showFavourites = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayed = showFavourites
        ? akfoodRecipes.where((r) => favourites.contains(r.id)).toList()
        : suggestions;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        title: const Text('AKFOOD Recipes',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Favourite recipes',
            icon: Icon(
              showFavourites ? Icons.favorite : Icons.favorite_border,
              color: showFavourites ? Colors.red : null,
            ),
            onPressed: () => setState(() {
              showFavourites = !showFavourites;
            }),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4EC),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.restaurant_menu, size: 35, color: green),
                SizedBox(height: 12),
                Text(
                  'Cook something delicious',
                  style: TextStyle(
                      fontSize: 23, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6),
                Text(
                  'Enter the ingredients you have. AKFOOD will find matching recipe ideas.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Your available ingredients',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: ingredients,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'e.g. apple, banana, oats, milk, honey',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _suggestRecipes,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Find matching recipes'),
              style: FilledButton.styleFrom(
                backgroundColor: green,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                showFavourites
                    ? 'Your favourite recipes'
                    : 'Recipe suggestions',
                style: const TextStyle(
                    fontSize: 19, fontWeight: FontWeight.w800),
              ),
              if (displayed.isNotEmpty)
                Text('${displayed.length} recipes',
                    style: const TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 12),
          if (displayed.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 35),
              child: Column(
                children: [
                  Icon(
                    showFavourites
                        ? Icons.favorite_border
                        : Icons.search_off,
                    size: 48,
                    color: green,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    showFavourites
                        ? 'No favourite recipes yet.'
                        : searched
                            ? 'No matching recipes found.'
                            : 'Enter ingredients to discover recipes.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15),
                  ),
                  if (searched && !showFavourites)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Try common ingredients such as apple, banana, oats, milk, tomato or rice.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            )
          else
            ...displayed.map((recipe) => _recipeCard(recipe)),
          const SizedBox(height: 20),
          const Text(
            'Nutrition values are approximate estimates per serving. '
            'Actual values depend on ingredient quantities and preparation.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _recipeCard(Recipe recipe) {
    final favourite = favourites.contains(recipe.id);

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5EEE8)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RecipeDetailScreen(
              recipe: recipe,
              isFavourite: favourite,
              onFavourite: () => _toggleFavourite(recipe),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4EC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.restaurant,
                  size: 28,
                  color: green,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 5),
                    Text(recipe.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 7),
                    Text(
                      '${recipe.minutes} min  •  ${recipe.calories} kcal  •  ${recipe.servings} serving(s)',
                      style: const TextStyle(
                          fontSize: 12, color: green),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _toggleFavourite(recipe),
                icon: Icon(
                  favourite ? Icons.favorite : Icons.favorite_border,
                  color: favourite ? Colors.red : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RecipeDetailScreen extends StatelessWidget {
  final Recipe recipe;
  final bool isFavourite;
  final VoidCallback onFavourite;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.isFavourite,
    required this.onFavourite,
  });

  static const green = Color(0xFF16845B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        title: const Text('Recipe details'),
        actions: [
          IconButton(
            onPressed: onFavourite,
            icon: Icon(
              isFavourite ? Icons.favorite : Icons.favorite_border,
              color: isFavourite ? Colors.red : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4EC),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.restaurant_menu,
                size: 75, color: green),
          ),
          const SizedBox(height: 18),
          Text(recipe.name,
              style: const TextStyle(
                  fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 7),
          Text(recipe.description,
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 18),
          Row(
            children: [
              _info(Icons.schedule, '${recipe.minutes} min'),
              _info(Icons.people_outline, '${recipe.servings} servings'),
              _info(Icons.local_fire_department,
                  '${recipe.calories} kcal'),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Nutrition estimate per serving',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _nutrition('Protein', '${recipe.protein} g'),
                  _nutrition('Carbs', '${recipe.carbs} g'),
                  _nutrition('Fat', '${recipe.fat} g'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Ingredients',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...recipe.ingredients.map((item) => Card(
                color: Colors.white,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline,
                          color: green, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 22),
          const Text('Cooking instructions',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...List.generate(recipe.steps.length, (index) => Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: const Color(0xFFE6F4EC),
                        child: Text('${index + 1}',
                            style: const TextStyle(
                                color: green, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(recipe.steps[index])),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 15),
          const Text(
            'Check ingredient labels and dietary requirements before cooking. '
            'Nutrition values are estimates, not laboratory measurements.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String label) => Expanded(
        child: Column(
          children: [
            Icon(icon, color: green),
            const SizedBox(height: 5),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12)),
          ],
        ),
      );

  Widget _nutrition(String label, String value) => Column(
        children: [
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.grey)),
        ],
      );
}

class AnalyticsScreen extends StatefulWidget { const AnalyticsScreen({super.key}); @override State<AnalyticsScreen> createState()=>_AnalyticsScreenState(); }
class _AnalyticsScreenState extends State<AnalyticsScreen>{List<Map<String,dynamic>> rows=[];String error='';@override void initState(){super.initState();_load();}Future<void> _load()async{try{final r=await AuthService.getFoodImageHistory();if(mounted)setState(()=>rows=r);}catch(e){if(mounted)setState(()=>error=e.toString());}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Analytics')),body:ListView(padding:const EdgeInsets.all(20),children:[Text('Total scans: ${rows.length}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold)),const SizedBox(height:12),Text('Completed analyses: ${rows.where((e)=>e['analysis_status']=='completed').length}'),Text('Pending analyses: ${rows.where((e)=>e['analysis_status']=='not_analyzed').length}'),if(error.isNotEmpty)Text(error),const SizedBox(height:14),const Text('Recent scan activity',style:TextStyle(fontWeight:FontWeight.bold)),...rows.take(20).map((r)=>ListTile(leading:const Icon(Icons.insights),title:Text(r['original_name']?.toString()??'Food image'),subtitle:Text(r['analysis_status']?.toString()??'Unknown status')))]));}


class PdfReportsScreen extends StatefulWidget {
  const PdfReportsScreen({super.key});

  @override
  State<PdfReportsScreen> createState() => _PdfReportsScreenState();
}

class _PdfReportsScreenState extends State<PdfReportsScreen> {
  bool busy = false;

  String message =
      'Generate a PDF report containing your saved food analysis history.';

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16845B);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Reports'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F4EC),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf_outlined,
                    color: green,
                    size: 55,
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'Your Food Reports',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),

                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),

                const Card(
                  elevation: 0,
                  color: Color(0xFFF5F8F6),
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _ReportFeature(
                          icon: Icons.history,
                          title: 'Analysis History',
                          subtitle: 'Saved food analysis records',
                        ),
                        SizedBox(height: 18),
                        _ReportFeature(
                          icon: Icons.analytics_outlined,
                          title: 'Analysis Details',
                          subtitle: 'Available results and status',
                        ),
                        SizedBox(height: 18),
                        _ReportFeature(
                          icon: Icons.download_outlined,
                          title: 'PDF Export',
                          subtitle: 'Generate and save your report',
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: busy ? null : _generate,
                    icon: busy
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.download),
                    label: Text(
                      busy ? 'Preparing report...' : 'Generate PDF Report',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: green,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _generate() async {
    setState(() {
      busy = true;
      message = 'Collecting your food analysis records...';
    });

    try {
      final rows = await AuthService.getFoodImageHistory();

      if (rows.isEmpty) {
        if (!mounted) return;
        setState(() {
          message = 'No saved food analyses found. Scan some food first.';
        });
        return;
      }

      final doc = pw.Document();

      doc.addPage(
        pw.MultiPage(
          build: (context) => [
            pw.Header(
              level: 0,
              child: pw.Text('AKFOOD - Food Intelligence Report'),
            ),
            pw.Paragraph(
              text: 'Generated: ${DateTime.now()}',
            ),
            pw.Paragraph(
              text: 'Total saved scans: ${rows.length}',
            ),
            pw.Divider(),

            ...rows.take(50).map(
              (r) => pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    r['original_name']?.toString() ?? 'Food scan',
                    style: const pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  pw.Text(
                    'Status: ${r['analysis_status'] ?? 'Unknown'}',
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    'Analysis: ${r['analysis_result'] ?? 'Not analysed'}',
                  ),
                  pw.Divider(),
                ],
              ),
            ),
          ],
        ),
      );

      await Printing.layoutPdf(
        onLayout: (format) => doc.save(),
      );

      if (!mounted) return;

      setState(() {
        message = 'Your AKFOOD PDF report has been generated successfully.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        message = 'Could not generate report: $e';
      });
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }
}

class _ReportFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ReportFeature({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF16845B), size: 25),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}