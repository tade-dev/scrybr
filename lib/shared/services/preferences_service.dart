import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _corpusFolderKey = "corpus_folder";

  Future<String?> getCorpusFolder() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_corpusFolderKey);
  }

  Future<void> setCorpusFolder(String folderPath) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_corpusFolderKey, folderPath);
  }
}
