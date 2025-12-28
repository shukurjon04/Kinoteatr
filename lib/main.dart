import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // JSON o'qish uchun

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Teatr Repertuari',
      theme: ThemeData(
        // Teatr uchun jiddiyroq rang tanladik
        primarySwatch: Colors.brown,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const RepertoireListPage(),
    );
  }
}

// --- 1. MODEL (Sizning YANGI JSON faylingizga moslandi) ---

class Performance {
  final String day;
  final String theaterName;
  final String time;
  final String playName;
  final String author;
  final String director;

  Performance({
    required this.day,
    required this.theaterName,
    required this.time,
    required this.playName,
    required this.author,
    required this.director,
  });

  // JSON dagi kalit so'zlarni (kun, Teatrnomi, Spektakl...) o'qiymiz
  factory Performance.fromJson(Map<String, dynamic> json) {
    return Performance(
      day: json['kun'] ?? '',
      theaterName: json['Teatrnomi'] ?? 'Noma\'lum teatr',
      time: json['Vaqti'] ?? '',
      playName: json['Spektakl'] ?? 'Nomsiz spektakl',
      author: json['Muallif'] ?? 'Muallif ko\'rsatilmagan',
      director: json['Rejissior'] ?? 'Rejissyor ko\'rsatilmagan',
    );
  }
}

// --- 2. ASOSIY SAHIFA ---

class RepertoireListPage extends StatefulWidget {
  const RepertoireListPage({super.key});

  @override
  State<RepertoireListPage> createState() => _RepertoireListPageState();
}

class _RepertoireListPageState extends State<RepertoireListPage> {

  // JSON faylni o'qish funksiyasi
  Future<List<Performance>> loadJsonData() async {
    // DIQQAT: Fayl nomini o'zgartirgan bo'lsangiz, shu yerni to'g'rilang!
    // Men "repertuar.json" deb o'zgartirishingizni tavsiya qilgandim.
    final String response = await rootBundle.loadString('assets/repertuar.json');

    final List<dynamic> data = json.decode(response);
    return data.map((json) => Performance.fromJson(json)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Teatrlar Repertuari", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.brown,
        centerTitle: true,
      ),
      body: FutureBuilder<List<Performance>>(
        future: loadJsonData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                    "Xatolik: Fayl nomi noto'g'ri yoki 'assets' papkasida yo'q.\n\n${snapshot.error}",
                    style: const TextStyle(color: Colors.red), textAlign: TextAlign.center
                ),
              ),
            );
          } else if (snapshot.hasData) {
            final performances = snapshot.data!;
            if (performances.isEmpty) return const Center(child: Text("Repertuar bo'sh"));

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: performances.length,
              itemBuilder: (context, index) {
                final item = performances[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: InkWell(
                    onTap: () {
                      // Bosganda batafsil ma'lumot chiqaramiz (Dialog oynasida)
                      _showDetailDialog(context, item);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          // Sana qismi (Chap tomonda)
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.brown.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.brown.shade200),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                    item.day,
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown.shade800)
                                ),
                                const Text("KUN", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 15),
                          // Asosiy ma'lumotlar
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.playName,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    const Icon(Icons.access_time, size: 14, color: Colors.green),
                                    const SizedBox(width: 4),
                                    Text(item.time, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        item.theaterName,
                                        style: TextStyle(color: Colors.grey[700], fontSize: 13),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  // Bosganda chiqadigan oyna (Dialog)
  void _showDetailDialog(BuildContext context, Performance item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item.playName, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(),
            _buildDialogRow("Teatr:", item.theaterName),
            _buildDialogRow("Vaqti:", "${item.day}-kun, soat ${item.time}"),
            _buildDialogRow("Muallif:", item.author),
            _buildDialogRow("Rejissyor:", item.director),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("Yopish"),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label ", style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}