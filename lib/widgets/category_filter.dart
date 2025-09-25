import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

class CategoryFilter extends StatelessWidget {
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const CategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'key': 'all', 'label': 'All', 'icon': Icons.home_outlined},
      {'key': 'rent', 'label': 'Rent', 'icon': Icons.key_outlined},
      {'key': 'buy', 'label': 'Buy', 'icon': Icons.shopping_cart_outlined},
      {'key': 'sell', 'label': 'Sell', 'icon': Icons.sell_outlined},
    ];

    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category['key'];
          print('🏷️ Building category ${category['key']}, selected: $selectedCategory, isSelected: $isSelected');
          
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                print('🏷️ Category ${category['key']} tapped');
                onCategorySelected(category['key'] as String);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primaryColor : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isSelected ? AppTheme.primaryColor : AppTheme.gray300,
                    width: 1.5,
                  ),
                  boxShadow: isSelected ? AppTheme.cardShadow : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 100),
                      child: Icon(
                        category['icon'] as IconData,
                        key: ValueKey('${category['key']}_$isSelected'),
                        size: 18,
                        color: isSelected ? Colors.white : AppTheme.textSecondaryColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 100),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: isSelected ? Colors.white : AppTheme.textSecondaryColor,
                        fontWeight: FontWeight.w600,
                      ) ?? const TextStyle(),
                      child: Text(category['label'] as String),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
