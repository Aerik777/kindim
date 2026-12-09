/// Enum values stored as text in the database (plans.md §7).
/// Don't rename values once there is user data: the name is what gets stored.
library;

enum ProductSource { off, custom }

enum ProductCategory {
  snacks,
  beverages,
  dairy,
  grains,
  instantFood,
  sweets,
  oilsFats,
  other,
}

/// `expiry` = use by / expiry date; `bestBefore` = best before (plans.md §8.3).
enum ExpiryKind { expiry, bestBefore }

enum ExpirySource { ocr, manual, computed }

enum Sex { male, female, other }

enum ActivityLevel { sedentary, light, moderate, active }

enum HealthCondition { diabetes, hypertension, highCholesterol, heartDisease }
