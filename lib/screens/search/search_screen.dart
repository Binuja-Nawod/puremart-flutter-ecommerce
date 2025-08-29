import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/shoes_provider.dart';
import '../../widgets/shoe_card.dart';
import '../../utils/colors.dart';
import '../shoes/shoe_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: seraBlack,
      appBar: AppBar(
        backgroundColor: seraBlack,
        elevation: 0,
        title: Text(
          'Search',
          style: TextStyle(
            color: seraWhite,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: Consumer<ShoesProvider>(
              builder: (context, shoesProvider, child) {
                if (shoesProvider.searchQuery.isEmpty) {
                  return _buildRecentSearches();
                }
                
                if (shoesProvider.searchResults.isEmpty) {
                  return _buildNoResults();
                }
                
                return _buildSearchResults(shoesProvider.searchResults);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: seraGray.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: seraGray.withValues(alpha: 0.2)),
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(color: seraWhite),
        onChanged: (value) {
          Provider.of<ShoesProvider>(context, listen: false).searchShoes(value);
        },
        decoration: InputDecoration(
          hintText: 'Search for shoes, brands...',
          hintStyle: TextStyle(color: seraGray),
          prefixIcon: Icon(Icons.search, color: seraGray),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: seraGray),
                  onPressed: () {
                    _searchController.clear();
                    Provider.of<ShoesProvider>(context, listen: false).searchShoes('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSearchResults(List shoes) {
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

  Widget _buildRecentSearches() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_outlined,
            color: seraGray,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            'Search for shoes',
            style: TextStyle(
              color: seraWhite,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Find your perfect pair from our collection',
            style: TextStyle(
              color: seraGray,
              fontSize: 14,
              fontFamily: 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _buildQuickSearches(),
        ],
      ),
    );
  }

  Widget _buildQuickSearches() {
    final quickSearches = ['Nike', 'Adidas', 'Running', 'Casual', 'Sneakers'];
    
    return Column(
      children: [
        Text(
          'Quick Searches',
          style: TextStyle(
            color: seraWhite,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            fontFamily: 'Roboto',
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: quickSearches.map((search) {
            return GestureDetector(
              onTap: () {
                _searchController.text = search;
                Provider.of<ShoesProvider>(context, listen: false).searchShoes(search);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: seraGray.withValues(alpha: 0.1),
                  border: Border.all(color: seraGray.withValues(alpha: 0.2)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  search,
                  style: TextStyle(
                    color: seraWhite,
                    fontSize: 14,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_outlined,
            color: seraGray,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            'No results found',
            style: TextStyle(
              color: seraWhite,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching with different keywords',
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
