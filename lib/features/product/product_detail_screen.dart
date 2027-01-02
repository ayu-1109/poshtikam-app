if (p.variants.isNotEmpty) ...[
  const Padding(
    padding: EdgeInsets.fromLTRB(16, 18, 16, 10),
    child: Text(
      'Size:',
      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
    ),
  ),
  Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(p.variants.length, (i) {
          final v = p.variants[i];
          final selected = _selectedVariant == i;
          return Padding(
            padding: EdgeInsets.only(right: i == p.variants.length - 1 ? 0 : 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(PoshtikamTheme.radius),
              onTap: () => setState(() {
                _selectedVariant = i;
                _quantity = 1;
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                decoration: BoxDecoration(
                  color: selected
                      ? PoshtikamTheme.accentPurple.withValues(alpha: 0.08)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(PoshtikamTheme.radius),
                  border: Border.all(
                    color: selected
                        ? PoshtikamTheme.accentPurple
                        : PoshtikamTheme.borderGrey,
                    width: selected ? 1.6 : 1,
                  ),
                ),
                child: Text(
                  v.title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? PoshtikamTheme.accentPurple
                        : Colors.black87,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    ),
  ),
],
