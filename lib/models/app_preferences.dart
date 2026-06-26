enum FoodMode { all, veg, nonVeg }

enum AppLanguage {
  english('English', 'English', 'EN'),
  hindi('Hindi', 'हिंदी', 'हि'),
  punjabi('Punjabi', 'ਪੰਜਾਬੀ', 'ਪੰ'),
  bengali('Bengali', 'বাংলা', 'বা'),
  telugu('Telugu', 'తెలుగు', 'తె'),
  tamil('Tamil', 'தமிழ்', 'த');

  const AppLanguage(this.englishName, this.nativeName, this.shortCode);

  final String englishName;
  final String nativeName;
  final String shortCode;
}
