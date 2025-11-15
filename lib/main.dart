import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// d. Fungsi _tombolBaca (di luar class State)
Container _tombolBaca() {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
    decoration: BoxDecoration(
        color: Colors.orange, borderRadius: BorderRadius.circular(15)),
    child: const Text(
      'Baca Info',
      style: TextStyle(color: Colors.white),
    ),
  );
}

// e. Fungsi _listItem (di luar class State)
Container _listItem(String url, String judul, String genre, String rilis) {
  return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF272b30), // Warna kartu yang lebih gelap
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              url,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                judul,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(genre, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 2),
                    Text(rilis, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
                _tombolBaca()
              ])
            ]),
          ),
        ],
      ));
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Daftar Game',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1a1a1d),
      ),
      home: const MyHomePage(title: 'Daftar Game Gratis'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Variabel untuk menyimpan data game
  List dataGame = [];

  @override
  void initState() {
    super.initState();
    _ambilData(); // Panggil method untuk mengambil data saat widget dibuat
  }

  // c. Sesuaikan fungsi _ambilData dengan API FreeToGame
  Future _ambilData() async {
    try {
      final response = await http.get(
        Uri.parse('https://www.freetogame.com/api/games'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          // Simpan hanya 20 data pertama dari API ke List
          dataGame = data.take(20).toList();
        });
      } else {
        throw Exception('Gagal memuat data dari FreeToGame API');
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFF1a1a1d),
        elevation: 0,
      ),
      // Tampilkan indikator loading jika data belum siap, jika sudah tampilkan list
      body: dataGame.isEmpty
          ? const Center(child: CircularProgressIndicator())
      // f. Gunakan ListView.builder untuk menyajikan data
          : ListView.builder(
        itemCount: dataGame.length,
        itemBuilder: (context, index) {
          return _listItem(
            dataGame[index]['thumbnail'] ??
                'https://via.placeholder.com/150',
            dataGame[index]['title'] ?? 'Tidak ada judul',
            dataGame[index]['genre'] ?? 'Tidak ada genre',
            dataGame[index]['release_date'] ?? 'Tidak ada tanggal',
          );
        },
      ),
    );
  }
}