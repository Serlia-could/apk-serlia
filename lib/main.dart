import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const RestoranSerliaApp());
}

class RestoranSerliaApp extends StatelessWidget {
  const RestoranSerliaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Restoran Serlia Turu Allo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE53935)),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

class MenuItem {
  final String nama;
  final String kategori;
  final String deskripsi;
  final int harga;
  final String gambar;

  const MenuItem({
    required this.nama,
    required this.kategori,
    required this.deskripsi,
    required this.harga,
    required this.gambar,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int halamanAktif = 0;
  String kategoriAktif = 'Semua';
  String kataKunci = '';
  String metodeBayar = 'Tunai';
  bool sedangCheckout = false;

  final TextEditingController catatanController = TextEditingController();
  final TextEditingController cariController = TextEditingController();

  final Map<int, int> keranjang = {};
  List<String> riwayatPesanan = [];

  final List<String> kategori = ['Semua', 'Bakso', 'Mie', 'Minuman', 'Paket'];
  final List<String> metodePembayaran = ['Tunai', 'QRIS', 'Transfer'];

  final List<MenuItem> menu = const [
    MenuItem(
      nama: 'Bakso Urat Spesial',
      kategori: 'Bakso',
      deskripsi: 'Bakso urat besar dengan kuah sapi gurih, mie, dan sayuran.',
      harga: 18000,
      gambar: 'assets/images/bakso_urat.jpeg',
    ),
    MenuItem(
      nama: 'Bakso Telur Jumbo',
      kategori: 'Bakso',
      deskripsi: 'Bakso isi telur dengan mie, tahu, dan kuah kaldu sapi.',
      harga: 20000,
      gambar: 'assets/images/bakso_telur.jpeg',
    ),
    MenuItem(
      nama: 'Mie Ayam Bakso',
      kategori: 'Mie',
      deskripsi: 'Mie ayam gurih dengan topping ayam, sawi, dan bakso.',
      harga: 17000,
      gambar: 'assets/images/mie_ayam.jpeg',
    ),
    MenuItem(
      nama: 'Paket Bakso Komplit',
      kategori: 'Paket',
      deskripsi: 'Bakso, mie, tahu, pangsit, dan es teh manis.',
      harga: 25000,
      gambar: 'assets/images/paket_bakso.jpeg',
    ),
    MenuItem(
      nama: 'Es Teh Manis',
      kategori: 'Minuman',
      deskripsi: 'Minuman teh manis dingin yang cocok untuk pendamping makanan.',
      harga: 5000,
      gambar: 'assets/images/es_teh.jpeg',
    ),
    MenuItem(
      nama: 'Es Jeruk Segar',
      kategori: 'Minuman',
      deskripsi: 'Jeruk segar dingin dengan rasa manis dan sedikit asam.',
      harga: 7000,
      gambar: 'assets/images/es_jeruk.jpeg',
    ),
  ];

  @override
  void initState() {
    super.initState();
    muatDataTersimpan();
  }

  @override
  void dispose() {
    catatanController.dispose();
    cariController.dispose();
    super.dispose();
  }

  Future<void> muatDataTersimpan() async {
    final prefs = await SharedPreferences.getInstance();
    final riwayat = prefs.getStringList('riwayat_pesanan') ?? [];
    final keranjangJson = prefs.getString('keranjang_items');

    final Map<int, int> keranjangTersimpan = {};

    if (keranjangJson != null) {
      try {
        final data = jsonDecode(keranjangJson);

        if (data is Map) {
          data.forEach((key, value) {
            final index = int.tryParse(key.toString());
            final jumlah = value is num ? value.toInt() : 0;

            if (index != null &&
                index >= 0 &&
                index < menu.length &&
                jumlah > 0) {
              keranjangTersimpan[index] = jumlah;
            }
          });
        }
      } catch (_) {
        await prefs.remove('keranjang_items');
      }
    }

    if (!mounted) return;

    setState(() {
      riwayatPesanan = riwayat;
      keranjang
        ..clear()
        ..addAll(keranjangTersimpan);
    });
  }

  Future<void> simpanKeranjang() async {
    final prefs = await SharedPreferences.getInstance();
    final data = keranjang.map((key, value) {
      return MapEntry(key.toString(), value);
    });

    await prefs.setString('keranjang_items', jsonEncode(data));
  }

  Future<void> simpanRiwayat(String data) async {
    final prefs = await SharedPreferences.getInstance();

    riwayatPesanan.insert(0, data);

    await prefs.setStringList('riwayat_pesanan', riwayatPesanan);

    if (!mounted) return;
    setState(() {});
  }

  List<int> get indeksMenuTampil {
    return List.generate(menu.length, (index) => index).where((index) {
      final item = menu[index];

      final sesuaiKategori =
          kategoriAktif == 'Semua' || item.kategori == kategoriAktif;

      final sesuaiCari =
          item.nama.toLowerCase().contains(kataKunci.toLowerCase()) ||
              item.deskripsi.toLowerCase().contains(kataKunci.toLowerCase());

      return sesuaiKategori && sesuaiCari;
    }).toList();
  }

  int get jumlahItem {
    int total = 0;

    keranjang.forEach((_, jumlah) {
      total += jumlah;
    });

    return total;
  }

  int get totalHarga {
    int total = 0;

    keranjang.forEach((index, jumlah) {
      total += menu[index].harga * jumlah;
    });

    return total;
  }

  String rupiah(int angka) {
    return 'Rp${angka.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        )}';
  }

  String formatWaktu(DateTime waktu) {
    final tanggal = waktu.day.toString().padLeft(2, '0');
    final bulan = waktu.month.toString().padLeft(2, '0');
    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');

    return '$tanggal/$bulan/${waktu.year} $jam:$menit';
  }

  void tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void tambahKeKeranjang(int index) {
    setState(() {
      keranjang[index] = (keranjang[index] ?? 0) + 1;
    });

    simpanKeranjang();

    tampilkanPesan('${menu[index].nama} ditambahkan ke keranjang');
  }

  void kurangiPesanan(int index) {
    if (!keranjang.containsKey(index)) return;

    setState(() {
      if (keranjang[index]! > 1) {
        keranjang[index] = keranjang[index]! - 1;
      } else {
        keranjang.remove(index);
      }
    });

    simpanKeranjang();
  }

  void hapusItemKeranjang(int index) {
    if (!keranjang.containsKey(index)) return;

    final nama = menu[index].nama;

    setState(() {
      keranjang.remove(index);
    });

    simpanKeranjang();

    tampilkanPesan('$nama dihapus dari keranjang');
  }

  Future<bool> tampilkanKonfirmasi({
    required String judul,
    required String isi,
    String teksYa = 'Ya',
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text(judul),
              content: Text(isi),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(teksYa),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  Future<void> kosongkanKeranjang() async {
    if (keranjang.isEmpty) return;

    final setuju = await tampilkanKonfirmasi(
      judul: 'Kosongkan Keranjang?',
      isi: 'Semua pesanan yang ada di keranjang akan dihapus.',
      teksYa: 'Kosongkan',
    );

    if (!setuju) return;

    setState(() {
      keranjang.clear();
    });

    await simpanKeranjang();

    tampilkanPesan('Keranjang berhasil dikosongkan');
  }

  Future<void> checkout() async {
    if (keranjang.isEmpty || sedangCheckout) return;

    final setuju = await tampilkanKonfirmasi(
      judul: 'Konfirmasi Pembayaran',
      isi:
          'Bayar pesanan sebesar ${rupiah(totalHarga)} menggunakan metode $metodeBayar?',
      teksYa: 'Bayar',
    );

    if (!setuju) return;

    setState(() {
      sedangCheckout = true;
    });

    await Future.delayed(const Duration(milliseconds: 450));

    final waktu = DateTime.now();

    final detailItem = keranjang.entries.map((entry) {
      final item = menu[entry.key];
      final jumlah = entry.value;
      final subtotal = item.harga * jumlah;

      return '- ${item.nama} x$jumlah = ${rupiah(subtotal)}';
    }).join('\n');

    final catatan = catatanController.text.trim().isEmpty
        ? 'Tidak ada catatan'
        : catatanController.text.trim();

    final data = '${formatWaktu(waktu)}\n'
        '$jumlahItem item | Total ${rupiah(totalHarga)} | $metodeBayar\n'
        '$detailItem\n'
        'Catatan: $catatan';

    await simpanRiwayat(data);

    keranjang.clear();

    await simpanKeranjang();

    if (!mounted) return;

    setState(() {
      sedangCheckout = false;
      halamanAktif = 3;
      metodeBayar = 'Tunai';
      catatanController.clear();
    });

    tampilkanPesan('Pembayaran berhasil. Pesanan masuk ke riwayat.');
  }

  Future<void> hapusRiwayat() async {
    if (riwayatPesanan.isEmpty) return;

    final setuju = await tampilkanKonfirmasi(
      judul: 'Hapus Riwayat?',
      isi: 'Semua riwayat pesanan akan dihapus permanen dari perangkat ini.',
      teksYa: 'Hapus',
    );

    if (!setuju) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('riwayat_pesanan');

    if (!mounted) return;

    setState(() {
      riwayatPesanan.clear();
    });

    tampilkanPesan('Riwayat pesanan berhasil dihapus');
  }

  void bukaDetailMenu(MenuItem item, int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(context).viewInsets.bottom + 22,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 46,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: gambarMenu(item, height: 190),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.nama,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      item.kategori,
                      style: const TextStyle(
                        color: Color(0xFFE53935),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.deskripsi,
                style: const TextStyle(
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                rupiah(item.harga),
                style: const TextStyle(
                  fontSize: 22,
                  color: Color(0xFFE53935),
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          halamanAktif = 1;
                        });
                      },
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: const Text('Keranjang'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        tambahKeKeranjang(index);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Tambah'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final halaman = [
      halamanMenu(),
      halamanKeranjang(),
      halamanBayar(),
      halamanRiwayat(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
        centerTitle: false,
        title: const Text(
          'Restoran Serlia Turu Allo',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Kosongkan keranjang',
            onPressed: keranjang.isEmpty ? null : kosongkanKeranjang,
            icon: const Icon(Icons.delete_sweep_outlined),
            color: Colors.white,
            disabledColor: Colors.white38,
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Buka keranjang',
                onPressed: () {
                  setState(() {
                    halamanAktif = 1;
                  });
                },
                icon: const Icon(Icons.shopping_cart_outlined),
                color: Colors.white,
              ),
              if (jumlahItem > 0)
                Positioned(
                  right: 6,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$jumlahItem',
                      style: const TextStyle(
                        color: Color(0xFFE53935),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          watermark(),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final slide = Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(animation);

              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: slide,
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey<int>(halamanAktif),
              child: halaman[halamanAktif],
            ),
          ),
        ],
      ),
      floatingActionButton: halamanAktif == 0 && jumlahItem > 0
          ? FloatingActionButton.extended(
              onPressed: () {
                setState(() {
                  halamanAktif = 1;
                });
              },
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.shopping_bag),
              label: Text('$jumlahItem item'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: halamanAktif,
        indicatorColor: const Color(0xFFFFCDD2),
        onDestinationSelected: (index) {
          setState(() {
            halamanAktif = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag),
            label: 'Keranjang',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'Bayar',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }

  Widget watermark() {
    return IgnorePointer(
      child: Stack(
        children: [
          Center(
            child: Opacity(
              opacity: 0.055,
              child: Transform.rotate(
                angle: -0.35,
                child: const FittedBox(
                  child: Text(
                    'RESTORAN SERLIA',
                    style: TextStyle(
                      fontSize: 68,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Opacity(
              opacity: 0.35,
              child: Text(
                '© Restoran Serlia Turu Allo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget halamanMenu() {
    final daftarIndex = indeksMenuTampil;
    final lebar = MediaQuery.of(context).size.width;
    final jumlahKolom = lebar >= 700 ? 3 : 2;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        headerRestoran(),
        kotakPencarian(),
        kategoriMenu(),
        ringkasanCepat(),
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 14, 22, 10),
          child: Text(
            'Menu Terlaris',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        if (daftarIndex.isEmpty)
          halamanKosong(
            ikon: Icons.search_off,
            teks: 'Menu tidak ditemukan',
            subteks: 'Coba gunakan kata kunci atau kategori lain.',
            teksTombol: 'Reset Pencarian',
            onTap: () {
              cariController.clear();
              setState(() {
                kategoriAktif = 'Semua';
                kataKunci = '';
              });
            },
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: daftarIndex.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: jumlahKolom,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.67,
            ),
            itemBuilder: (context, index) {
              final indexAsli = daftarIndex[index];
              return kartuMenu(menu[indexAsli], indexAsli, index);
            },
          ),
        const SizedBox(height: 110),
      ],
    );
  }

  Widget headerRestoran() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0).toDouble(),
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(18),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFE53935),
              Color(0xFFFF7043),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(35),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(
                Icons.restaurant,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Restoran Serlia Turu Allo',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Pesan bakso, mie, minuman, dan paket komplit.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget kotakPencarian() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: TextField(
        controller: cariController,
        onChanged: (value) {
          setState(() {
            kataKunci = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Cari menu...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: kataKunci.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    cariController.clear();
                    setState(() {
                      kataKunci = '';
                    });
                  },
                  icon: const Icon(Icons.close),
                ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget kategoriMenu() {
    return SizedBox(
      height: 76,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        itemCount: kategori.length,
        itemBuilder: (context, index) {
          final item = kategori[index];
          final aktif = item == kategoriAktif;

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: aktif ? const Color(0xFFE53935) : Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: aktif
                    ? [
                        BoxShadow(
                          color: const Color(0xFFE53935).withAlpha(55),
                          blurRadius: 14,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () {
                    setState(() {
                      kategoriAktif = item;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Center(
                      child: Text(
                        item,
                        style: TextStyle(
                          color: aktif ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget ringkasanCepat() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Expanded(
            child: kartuInfo(
              'Item',
              '$jumlahItem',
              Icons.shopping_basket_outlined,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: kartuInfo(
              'Total',
              rupiah(totalHarga),
              Icons.payments_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget kartuInfo(String label, String nilai, IconData ikon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withAlpha(10)),
      ),
      child: Row(
        children: [
          Icon(
            ikon,
            color: const Color(0xFFE53935),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                Text(
                  nilai,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget kartuMenu(MenuItem item, int indexAsli, int urutanAnimasi) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(
        milliseconds: 350 + (urutanAnimasi * 45).clamp(0, 250).toInt(),
      ),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0).toDouble(),
          child: Transform.scale(
            scale: 0.92 + (0.08 * value),
            child: child,
          ),
        );
      },
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        elevation: 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => bukaDetailMenu(item, indexAsli),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    children: [
                      gambarMenu(item, height: 110),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(120),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            item.kategori,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.deskripsi,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  rupiah(item.harga),
                  style: const TextStyle(
                    color: Color(0xFFE53935),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => tambahKeKeranjang(indexAsli),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(
                      Icons.add,
                      size: 18,
                    ),
                    label: const Text('Tambah'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget halamanKeranjang() {
    if (keranjang.isEmpty) {
      return halamanKosong(
        ikon: Icons.shopping_bag_outlined,
        teks: 'Keranjang Kosong',
        subteks: 'Tambahkan menu terlebih dahulu sebelum melakukan pembayaran.',
        teksTombol: 'Lihat Menu',
        onTap: () {
          setState(() {
            halamanAktif = 0;
          });
        },
      );
    }

    final entries = keranjang.entries.toList();

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final item = menu[entry.key];
              final jumlah = entry.value;

              return Dismissible(
                key: ValueKey('keranjang_${entry.key}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.only(right: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                ),
                onDismissed: (_) => hapusItemKeranjang(entry.key),
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: gambarMenu(
                            item,
                            width: 64,
                            height: 64,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text('${rupiah(item.harga)} x $jumlah'),
                              Text(
                                'Subtotal: ${rupiah(item.harga * jumlah)}',
                                style: const TextStyle(
                                  color: Color(0xFFE53935),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => kurangiPesanan(entry.key),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text(
                              '$jumlah',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              onPressed: () => tambahKeKeranjang(entry.key),
                              icon: const Icon(
                                Icons.add_circle,
                                color: Color(0xFFE53935),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          tooltip: 'Hapus item',
                          onPressed: () => hapusItemKeranjang(entry.key),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        ringkasanBawah('Lanjut Bayar', () {
          setState(() {
            halamanAktif = 2;
          });
        }),
      ],
    );
  }

  Widget halamanBayar() {
    if (keranjang.isEmpty) {
      return halamanKosong(
        ikon: Icons.payments_outlined,
        teks: 'Belum Ada Pembayaran',
        subteks: 'Keranjang masih kosong. Pilih menu terlebih dahulu.',
        teksTombol: 'Pilih Menu',
        onTap: () {
          setState(() {
            halamanAktif = 0;
          });
        },
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ringkasan Pembayaran',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              ...keranjang.entries.map((entry) {
                final item = menu[entry.key];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('${item.nama} x${entry.value}'),
                      ),
                      Text(
                        rupiah(item.harga * entry.value),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Divider(height: 28),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total Bayar',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    rupiah(totalHarga),
                    style: const TextStyle(
                      fontSize: 20,
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Metode Pembayaran',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              ...metodePembayaran.map((metode) {
                return RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  value: metode,
                  groupValue: metodeBayar,
                  activeColor: const Color(0xFFE53935),
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      metodeBayar = value;
                    });
                  },
                  title: Text(metode),
                  subtitle: Text(keteranganMetodeBayar(metode)),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: catatanController,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: 'Catatan Pesanan',
            hintText: 'Contoh: tidak pakai sambal, kuah dipisah...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: sedangCheckout ? null : checkout,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE53935),
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          icon: sedangCheckout
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.check_circle_outline),
          label: Text(
            sedangCheckout
                ? 'Memproses...'
                : 'Bayar Sekarang - ${rupiah(totalHarga)}',
          ),
        ),
        const SizedBox(height: 110),
      ],
    );
  }

  String keteranganMetodeBayar(String metode) {
    switch (metode) {
      case 'QRIS':
        return 'Simulasi pembayaran QRIS untuk pencatatan pesanan.';
      case 'Transfer':
        return 'Simulasi transfer bank untuk pencatatan pesanan.';
      default:
        return 'Bayar langsung di kasir atau saat pesanan diterima.';
    }
  }

  Widget halamanRiwayat() {
    if (riwayatPesanan.isEmpty) {
      return halamanKosong(
        ikon: Icons.receipt_long_outlined,
        teks: 'Riwayat Kosong',
        subteks: 'Pesanan yang sudah dibayar akan muncul di sini.',
        teksTombol: 'Mulai Pesan',
        onTap: () {
          setState(() {
            halamanAktif = 0;
          });
        },
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Riwayat Pesanan',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: hapusRiwayat,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
            itemCount: riwayatPesanan.length,
            itemBuilder: (context, index) {
              final data = riwayatPesanan[index];
              final baris = data.split('\n');
              final judul = baris.isNotEmpty ? baris.first : 'Pesanan';
              final ringkasan = baris.length > 1 ? baris[1] : data;
              final detail = baris.length > 2 ? baris.sublist(2).join('\n') : '';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ExpansionTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F5E9),
                    child: Icon(
                      Icons.check,
                      color: Colors.green,
                    ),
                  ),
                  title: Text(
                    judul,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  subtitle: Text(ringkasan),
                  childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        detail,
                        style: const TextStyle(height: 1.35),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget ringkasanBawah(String tombol, VoidCallback onTap) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(18),
              blurRadius: 18,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$jumlahItem item',
                    style: const TextStyle(
                      color: Colors.black54,
                    ),
                  ),
                  Text(
                    'Total: ${rupiah(totalHarga)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(tombol),
            ),
          ],
        ),
      ),
    );
  }

  Widget halamanKosong({
    required IconData ikon,
    required String teks,
    required String subteks,
    required String teksTombol,
    required VoidCallback onTap,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1.0),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: child,
                );
              },
              child: Icon(
                ikon,
                size: 86,
                color: const Color(0xFFE53935),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              teks,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subteks,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
              ),
              child: Text(teksTombol),
            ),
          ],
        ),
      ),
    );
  }

  Widget gambarMenu(
    MenuItem item, {
    double width = double.infinity,
    double height = 110,
  }) {
    return Image.asset(
      item.gambar,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          color: const Color(0xFFFFEBEE),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.restaurant,
                color: Color(0xFFE53935),
                size: 34,
              ),
              SizedBox(height: 4),
              Text(
                'Gambar belum ada',
                style: TextStyle(fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }
}