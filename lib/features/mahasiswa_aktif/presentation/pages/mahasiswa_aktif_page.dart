import 'package:flutter/material.dart';

class MahasiswaAktifPage extends StatelessWidget {
  const MahasiswaAktifPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mahasiswa Aktif')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Halaman Mahasiswa Aktif',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text(
              'Daftar mahasiswa yang sedang aktif. UI dan fitur dapat dikembangkan lebih lanjut.',
            ),
          ],
        ),
      ),
    );
  }
}
