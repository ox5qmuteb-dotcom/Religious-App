import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/religious_text.dart';

class BibleService {
  static const String baseUrl = 'https://api.api-bible.com/v1';
  static const String apiKey = 'YOUR_API_BIBLE_KEY'; // Add your key here

  // Get all bible books
  Future<List<Map<String, dynamic>>> getBooks() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/bibles/de4e12af7f28f599-02/books'),
        headers: {'api-key': apiKey},
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        List<dynamic> books = jsonData['data'];
        return books.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load books');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Get verses from a specific book and chapter
  Future<List<BibleVerse>> getVerses(String bookId, int chapter) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/bibles/de4e12af7f28f599-02/chapters/$bookId.$chapter/verses',
        ),
        headers: {'api-key': apiKey},
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        List<dynamic> verses = jsonData['data'];
        
        return verses.map((verse) => BibleVerse(
          id: verse['id'],
          book: bookId,
          chapter: chapter,
          verse: int.parse(verse['verseOddsId'].toString()),
          text: verse['content'] ?? '',
          version: 'Bible',
        )).toList();
      } else {
        throw Exception('Failed to load verses');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Search for verses in the Bible
  Future<List<BibleVerse>> searchVerses(String query) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/bibles/de4e12af7f28f599-02/search?query=$query',
        ),
        headers: {'api-key': apiKey},
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        List<dynamic> results = jsonData['data'] ?? [];
        
        return results.map((result) => BibleVerse(
          id: result['id'],
          book: result['bookName'],
          chapter: result['chapter'],
          verse: result['verse'],
          text: result['text'],
          version: 'Bible',
        )).toList();
      } else {
        throw Exception('Failed to search verses');
      }
    } catch (e) {
      rethrow;
    }
  }
}
