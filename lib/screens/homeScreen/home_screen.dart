import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:puremart/provider/sign_in_provider.dart';
import 'package:puremart/provider/shoes_provider.dart';
import 'package:puremart/provider/cart_provider.dart';
import 'package:puremart/screens/shoes/shoes_list_screen.dart';
import 'package:puremart/screens/shoes/shoe_detail_screen.dart';
import 'package:puremart/screens/cart/cart_screen.dart';
import 'package:puremart/screens/search/search_screen.dart';
import 'package:puremart/screens/userScreens/settings_screen.dart';
import 'package:puremart/widgets/shoe_card.dart';
import 'package:puremart/widgets/category_chip.dart';
import 'package:puremart/services/sample_data_service.dart';
import 'package:puremart/utils/colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final shoesProvider = Provider.of<ShoesProvider>(context, listen: false);
      shoesProvider.loadShoes();

      final signInProvider = Provider.of<SignInProvider>(context, listen: false);
      if (signInProvider.isLoggedIn && signInProvider.uid != null) {
        final cartProvider = Provider.of<CartProvider>(context, listen: false);
        cartProvider.loadCartItems(signInProvider.uid!);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: seraBlack,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: [
          _buildHomeContent(),
          ShoesListScreen(),
          SearchScreen(),
          CartScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
        onPressed: () async {
          try {
            await SampleDataService.addSampleShoes();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Sample shoes added successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
              // Reload shoes
              Provider.of<ShoesProvider>(context, listen: false).loadShoes();
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error adding sample shoes: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
        backgroundColor: seraOrange,
        child: Icon(Icons.add_shopping_cart, color: seraBlack),
      )
          : null,
    );
  }

  Widget _buildHomeContent() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildSearchBar(),
            const SizedBox(height: 24),
            _buildCategories(),
            const SizedBox(height: 24),
            _buildFeaturedSection(),
            const SizedBox(height: 24),
            _buildNewArrivals(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<SignInProvider>(
      builder: (context, signInProvider, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello${signInProvider.isLoggedIn ? ', ${signInProvider.displayName?.split(' ').first ?? 'User'}' : ''}!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: seraWhite,
                    fontFamily: 'Roboto',
                  ),
                ),
                Text(
                  'Find your perfect shoes',
                  style: TextStyle(
                    fontSize: 16,
                    color: seraGray,
                    fontFamily: 'Roboto',
                  ),
                ),
              ],
            ),
            Consumer<CartProvider>(
              builder: (context, cartProvider, child) {
                return Stack(
                  children: [
                    IconButton(
                      onPressed: () {
                        _pageController.animateToPage(
                          3,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      icon: Icon(
                        Icons.shopping_bag_outlined,
                        color: seraWhite,
                        size: 28,
                      ),
                    ),
                    if (cartProvider.itemCount > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: seraOrange,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${cartProvider.itemCount}',
                            style: TextStyle(
                              color: seraWhite,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          2,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: seraGray.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: seraGray.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.search,
              color: seraGray,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              'Search for shoes...',
              style: TextStyle(
                color: seraGray,
                fontSize: 16,
                fontFamily: 'Roboto',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return Consumer<ShoesProvider>(
      builder: (context, shoesProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Categories',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: seraWhite,
                fontFamily: 'Roboto',
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: shoesProvider.categories.length,
                itemBuilder: (context, index) {
                  final category = shoesProvider.categories[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: CategoryChip(
                      label: category,
                      isSelected: shoesProvider.selectedCategory == category,
                      onTap: () {
                        shoesProvider.setSelectedCategory(category);
                        _pageController.animateToPage(
                          1,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFeaturedSection() {
    return Consumer<ShoesProvider>(
      builder: (context, shoesProvider, child) {
        if (shoesProvider.isLoading) {
          return _buildLoadingGrid();
        }

        if (shoesProvider.featuredShoes.isEmpty) {
          return _buildEmptySection('No featured shoes available');
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Featured',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: seraWhite,
                    fontFamily: 'Roboto',
                  ),
                ),
                TextButton(
                  onPressed: () {
                    _pageController.animateToPage(
                      1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Text(
                    'See All',
                    style: TextStyle(
                      color: seraOrange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 280,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: shoesProvider.featuredShoes.length,
                itemBuilder: (context, index) {
                  final shoe = shoesProvider.featuredShoes[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: SizedBox(
                      width: 200,
                      child: ShoeCard(
                        shoe: shoe,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ShoeDetailScreen(shoe: shoe),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNewArrivals() {
    return Consumer<ShoesProvider>(
      builder: (context, shoesProvider, child) {
        if (shoesProvider.isLoading) {
          return _buildLoadingGrid();
        }

        final newArrivals = shoesProvider.allShoes.take(6).toList();

        if (newArrivals.isEmpty) {
          return _buildEmptySection('No new arrivals available');
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'New Arrivals',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: seraWhite,
                    fontFamily: 'Roboto',
                  ),
                ),
                TextButton(
                  onPressed: () {
                    _pageController.animateToPage(
                      1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Text(
                    'See All',
                    style: TextStyle(
                      color: seraOrange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: newArrivals.length,
              itemBuilder: (context, index) {
                final shoe = newArrivals[index];
                return ShoeCard(
                  shoe: shoe,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ShoeDetailScreen(shoe: shoe),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: seraGray.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }

  Widget _buildEmptySection(String message) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: seraGray.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: seraGray.withValues(alpha: 0.2)),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            color: seraGray,
            fontSize: 16,
            fontFamily: 'Roboto',
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: seraBlack,
        border: Border(
          top: BorderSide(
            color: seraGray.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: seraBlack,
        selectedItemColor: seraOrange,
        unselectedItemColor: seraGray,
        currentIndex: _selectedIndex,
        onTap: (index) {
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined),
            activeIcon: Icon(Icons.category),
            label: 'Shop',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            activeIcon: Icon(Icons.shopping_bag),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
