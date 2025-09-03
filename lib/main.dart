import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
//import 'package:cloud_firestore/cloud_firestore.dart';
import 'ai_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyDhGcItze7KoUV1N3cPCOA5ufTE1qdONQI",
      authDomain: "book-bari.firebaseapp.com",
      projectId: "book-bari",
      storageBucket: "book-bari.appspot.com",
      messagingSenderId: "919705575576",
      appId: "1:919705575576:web:4eee1818c0c8f79453b0ed",
    ),
  );

  runApp(BanglaBooksApp());
}

class BanglaBooksApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bangla Books',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: BookDetailScreen(),
    );
  }
}

class BookDetailScreen extends StatefulWidget {
  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final Map<String, dynamic> book = {
    'title': 'পরিণীতা ',
    'author': 'শরৎচন্দ্র চট্টোপাধ্যায়',
    'image': 'assets/images/koyla.jpg',
    'rating': 4.5,
    'details': {
      'Publisher': 'Example Publisher',
      'Pages': '320',
      'Language': 'Bangla',
      'ISBN': '978-XXXXXXX',
    },
    'summary':
        'পরিণীতা  শরৎচন্দ্র চট্টোপাধ্যায়ের একটি জনপ্রিয় বাংলা উপন্যাস। এটি সমাজ ও মানুষের মনস্তত্ত্বের গভীর বিশ্লেষণ করে।',
    'reviews': [
      {'user': 'Ananya', 'comment': 'অসাধারণ বই! খুব ভালো লেগেছে।'},
      {
        'user': 'Rahim',
        'comment': 'পাঠের ধরণ ভালো, তবে কিছু অংশ মনোমুগ্ধকর নয়।',
      },
    ],
  };

  final AIService _aiService = AIService();
  final TextEditingController _controller = TextEditingController();

  String _aiResponse = "";
  bool _loading = false;

  void _askAI() async {
    if (_controller.text.isEmpty) return;
    setState(() {
      _loading = true;
      _aiResponse = "";
    });

    try {
      final response = await _aiService.askAI(_controller.text);
      setState(() {
        _aiResponse = response;
      });
    } catch (e) {
      setState(() {
        _aiResponse = "Error: $e";
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> details = book['details'];
    final List<Map<String, dynamic>> reviews = List<Map<String, dynamic>>.from(
      book['reviews'],
    );

    return Scaffold(
      appBar: AppBar(title: Text(book['title']), centerTitle: true),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book Cover
            Center(
              child: Image.asset(
                book['image'],
                width: 150,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: 16),
            Text(
              book['title'],
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              'by ${book['author']}',
              style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber),
                SizedBox(width: 4),
                Text(
                  book['rating'].toString(),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Details
            Text(
              'Details',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Divider(),
            ...details.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  '${entry.key}: ${entry.value}',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
            SizedBox(height: 16),

            // Summary
            Text(
              'Summary',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Divider(),
            Text(book['summary'], style: TextStyle(fontSize: 16, height: 1.5)),
            SizedBox(height: 16),

            // Reviews
            Text(
              'Reviews',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Divider(),
            ...reviews.map(
              (review) => Card(
                margin: EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(child: Text(review['user'][0])),
                  title: Text(review['user']),
                  subtitle: Text(review['comment']),
                ),
              ),
            ),

            SizedBox(height: 24),

            // AI Assistant
            Text(
              'Ask AI about this book',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Divider(),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "e.g. Summarize this book",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loading ? null : _askAI,
              child: _loading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text("Ask AI"),
            ),
            if (_aiResponse.isNotEmpty) ...[
              SizedBox(height: 16),
              Text(
                "AI Response:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(_aiResponse, style: TextStyle(fontSize: 16)),
            ],
          ],
        ),
      ),
    );
  }
}
