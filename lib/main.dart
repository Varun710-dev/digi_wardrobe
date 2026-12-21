import 'dart:typed_data';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('wardrobe_items');
  await Hive.openBox('saved_outfits');

  runApp(const WardrobeApp());
}

// --------------------------------------------------
// APP COLOURS
// --------------------------------------------------

class AppColors {
  static const Color background = Color(0xFFF5F0E8);
  static const Color charcoal = Color(0xFF292720);
  static const Color sage = Color(0xFFA4A88F);
  static const Color sand = Color(0xFFC6A77B);
  static const Color card = Color(0xFFE9E1D5);
  static const Color muted = Color(0xFF777266);
}

// --------------------------------------------------
// MAIN APP
// --------------------------------------------------

class WardrobeApp extends StatelessWidget {
  const WardrobeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'wardrobe.',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.sage,
          primary: AppColors.charcoal,
          surface: AppColors.background,
        ),
        useMaterial3: true,
      ),
      home: const MainNavigation(),
    );
  }
}

// --------------------------------------------------
// BOTTOM NAVIGATION
// --------------------------------------------------

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    HomeScreen(),
    ClosetScreen(),
    StylistScreen(),
    PlannerScreen(),
    ProfileScreen(),
  ];

  final List<IconData> icons = const [
    Icons.home_outlined,
    Icons.checkroom_outlined,
    Icons.auto_awesome_outlined,
    Icons.calendar_month_outlined,
    Icons.person_outline,
  ];

  final List<String> labels = const [
    'Home',
    'My Closet',
    'Stylist',
    'Planner',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.background,
        selectedIndex: selectedIndex,
        indicatorColor: AppColors.card,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: List.generate(
          labels.length,
          (index) => NavigationDestination(
            icon: Icon(icons[index]),
            label: labels[index],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// HOME SCREEN
// --------------------------------------------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wardrobeBox = Hive.box('wardrobe_items');

    return ValueListenableBuilder(
      valueListenable: wardrobeBox.listenable(),
      builder: (context, box, child) {
        final items = box.values
            .where((item) => item is Map)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        final categories = [
          'Tops',
          'Bottoms',
          'Dresses',
          'Shoes',
          'Bags',
          'Accessories',
        ];

        final categoryCounts = {
          for (final category in categories)
            category: items
                .where((item) => item['category'] == category)
                .length,
        };

        final recentKeys = box.keys.toList()
          ..sort((a, b) => b.toString().compareTo(a.toString()));

        final recentItems = recentKeys
            .take(4)
            .map((key) => box.get(key))
            .where((item) => item is Map)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'wardrobe.',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'YOUR PERSONAL STYLE SPACE',
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 1.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'What should you wear today?',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          size: 28,
                          color: AppColors.charcoal,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Let your wardrobe inspire you.',
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Visit AI Stylist to create an outfit.',
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.charcoal,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                            child: const Text('Pick my outfit'),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),
                  const Text(
                    'Your wardrobe',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _dashboardCard(
                          'Clothing items',
                          items.length.toString(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _dashboardCard(
                          'Saved outfits',
                          Hive.box('saved_outfits').length.toString(),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),
                  const Text(
                    'Categories',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 14),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: categories.map((category) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$category  ${categoryCounts[category]}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: AppColors.charcoal,
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 28),
                  const Text(
                    'Recently added',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 14),

                  if (recentItems.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Your recently added clothing items will appear here.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    )
                  else
                    SizedBox(
                      height: 155,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: recentItems.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final item = recentItems[index];
                          final imageData = item['image'];

                          return ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: imageData is List
                                ? Image.memory(
                                    Uint8List.fromList(imageData.cast<int>()),
                                    width: 115,
                                    height: 155,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 115,
                                    height: 155,
                                    color: AppColors.card,
                                    child: const Icon(Icons.image),
                                  ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _dashboardCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// CLOTHING ITEM MODEL
// --------------------------------------------------

class ClothingItem {
  final String id;
  final Uint8List image;
  final String category;
  final String name;
  final String color;
  final String brand;
  final String material;
  final String season;

  ClothingItem({
    required this.id,
    required this.image,
    required this.category,
    required this.name,
    this.color = '',
    this.brand = '',
    this.material = '',
    this.season = 'All seasons',
  });
}

// --------------------------------------------------
// MY CLOSET SCREEN
// --------------------------------------------------

class ClosetScreen extends StatefulWidget {
  const ClosetScreen({super.key});

  @override
  State<ClosetScreen> createState() => _ClosetScreenState();
}

class _ClosetScreenState extends State<ClosetScreen> {
  final ImagePicker picker = ImagePicker();
  final Box wardrobeBox = Hive.box('wardrobe_items');

  List<ClothingItem> items = [];

  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Tops',
    'Bottoms',
    'Dresses',
    'Shoes',
    'Bags',
    'Accessories',
  ];

  @override
  void initState() {
    super.initState();
    loadClothing();
  }

  void loadClothing() {
    final List<ClothingItem> loadedItems = [];

    for (final entry in wardrobeBox.toMap().entries) {
      final value = entry.value;
      if (value is! Map) continue;

      final data = Map<String, dynamic>.from(value);

      loadedItems.add(
        ClothingItem(
          id: entry.key.toString(),
          image: Uint8List.fromList(List<int>.from(data['image'] ?? [])),
          category: data['category'] ?? 'Tops',
          name: data['name'] ?? 'Clothing item',
          color: data['color'] ?? '',
          brand: data['brand'] ?? '',
          material: data['material'] ?? '',
          season: data['season'] ?? 'All seasons',
        ),
      );
    }

    if (mounted) {
      setState(() {
        items = loadedItems.reversed.toList();
      });
    }
  }

  Future<void> addClothing(ImageSource source) async {
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (pickedFile == null) return;

      final Uint8List imageBytes = await pickedFile.readAsBytes();

      if (!mounted) return;

      String selectedItemCategory = 'Tops';

      final result = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                backgroundColor: AppColors.background,
                title: const Text('Select category'),
                content: DropdownButtonFormField<String>(
                  value: selectedItemCategory,
                  decoration: const InputDecoration(
                    labelText: 'Clothing category',
                  ),
                  items: categories.where((category) => category != 'All').map((
                    category,
                  ) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() {
                        selectedItemCategory = value;
                      });
                    }
                  },
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext, selectedItemCategory);
                    },
                    child: const Text('Continue'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (result == null || !mounted) return;

      final String id = DateTime.now().microsecondsSinceEpoch.toString();

      await wardrobeBox.put(id, {
        'image': imageBytes.toList(),
        'category': result,
        'name': result,
        'color': '',
        'brand': '',
        'material': '',
        'season': 'All seasons',
      });

      loadClothing();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Clothing item added successfully!')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unable to add image: $error')));
    }
  }

  void showAddOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Add clothing',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Choose from gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    addClothing(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Take a photo'),
                  onTap: () {
                    Navigator.pop(context);
                    addClothing(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> showItemDetails(ClothingItem item) async {
    final nameController = TextEditingController(text: item.name);
    final colorController = TextEditingController(text: item.color);
    final brandController = TextEditingController(text: item.brand);
    final materialController = TextEditingController(text: item.material);

    String selectedSeason = item.season;

    final seasons = [
      'All seasons',
      'Summer',
      'Winter',
      'Monsoon',
      'Spring',
      'Autumn',
    ];

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.background,
              title: const Text('Clothing details'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    TextField(
                      controller: colorController,
                      decoration: const InputDecoration(labelText: 'Colour'),
                    ),
                    TextField(
                      controller: brandController,
                      decoration: const InputDecoration(labelText: 'Brand'),
                    ),
                    TextField(
                      controller: materialController,
                      decoration: const InputDecoration(labelText: 'Material'),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: seasons.contains(selectedSeason)
                          ? selectedSeason
                          : 'All seasons',
                      decoration: const InputDecoration(labelText: 'Season'),
                      items: seasons.map((season) {
                        return DropdownMenuItem(
                          value: season,
                          child: Text(season),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedSeason = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      await wardrobeBox.put(item.id, {
        'image': item.image.toList(),
        'category': item.category,
        'name': nameController.text.trim(),
        'color': colorController.text.trim(),
        'brand': brandController.text.trim(),
        'material': materialController.text.trim(),
        'season': selectedSeason,
      });

      loadClothing();
    }

    nameController.dispose();
    colorController.dispose();
    brandController.dispose();
    materialController.dispose();
  }

  Future<void> deleteClothing(ClothingItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          title: const Text('Delete clothing item?'),
          content: const Text(
            'Are you sure you want to remove this item from your wardrobe?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await wardrobeBox.delete(item.id);
      loadClothing();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = selectedCategory == 'All'
        ? items
        : items.where((item) => item.category == selectedCategory).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Closet',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: showAddOptions,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 55,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = selectedCategory == category;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    selectedColor: AppColors.sage,
                    backgroundColor: AppColors.card,
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Text(
                  '${filteredItems.length} items',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: showAddOptions,
                  icon: const Icon(Icons.add),
                  label: const Text('Add item'),
                ),
              ],
            ),
          ),

          Expanded(
            child: filteredItems.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.checkroom_outlined,
                            size: 65,
                            color: AppColors.sage,
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            'Your closet is waiting!',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Add your clothing items to start building your digital wardrobe.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.muted),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: showAddOptions,
                            icon: const Icon(Icons.add),
                            label: const Text('Add clothing'),
                          ),
                        ],
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(15),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 15,
                          childAspectRatio: 0.72,
                        ),
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];

                      return GestureDetector(
                        onTap: () => showItemDetails(item),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.memory(item.image, fit: BoxFit.cover),
                                    Positioned(
                                      top: 5,
                                      right: 5,
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                            size: 20,
                                          ),
                                          onPressed: () => deleteClothing(item),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.category,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// AI STYLIST - MY CLOSET
// --------------------------------------------------

class StylistScreen extends StatefulWidget {
  const StylistScreen({super.key});

  @override
  State<StylistScreen> createState() => _StylistScreenState();
}

class _StylistScreenState extends State<StylistScreen> {
  final Box wardrobeBox = Hive.box('wardrobe_items');
  final Box savedOutfitsBox = Hive.box('saved_outfits');

  List<String> currentOutfit = [];

  List<List<String>> generatedOutfits = [];

  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    generateOutfits();
  }

  // CREATE OUTFIT COMBINATIONS FROM EXISTING CLOTHES

  void generateOutfits() {
    final tops = <String>[];
    final bottoms = <String>[];
    final dresses = <String>[];
    final shoes = <String>[];

    for (final key in wardrobeBox.keys) {
      final data = wardrobeBox.get(key);

      if (data is! Map) continue;

      final category = data['category'];

      if (category == 'Tops') tops.add(key.toString());
      if (category == 'Bottoms') bottoms.add(key.toString());
      if (category == 'Dresses') dresses.add(key.toString());
      if (category == 'Shoes') shoes.add(key.toString());
    }

    final combinations = <List<String>>[];

    // TOP + BOTTOM COMBINATIONS

    for (final top in tops) {
      for (final bottom in bottoms) {
        combinations.add([top, bottom]);
      }
    }

    // DRESS OUTFITS

    for (final dress in dresses) {
      combinations.add([dress]);
    }

    // ADD SHOES TO EACH OUTFIT WHEN AVAILABLE

    final completeOutfits = <List<String>>[];

    for (final outfit in combinations) {
      if (shoes.isEmpty) {
        completeOutfits.add(outfit);
      } else {
        for (final shoe in shoes) {
          completeOutfits.add([...outfit, shoe]);
        }
      }
    }

    completeOutfits.shuffle(Random());

    setState(() {
      generatedOutfits = completeOutfits;
      currentIndex = 0;

      currentOutfit = generatedOutfits.isNotEmpty ? generatedOutfits.first : [];
    });
  }

  // SHOW NEXT OUTFIT

  void nextOutfit() {
    if (generatedOutfits.isEmpty) return;

    setState(() {
      currentIndex = (currentIndex + 1) % generatedOutfits.length;
      currentOutfit = generatedOutfits[currentIndex];
    });
  }

  // SAVE OUTFIT

  Future<void> saveOutfit() async {
    if (currentOutfit.isEmpty) return;

    final id = DateTime.now().microsecondsSinceEpoch.toString();

    await savedOutfitsBox.put(id, {
      'itemIds': List<String>.from(currentOutfit),
      'createdAt': DateTime.now().toIso8601String(),
      'title': 'My outfit',
    });

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Outfit saved successfully!')));
  }

  // BUILD OUTFIT ITEM CARD

  Widget outfitItemCard(String id) {
    final data = wardrobeBox.get(id);

    if (data is! Map) {
      return const SizedBox.shrink();
    }

    final image = data['image'];
    final name = data['name'] ?? 'Clothing item';
    final category = data['category'] ?? '';

    return Container(
      width: 145,
      height: 215,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 155,
            width: double.infinity,
            child: image is List
                ? Image.memory(
                    Uint8List.fromList(image.cast<int>()),
                    fit: BoxFit.cover,
                  )
                : const Center(child: Icon(Icons.image)),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  category.toString(),
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // STYLIST UI

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: wardrobeBox.listenable(),
      builder: (context, box, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text(
              'AI Stylist',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MY CLOSET',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.5,
                    color: AppColors.muted,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Discover your next look.',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Create outfit combinations using clothes you already own.',
                  style: TextStyle(color: AppColors.muted, fontSize: 14),
                ),

                const SizedBox(height: 25),

                if (currentOutfit.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          size: 55,
                          color: AppColors.sage,
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'Not enough outfit combinations yet.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Add at least one top and one bottom, or a dress, to start creating outfits.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.muted),
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: () {
                            generateOutfits();
                          },
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  color: AppColors.charcoal,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'YOUR OUTFIT',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: currentOutfit
                                  .map(outfitItemCard)
                                  .toList(),
                            ),

                            const SizedBox(height: 20),

                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: nextOutfit,
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Another look'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: saveOutfit,
                                    icon: const Icon(Icons.favorite_border),
                                    label: const Text('Save look'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.charcoal,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        '${generatedOutfits.length} outfit combinations available',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 35),

                // SAVED OUTFITS
                const Text(
                  'Saved outfits',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 14),

                ValueListenableBuilder(
                  valueListenable: savedOutfitsBox.listenable(),
                  builder: (context, savedBox, child) {
                    if (savedBox.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          'Your favourite outfits will appear here.',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      );
                    }

                    return Column(
                      children: savedBox.keys.map((key) {
                        final outfit = savedBox.get(key);

                        if (outfit is! Map) {
                          return const SizedBox.shrink();
                        }

                        final ids = List<String>.from(outfit['itemIds'] ?? []);

                        final validIds = ids
                            .where((id) => wardrobeBox.containsKey(id))
                            .toList();

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'My outfit',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () async {
                                      await savedOutfitsBox.delete(key);
                                    },
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                              if (validIds.isNotEmpty)
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: validIds.map((id) {
                                    final data = wardrobeBox.get(id);
                                    final image = data['image'];

                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: image is List
                                          ? Image.memory(
                                              Uint8List.fromList(
                                                image.cast<int>(),
                                              ),
                                              width: 75,
                                              height: 90,
                                              fit: BoxFit.cover,
                                            )
                                          : const SizedBox.shrink(),
                                    );
                                  }).toList(),
                                )
                              else
                                const Text(
                                  'Some clothing items in this outfit have been deleted.',
                                  style: TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --------------------------------------------------
// PLANNER PLACEHOLDER
// --------------------------------------------------

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BasicPage(
      title: 'Planner',
      subtitle: 'Plan your outfits around your events.',
      icon: Icons.calendar_month_outlined,
    );
  }
}

// --------------------------------------------------
// PROFILE PLACEHOLDER
// --------------------------------------------------

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BasicPage(
      title: 'Profile',
      subtitle: 'Manage your preferences and account.',
      icon: Icons.person_outline,
    );
  }
}

// --------------------------------------------------
// REUSABLE PLACEHOLDER PAGE
// --------------------------------------------------

class BasicPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const BasicPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'wardrobe.',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 65, color: AppColors.sage),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: AppColors.muted),
              ),
              const SizedBox(height: 20),
              const Text(
                'Coming soon',
                style: TextStyle(
                  color: AppColors.sand,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
