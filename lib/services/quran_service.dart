import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/religious_text.dart';

class QuranService {
  static const String baseUrl = 'https://api.quran.com/api/v4';

  // Get all surahs (chapters)
  Future<List<Map<String, dynamic>>> getSurahs() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/chapters'),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        List<dynamic> chapters = jsonData['chapters'];
        return chapters.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load surahs');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Get verses of a specific surah
  Future<List<QuranVerse>> getVerses(int surahNumber) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/quran/verses/uthmani?chapter_number=$surahNumber'),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        List<dynamic> verses = jsonData['verses'];
        
        return verses.map((verse) => QuranVerse(
          number: verse['verse_number'],
          surah: verse['chapter'],
          ayah: verse['verse_number'],
          text: verse['text_uthmani'] ?? verse['text'],
        )).toList();
      } else {
        throw Exception('Failed to load verses');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Search for verses
  Future<List<QuranVerse>> searchVerses(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/search?q=$query'),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        List<dynamic> results = jsonData['results'] ?? [];
        
        return results.map((result) => QuranVerse(
          number: result['verse_key'],
          surah: int.parse(result['verse_key'].split(':')[0]),
          ayah: int.parse(result['verse_key'].split(':')[1]),
          text: result['text'],
        )).toList();
      } else {
        throw Exception('Failed to search verses');
      }
    } catch (e) {
      rethrow;
    }
  }
}
