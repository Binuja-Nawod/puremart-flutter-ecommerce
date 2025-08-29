import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/shoes_provider.dart';
import '../../widgets/shoe_card.dart';
import '../../widgets/category_chip.dart';
import '../../utils/colors.dart';
import 'shoe_detail_screen.dart';

class ShoesListScreen extends StatelessWidget {
  const ShoesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: seraBlack,
      appBar: AppBar(
        backgroundColor: seraBlack,
        elevation: 0,
        title: Text(
          'All Shoes',
          style: TextStyle(
            color: seraWhite,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<ShoesProvider>(
        builder: (context, shoesProvider, child) {
          return Column(
            children: [
              // Categories filter
              Container(
                height: 60,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
                        },
                      ),
                    );
                  },
                ),
              ),
              
              // Shoes grid
              Expanded(
                child: shoesProvider.isLoading
                    ? _buildLoadingGrid()
                    : shoesProvider.filteredShoes.isEmpty
                        ? _buildEmptyState()
                        : _buildShoesGrid(shoesProvider.filteredShoes),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildShoesGrid(List shoes) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: shoes.length,
      itemBuilder: (context, index) {
        final shoe = shoes[index];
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
    );
  }

  Widget _buildLoadingGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            color: seraGray,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            'No shoes found',
            style: TextStyle(
              color: seraWhite,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try changing the category or check back later',
            style: TextStyle(
              color: seraGray,
              fontSize: 14,
              fontFamily: 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
