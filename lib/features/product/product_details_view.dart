import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';
import '../../core/nutrition/traffic_lights.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import 'category_labels.dart';
import 'health_section.dart';

/// Product details (plans.md §8.1 step 3): header, traffic lights and the
/// nutrition table per 100 g and per pack.
class ProductDetailsView extends StatelessWidget {
  const ProductDetailsView({
    super.key,
    required this.product,
    this.mayBeOutdated = false,
  });

  final Product product;
  final bool mayBeOutdated;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final hasUnknown = [
      p.energyKcal100g,
      p.fat100g,
      p.satFat100g,
      p.carbs100g,
      p.sugars100g,
      p.fiber100g,
      p.protein100g,
      p.salt100g,
    ].contains(null);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        if (mayBeOutdated) ...[
          const _Notice(
            icon: Icons.cloud_off,
            text: "You're offline. Showing saved data that may be outdated.",
          ),
          const SizedBox(height: 16),
        ],
        _Header(product: p),
        const SizedBox(height: 24),
        ProductHealthSection(product: p),
        const SizedBox(height: 24),
        _SectionTitle('Traffic lights (per 100 g)'),
        const SizedBox(height: 8),
        _TrafficLights(product: p),
        const SizedBox(height: 24),
        _SectionTitle('Nutrition'),
        const SizedBox(height: 8),
        _NutritionTable(product: p),
        if (hasUnknown) ...[
          const SizedBox(height: 8),
          const Text('— = not known'),
        ],
        const SizedBox(height: 24),
        Text(
          p.source == ProductSource.off
              ? 'Product data © Open Food Facts contributors, '
                    'available under the Open Database License (ODbL).'
              : 'You added this product.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.titleMedium
        ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.text),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imageUrl;
    const placeholder = ColoredBox(
      color: AppColors.lightTeal,
      child: Center(
        child: Icon(
          Icons.inventory_2_outlined,
          color: AppColors.primary,
          size: 36,
        ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: 96,
            height: 96,
            child: imageUrl == null
                ? placeholder
                : Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    semanticLabel: 'Photo of ${product.name}',
                    errorBuilder: (_, _, _) => placeholder,
                  ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (product.brand case final brand?) Text(brand),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Tag(product.category.label),
                  if (product.packSizeG case final size?)
                    _Tag('${formatGrams(size)} pack'),
                  if (product.source == ProductSource.custom)
                    const _Tag('Added by you'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.lightTeal,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }
}

class _TrafficLights extends StatelessWidget {
  const _TrafficLights({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Sugar', LimitedNutrient.sugars, product.sugars100g),
      ('Fat', LimitedNutrient.fat, product.fat100g),
      ('Sat fat', LimitedNutrient.satFat, product.satFat100g),
      ('Salt', LimitedNutrient.salt, product.salt100g),
    ];
    return Row(
      children: [
        for (final (i, (label, nutrient, grams)) in items.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _LightTile(
              label: label,
              grams: grams,
              light: trafficLight(nutrient, grams),
            ),
          ),
        ],
      ],
    );
  }
}

class _LightTile extends StatelessWidget {
  const _LightTile({
    required this.label,
    required this.grams,
    required this.light,
  });

  final String label;
  final double? grams;
  final TrafficLight? light;

  @override
  Widget build(BuildContext context) {
    final (color, level) = switch (light) {
      TrafficLight.low => (AppColors.safe, 'Low'),
      TrafficLight.medium => (AppColors.warning, 'Medium'),
      TrafficLight.high => (AppColors.danger, 'High'),
      null => (Colors.grey, 'Unknown'),
    };

    return Semantics(
      label: '$label: $level, ${formatGrams(grams)} per 100 grams',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(formatGrams(grams)),
            const SizedBox(height: 4),
            Text(
              level,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: light == null ? AppColors.text : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NutritionTable extends StatelessWidget {
  const _NutritionTable({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final pack = p.packSizeG;
    double? perPack(double? per100) =>
        per100 == null || pack == null ? null : per100 * pack / 100;

    final rows = <(String, double?, bool)>[
      ('Energy', p.energyKcal100g, true),
      ('Fat', p.fat100g, false),
      ('  of which saturates', p.satFat100g, false),
      ('Carbohydrate', p.carbs100g, false),
      ('  of which sugars', p.sugars100g, false),
      ('Fibre', p.fiber100g, false),
      ('Protein', p.protein100g, false),
      ('Salt', p.salt100g, false),
    ];
    String fmt(double? v, bool kcal) => kcal ? formatKcal(v) : formatGrams(v);

    TableRow row(List<String> cells, {bool header = false}) => TableRow(
      decoration: header
          ? const BoxDecoration(color: AppColors.lightTeal)
          : null,
      children: [
        for (final (i, c) in cells.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            child: Text(
              c,
              textAlign: i == 0 ? TextAlign.start : TextAlign.end,
              style: header
                  ? const TextStyle(fontWeight: FontWeight.bold)
                  : null,
            ),
          ),
      ],
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Table(
        columnWidths: const {0: FlexColumnWidth(2)},
        border: const TableBorder(
          horizontalInside: BorderSide(color: AppColors.lightTeal),
        ),
        children: [
          row([
            '',
            'Per 100 g',
            if (pack != null) 'Per pack (${formatGrams(pack)})',
          ], header: true),
          for (final (label, per100, kcal) in rows)
            row([
              label,
              fmt(per100, kcal),
              if (pack != null) fmt(perPack(per100), kcal),
            ]),
        ],
      ),
    );
  }
}
