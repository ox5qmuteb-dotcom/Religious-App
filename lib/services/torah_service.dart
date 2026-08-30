import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/religious_text.dart';

class TorahService {
  static const String baseUrl = 'https://www.sefaria.org/api/texts';

  // Get Torah books list
  Future<List<String>> getBooks() async {
    try {
      const List<String> torahBooks = [
        'Genesis',
        'Exodus',
        'Leviticus',
        'Numbers',
        'Deuteronomy',
      ];
      return torahBooks;
    } catch (e) {
      rethrow;
    }
  }

  // Get a specific verse from Torah
  Future<TorahVerse> getVerse(String book, int chapter, int verse) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$book.$chapter.$verse'),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        
        return TorahVerse(
          id: verse,
          book: book,
          chapter: chapter,
          verse: verse,
          text: jsonData['he'] ?? jsonData['text'] ?? '',
          translation: jsonData['en'],
        );
      } else {
        throw Exception('Failed to load verse');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Search in Torah
  Future<List<TorahVerse>> search(String query) async {
    try {
      // Using Sefaria API for search
      final response = await http.get(
        Uri.parse('https://www.sefaria.org/api/search?q=$query&type=text'),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        List<dynamic> results = jsonData['results'] ?? [];
        
        return results.map((result) => TorahVerse(
          id: result['relevance'] ?? 0,
          book: result['book'],
          chapter: 1,
          verse: 1,
          text: result['text'] ?? '',
        )).toList();
      } else {
        throw Exception('Failed to search Torah');
      }
    } catch (e) {
      rethrow;
    }
  }
}
