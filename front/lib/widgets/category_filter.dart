import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CategoryFilter extends StatefulWidget {
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const CategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  State<CategoryFilter> createState() => _CategoryFilterState();
}

class _CategoryFilterState extends State<CategoryFilter> {
  late String _current;

  @override
  void initState() {
    super.initState();
    _current = widget.selectedCategory;
  }

  @override
  void didUpdateWidget(covariant CategoryFilter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedCategory != widget.selectedCategory) {
      setState(() => _current = widget.selectedCategory);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'name': 'All', 'icon': Icons.grid_view_rounded},
      {'name': 'Chairs', 'icon': Icons.chair_outlined},
      {'name': 'Sofas', 'icon': Icons.weekend_outlined},
      {'name': 'Decor', 'icon': Icons.auto_awesome_outlined},
      {'name': 'Lights', 'icon': Icons.lightbulb_outline},
      {'name': 'Beds', 'icon': Icons.bed_outlined},
    ];

    final categoryMapping = {
      'All': 'Tous',
      'Chairs': 'Chaises',
      'Sofas': 'Canapés',
      'Decor': 'Deco',
      'Lights': 'Luminaires',
      'Beds': 'Lit',
    };

    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final frenchCategory = categoryMapping[category['name']]!;
          final selected = _current == frenchCategory;

          return GestureDetector(
            onTap: () {
              if (_current != frenchCategory) {
                setState(() => _current = frenchCategory);
              }
              widget.onCategorySelected(frenchCategory);
            },
            child: Container(
              width: 80,
              margin: const EdgeInsets.only(right: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFF1A1A2E) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFF1A1A2E)
                            : const Color(0xFFE8E8E8),
                        width: 2,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: const Color(0xFF1A1A2E).withOpacity(0.2),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: Icon(
                      category['icon'] as IconData,
                      color: selected ? Colors.white : const Color(0xFF9B9B9B),
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category['name'] as String,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? const Color(0xFF1A1A2E)
                          : const Color(0xFF9B9B9B),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
