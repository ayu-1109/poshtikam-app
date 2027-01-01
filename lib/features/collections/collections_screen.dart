import 'package:flutter/material.dart';
import '../../core/poshtikam_theme.dart';
import '../../shared/mock_catalog.dart';

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.15,
      ),
      itemCount: MockCatalog.collections.length,
      itemBuilder: (context, index) {
        final col = MockCatalog.collections[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${index + 1}. ${col.title}',
                  style: const TextStyle(
                    color: PoshtikamColors.royalPlum,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  col.subtitle,
                  style: const TextStyle(color: PoshtikamColors.muted, fontSize: 12),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
