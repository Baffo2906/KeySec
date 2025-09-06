import 'package:http/http.dart' as http;
import 'package:dart_rss/dart_rss.dart';

class RssNewsService {
  static Future<List<Article>> fetchCyberNews() async {
    const rssUrl = 'https://www.securityinfo.it/feed/';

    final response = await http.get(Uri.parse(rssUrl));
    if (response.statusCode != 200) {
      throw Exception('Errore nel caricamento delle news: ${response.statusCode}');
    }

    final feed = RssFeed.parse(response.body);

    final articles = feed.items.map((item) {
      return Article(
        title: item.title ?? '',
        description: item.description,
        url: item.link,
      );
    }).toList();

    return articles;
  }
}

class Article {
  final String title;
  final String? description;
  final String? url;

  Article({required this.title, this.description, this.url});
}
