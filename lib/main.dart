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
        fontFamily: 'Arial',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE53935),
        ),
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
  final IconData icon;

  const MenuItem({
    required this.nama,
    required this.kategori,
    required this.deskripsi,
    required this.harga,
    required this.icon,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

/*
Komponen yang digunakan dalam aplikasi:
- Scaffold
- AppBar
- Body
- FloatingActionButton
- Container
- Padding
- Margin
- BoxDecoration
- Row
- Column
- mainAxisAlignment
- crossAxisAlignment
- Expanded
- SingleChildScrollView
- ListView
- shared_preferences untuk menyimpan riwayat pesanan
*/

class _HomePageState extends State<HomePage> {
  int halamanAktif = 0;
  String kategoriAktif = 'Semua';
  String kataKunci = '';

  final Map<int, int> keranjang = {};
  List<String> riwayatPesanan = [];

  final List<String> kategori = [
    'Semua',
    'Bakso',
    'Mie',
    'Minuman',
    'Paket',
  ];

  final List<MenuItem> menu = const [
    MenuItem(
      nama: 'Bakso Urat Spesial',
      kategori: 'Bakso',
      deskripsi: 'Bakso urat besar dengan kuah sapi gurih dan segar.',
      harga: 18000,
      icon: Icons.ramen_dining,
    ),
    MenuItem(
      nama: 'Bakso Telur Jumbo',
      kategori: 'Bakso',
      deskripsi: 'Bakso isi telur dengan mie, tahu, dan sayuran.',
      harga: 20000,
      icon: Icons.egg_alt,
    ),
    MenuItem(
      nama: 'Mie Ayam Bakso',
      kategori: 'Mie',
      deskripsi: 'Mie ayam gurih dengan tambahan bakso pilihan.',
      harga: 17000,
      icon: Icons.restaurant,
    ),
    MenuItem(
      nama: 'Paket Bakso Komplit',
      kategori: 'Paket',
      deskripsi: 'Bakso, mie, tahu, pangsit, dan es teh manis.',
      harga: 25000,
      icon: Icons.lunch_dining,
    ),
    MenuItem(
      nama: 'Es Teh Manis',
      kategori: 'Minuman',
      deskripsi: 'Minuman segar pendamping makanan favorit.',
      harga: 5000,
      icon: Icons.local_drink,
    ),
    MenuItem(
      nama: 'Es Jeruk Segar',
      kategori: 'Minuman',
      deskripsi: 'Jeruk segar dingin dengan rasa manis alami.',
      harga: 7000,
      icon: Icons.local_bar,
    ),
  ];

  @override
  void initState() {
    super.initState();
    muatRiwayat();
  }

  Future<void> muatRiwayat() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      riwayatPesanan = prefs.getStringList('riwayat_pesanan') ?? [];
    });
  }

  Future<void> simpanRiwayat(String data) async {
    final prefs = await SharedPreferences.getInstance();
    riwayatPesanan.insert(0, data);
    await prefs.setStringList('riwayat_pesanan', riwayatPesanan);
    setState(() {});
  }

  List<MenuItem> get menuTampil {
    return menu.where((item) {
      final sesuaiKategori =
          kategoriAktif == 'Semua' || item.kategori == kategoriAktif;
      final sesuaiPencarian =
          item.nama.toLowerCase().contains(kataKunci.toLowerCase()) ||
              item.deskripsi.toLowerCase().contains(kataKunci.toLowerCase());

      return sesuaiKategori && sesuaiPencarian;
    }).toList();
  }

  int get jumlahItem {
    int total = 0;
    keranjang.forEach((key, value) {
      total += value;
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

  void tambahKeKeranjang(int index) {
    setState(() {
      keranjang[index] = (keranjang[index] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${menu[index].nama} ditambahkan ke keranjang'),
        backgroundColor: const Color(0xFFE53935),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void kurangiPesanan(int index) {
    setState(() {
      if ((keranjang[index] ?? 0) > 1) {
        keranjang[index] = keranjang[index]! - 1;
      } else {
        keranjang.remove(index);
      }
    });
  }

  void kosongkanKeranjang() {
    setState(() {
      keranjang.clear();
    });
  }

  Future<void> checkout() async {
    if (keranjang.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keranjang masih kosong'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final waktu = DateTime.now();
    final data =
        '${waktu.day}/${waktu.month}/${waktu.year} - $jumlahItem item - Total ${rupiah(totalHarga)}';

    await simpanRiwayat(data);

    setState(() {
      keranjang.clear();
      halamanAktif = 3;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pembayaran berhasil. Pesanan masuk ke riwayat.'),
        backgroundColor: Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> hapusRiwayat() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('riwayat_pesanan');
    setState(() {
      riwayatPesanan.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
        toolbarHeight: 74,
        title: const Text(
          'Restoran Serlia Turu Allo',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 22,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Row(
              children: [
                const Icon(Icons.shopping_cart, color: Colors.white, size: 30),
                const SizedBox(width: 7),
                Text(
                  '$jumlahItem',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
      body: IndexedStack(
        index: halamanAktif,
        children: [
          halamanMenu(),
          halamanKeranjang(),
          halamanBayar(),
          halamanRiwayat(),
        ],
      ),
      floatingActionButton: halamanAktif == 1 && keranjang.isNotEmpty
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFFE53935),
              onPressed: kosongkanKeranjang,
              icon: const Icon(Icons.delete, color: Colors.white),
              label: const Text(
                'Kosongkan',
                style: TextStyle(color: Colors.white),
              ),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: halamanAktif,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFE53935),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            halamanAktif = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.payment),
            label: 'Bayar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }

  Widget halamanMenu() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          headerRestoran(),
          kotakPencarian(),
          promoCard(),
          kategoriMenu(),
          judulMenu(),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: menuTampil.length,
            itemBuilder: (context, index) {
              final item = menuTampil[index];
              final indexAsli = menu.indexOf(item);
              return kartuMenu(item, indexAsli);
            },
          ),
          const SizedBox(height: 110),
        ],
      ),
    );
  }

  Widget headerRestoran() {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFE53935),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withOpacity(0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.restaurant,
              color: Colors.white,
              size: 38,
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
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Bakso hangat, enak, dan terjangkau',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget kotakPencarian() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: TextField(
          onChanged: (value) {
            setState(() {
              kataKunci = value;
            });
          },
          decoration: const InputDecoration(
            icon: Icon(Icons.search, color: Colors.grey),
            hintText: 'Cari menu favoritmu...',
            border: InputBorder.none,
            suffixIcon: Icon(Icons.tune, color: Color(0xFFE53935)),
          ),
        ),
      ),
    );
  }

  Widget promoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 22),
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE53935),
            Color(0xFFFF7043),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.20),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Promo Hari Ini',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                SizedBox(height: 12),
                Text(
                  'Paket Bakso Komplit\nMulai Rp25.000',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Gratis es teh untuk pembelian paket.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.20),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.ramen_dining,
              color: Colors.white,
              size: 54,
            ),
          ),
        ],
      ),
    );
  }

  Widget kategoriMenu() {
    return Container(
      margin: const EdgeInsets.only(top: 22),
      height: 54,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        itemCount: kategori.length,
        itemBuilder: (context, index) {
          final item = kategori[index];
          final aktif = item == kategoriAktif;

          return GestureDetector(
            onTap: () {
              setState(() {
                kategoriAktif = item;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 23),
              decoration: BoxDecoration(
                color: aktif ? const Color(0xFFE53935) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  item,
                  style: TextStyle(
                    color: aktif ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget judulMenu() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Menu Terlaris',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            '${menuTampil.length} menu',
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget kartuMenu(MenuItem item, int indexAsli) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              item.icon,
              color: const Color(0xFFE53935),
              size: 46,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.deskripsi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  rupiah(item.harga),
                  style: const TextStyle(
                    color: Color(0xFFE53935),
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => tambahKeKeranjang(indexAsli),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              fixedSize: const Size(50, 50),
            ),
            icon: const Icon(Icons.add, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }

  Widget halamanKeranjang() {
    if (keranjang.isEmpty) {
      return halamanKosong(
        icon: Icons.shopping_bag,
        judul: 'Keranjang Kosong',
        isi: 'Silakan pilih menu terlebih dahulu.',
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: keranjang.entries.map((entry) {
              final index = entry.key;
              final jumlah = entry.value;
              final item = menu[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Icon(item.icon, color: const Color(0xFFE53935), size: 38),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${rupiah(item.harga)} x $jumlah',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => kurangiPesanan(index),
                      icon: const Icon(Icons.remove_circle),
                      color: Colors.grey,
                    ),
                    Text(
                      '$jumlah',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      onPressed: () => tambahKeKeranjang(index),
                      icon: const Icon(Icons.add_circle),
                      color: const Color(0xFFE53935),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        ringkasanBawah(
          tombol: 'Lanjut Bayar',
          onTap: () {
            setState(() {
              halamanAktif = 2;
            });
          },
        ),
      ],
    );
  }

  Widget halamanBayar() {
    if (keranjang.isEmpty) {
      return halamanKosong(
        icon: Icons.payment,
        judul: 'Belum Ada Pembayaran',
        isi: 'Tambahkan menu ke keranjang sebelum melakukan pembayaran.',
      );
    }

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.receipt_long,
                        size: 70,
                        color: Color(0xFFE53935),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Detail Pembayaran',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '$jumlahItem item pesanan',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        rupiah(totalHarga),
                        style: const TextStyle(
                          fontSize: 32,
                          color: Color(0xFFE53935),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ringkasanBawah(
          tombol: 'Bayar Sekarang',
          onTap: checkout,
        ),
      ],
    );
  }

  Widget halamanRiwayat() {
    if (riwayatPesanan.isEmpty) {
      return halamanKosong(
        icon: Icons.receipt_long,
        judul: 'Riwayat Kosong',
        isi: 'Riwayat pesanan akan muncul setelah checkout.',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Riwayat Pesanan',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              TextButton.icon(
                onPressed: hapusRiwayat,
                icon: const Icon(Icons.delete, color: Color(0xFFE53935)),
                label: const Text(
                  'Hapus',
                  style: TextStyle(color: Color(0xFFE53935)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(22),
            itemCount: riwayatPesanan.length,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF2E7D32),
                      size: 34,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        riwayatPesanan[index],
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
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

  Widget ringkasanBawah({
    required String tombol,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$jumlahItem item dipilih',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  rupiah(totalHarga),
                  style: const TextStyle(
                    fontSize: 24,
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: Text(
              tombol,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget halamanKosong({
    required IconData icon,
    required String judul,
    required String isi,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 76,
                color: const Color(0xFFE53935),
              ),
              const SizedBox(height: 18),
              Text(
                judul,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isi,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}