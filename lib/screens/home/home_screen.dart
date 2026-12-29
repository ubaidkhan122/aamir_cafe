import 'package:aamir_cafe/providers/cart_provider.dart';
import 'package:aamir_cafe/providers/favourite_manager.dart';
import 'package:aamir_cafe/screens/Favourite/favourite_screen.dart';
import 'package:aamir_cafe/screens/Orders/my_order.dart';
import 'package:aamir_cafe/screens/foods/food_overview_screen.dart';
import 'package:aamir_cafe/screens/privacy/privacy_policy_screen.dart';
import 'package:aamir_cafe/screens/profile/profile_screen.dart';
import 'package:aamir_cafe/screens/settings/settings_screen.dart';
import 'package:aamir_cafe/screens/shopping%20cart/cart_screen.dart';
import 'package:aamir_cafe/screens/terms%20and%20conditions/terms_condition_screen.dart';
import 'package:aamir_cafe/screens/widgets/item_banner.dart';
import 'package:aamir_cafe/screens/widgets/item_category.dart';
import 'package:aamir_cafe/screens/widgets/item_food.dart';
import 'package:aamir_cafe/screens/login/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class HomeScreen extends StatefulWidget {

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class FoodItem {
  final String title;
  final String image;
  final String price;
  final String category;

  FoodItem({
    required this.title,
    required this.image,
    required this.price,
    required this.category,
  });
}

int bottomIndex = 0;
bool showAllCategories = false;
bool showAllProducts = false;


class _HomeScreenState extends State<HomeScreen> {

  TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  String selectedCategory = 'All';

  final List<FoodItem> allFoods = [
    FoodItem(
        title: 'Crown Crust Pizza',
        image: 'crown crust.jpg',
        price: '1500',
        category: 'Pizza'),
    FoodItem(
        title: 'Zinger',
        image: 'product2.jpg',
        price: '300',
        category: 'Burgers'),
    FoodItem(
        title: 'Fries',
        image: 'product5.jpg',
        price: '250',
        category: 'Fries'),
    FoodItem(
        title: 'Rice',
        image: 'product3.jpg',
        price: '800',
        category: 'Rice'),
    FoodItem(
        title: 'Seekh kabab',
        image: 'product4.jpg',
        price: '350',
        category: 'BBQ'),
    FoodItem(
        title: 'Mutton Shinwari karahi',
        image: 'product6.jpg',
        price: '1200 - 2300',
        category: 'ALL'),
    FoodItem(
        title: 'Hot Gulab Jamun',
        image: 'hot gulab jamun.jpg',
        price: '550 per kg',
        category: 'Cookies'),
    FoodItem(
        title: 'Gajar Halwa',
        image: 'gajar halwa.jpg',
        price: '800 per kg',
        category: 'Cookies'),
    FoodItem(
        title: 'Malai Boti',
        image: 'malai boti.jpg',
        price: '340',
        category: 'BBQ'),
    FoodItem(
        title: 'Chicken Chest piece',
        image: 'chicken chest piece.jpg',
        price: '320',
        category: 'BBQ'),
    FoodItem(
        title: 'Chicken Angara',
        image: 'chicken angara.jpg',
        price: '1200',
        category: 'BBQ'),
    FoodItem(
        title: 'Mutton Shinwari karahi',
        image: 'product6.jpg',
        price: '2300 per kg',
        category: 'ALL'),
  ];

  // NOTE: hardcoded cartItems list hata di gayi hai.
  // Cart ab CartProvider se manage hota hai (globally, poori app mein shared).

  List<FoodItem> get filteredFoods {
    List<FoodItem> foods = selectedCategory == 'All'
        ? allFoods
        : allFoods
        .where((food) => food.category == selectedCategory)
        .toList();

    if (searchQuery.isEmpty) return foods;

    return foods
        .where((food) =>
        food.title.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
  }

  List<String> banners = ['banner 1.jpg', 'banner 2.jpg', 'banner 3.jpg'];
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'title': 'Pizza', 'image': 'pizza.png', 'color': Colors.orange},
      {'title': 'Fries', 'image': 'fried potatoes.png', 'color': Colors.blueAccent},
      {'title': 'Burgers', 'image': 'burger.png', 'color': Colors.purple},
      {'title': 'Drinks', 'image': 'soda.png', 'color': Colors.green},
      {'title': 'Cookies', 'image': 'cookies.png', 'color': Colors.indigo},
      {'title': 'BBQ', 'image': 'barbecue.png', 'color': Colors.grey},
      {'title': 'Shakes', 'image': 'milkshake.png', 'color': Colors.lime},
      {'title': 'Rice', 'image': 'fried-rice.png', 'color': Colors.blueAccent},
      {'title': 'All', 'image': 'burger (1).png', 'color': Colors.purple},
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text("Aamir Cafe Bakers & Restaurant"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CartScreen(),
                  ),
                );
              },
              child: Stack(
                children: [
                  const Icon(Icons.shopping_cart, size: 28),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      // Badge count ab CartProvider se aa raha hai
                      child: Consumer<CartProvider>(
                        builder: (context, cart, child) {
                          return Text(
                            cart.itemCount.toString(),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: Colors.orange,
        child: ListView(
          children: [
            Image.asset('assets/images/logo.jpg'),
            ListTile(
              title: const Text('Home'),
              leading: const Icon(CupertinoIcons.profile_circled),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                );
              },
            ),
            ListTile(
              title: const Text('My Profile'),
              leading: const Icon(CupertinoIcons.profile_circled),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
            ListTile(
              title: const Text('My orders'),
              leading: const Icon(Icons.shopping_bag_outlined),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyOrder()),
                );
              },
            ),
            ListTile(
              title: const Text('Favourite'),
              leading: const Icon(Icons.favorite_border_rounded),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FavouriteScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text("Privacy Policy"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PrivacyPolicyScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.policy_outlined),
              title: const Text("Terms & Conditions"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TermsConditionsScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text(
                "Delete Account",
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                _showDeleteDialog(context);
              },
            ),
            ListTile(
              title: const Text('Settings'),
              leading: const Icon(Icons.settings),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Logout"),
                    content: const Text("Are you sure you want to logout?"),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);

                          // Logged-in user ki id aur favourites saaf karein
                          ProfileScreen.currentUserId = null;
                          FavouriteManager.favourites.value = [];

                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                                (route) => false,
                          );
                        },
                        child: const Text("Logout"),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: bottomIndex,
        onTap: (index) {
          setState(() {
            bottomIndex = index;
          });

          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          }

          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          }
        },
        backgroundColor: Colors.orange,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.profile_circled), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),

      body: ListView(
        children: [
          Card(
            margin: const EdgeInsets.all(15),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: const InputDecoration(
                hintText: 'Search foods',
                prefixIcon: Icon(Icons.search),
                suffixIcon: Icon(Icons.filter_list),
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(15),
              ),
            ),
          ),
          SizedBox(
            height: 150,
            child: PageView(
              onPageChanged: (value) {
                setState(() {
                  currentIndex = value;
                });
              },
              children: [
                for (String banner in banners) ItemBanner(image: banner),
              ],
            ),
          ),
          SizedBox(
            height: 30,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int index = 0; index < banners.length; index++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: currentIndex == index ? 12 : 8,
                      width: currentIndex == index ? 12 : 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: currentIndex == index
                            ? Colors.grey
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ListTile(
            title: const Text('Categories'),
            trailing: InkWell(
              onTap: () {
                setState(() {
                  showAllCategories = true;
                });
              },
              child: const Text(
                'SHOW ALL',
                style: TextStyle(color: Colors.indigo),
              ),
            ),
          ),

          showAllCategories
              ? GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(10),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedCategory = categories[index]['title'] as String;
                    showAllCategories = false;
                    showAllProducts = false;
                  });
                },
                child: ItemCategory(
                  title: categories[index]['title'] as String,
                  image: categories[index]['image'] as String,
                  color: categories[index]['color'] as Color,
                ),
              );
            },
          )
              : SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(6),
              itemCount: categories.length,
              separatorBuilder: (context, index) =>
              const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedCategory =
                      categories[index]['title'] as String;
                      showAllProducts = false;
                    });
                  },
                  child: ItemCategory(
                    title: categories[index]['title'] as String,
                    image: categories[index]['image'] as String,
                    color: categories[index]['color'] as Color,
                  ),
                );
              },
            ),
          ),

          ListTile(
            title: const Text('Products'),
            trailing: InkWell(
              onTap: () {
                setState(() {
                  showAllProducts = true;
                  showAllCategories = false;
                  selectedCategory = 'All';
                  searchQuery = '';
                  searchController.clear();
                });
              },
              child: const Text(
                'SEE ALL',
                style: TextStyle(color: Colors.indigo),
              ),
            ),
          ),

          // Chota hint text taake user ko pata ho add to cart kaise karna hai
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              "Tip: Product ko press-and-hold karein cart mein add karne ke liye",
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 6),

          GridView.count(
            crossAxisCount: 2,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: (showAllProducts ? allFoods : filteredFoods).map((food) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onLongPress: () {
                      _addToCart(context, food);
                    },
                    child: ItemFood(
                      title: food.title,
                      image: food.image,
                      price: food.price,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FoodOverviewScreen(
                              title: food.title,
                              image: food.image,
                              price: food.price,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Favourite (dil) icon
                  Positioned(
                    top: 6,
                    right: 6,
                    child: ValueListenableBuilder<List<FavouriteItem>>(
                      valueListenable: FavouriteManager.favourites,
                      builder: (context, favourites, _) {
                        final isFav =
                        favourites.any((f) => f.title == food.title);

                        return GestureDetector(
                          onTap: () {
                            final added = FavouriteManager.toggle(
                              FavouriteItem(
                                title: food.title,
                                image: food.image,
                                price: food.price,
                              ),
                            );

                            ScaffoldMessenger.of(context)
                                .hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  added
                                      ? "${food.title} Added to favorites"
                                      : "${food.title} Removed from favorites",
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.white,
                            child: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: Colors.red,
                              size: 20,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// Product ko CartProvider ke through cart mein add karta hai
  void _addToCart(BuildContext context, FoodItem food) {
    // Agar price range hai (jaise "1200 - 2300"), to sirf pehla number lete hain
    final cleanPrice =
    food.price.split('-').first.trim().replaceAll(RegExp(r'[^0-9.]'), '');
    final double parsedPrice = double.tryParse(cleanPrice) ?? 0;

    context.read<CartProvider>().addToCart(
      food.title,
      food.image,
      parsedPrice,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${food.title} Added to cart"),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}

/// Logged-in user ka account Firestore se delete karta hai aur Login par bhej deta hai
Future<void> _deleteAccount(BuildContext context) async {
  final id = ProfileScreen.currentUserId;

  if (id == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Failed to delete account. Please log in again"),
      ),
    );
    return;
  }

  try {
    await FirebaseFirestore.instance.collection('users').doc(id).delete();
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Delete failed: $e")),
    );
    return;
  }

  ProfileScreen.currentUserId = null;
  FavouriteManager.favourites.value = [];

  if (!context.mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Account deleted successfully")),
  );

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
  );
}

void _showDeleteDialog(BuildContext screenContext) {
  showDialog(
    context: screenContext,
    builder: (context) => AlertDialog(
      title: const Text("Delete Account"),
      content: const Text(
        "Are you sure you want to delete your account? This action cannot be undone.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            _deleteAccount(screenContext);
          },
          child: const Text(
            "Delete",
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );
}