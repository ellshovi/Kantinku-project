import 'package:canteen/data/models/menu_model.dart';
import 'package:canteen/data/models/stan_model.dart';
import 'package:canteen/data/repositories/menu_repository.dart';
import 'package:canteen/data/repositories/stan_repository.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

/// Halaman detail menu terlaris — versi lengkap & modern.
///
/// Cara navigasi dari HomepageSeller:
/// ```dart
/// onTap: () async {
///   final menuModel = await Get.find<MenuRepository>().getMenuById(menu.id);
///   if (menuModel != null) {
///     Get.to(() => ItemsScreen(
///       model: menuModel,
///       terjual: menu.terjual,   // dari MenuStat
///     ));
///   }
/// },
/// ```
class ItemsScreen extends StatefulWidget {
  final MenuModel? model;

  /// Jumlah unit terjual (dari MenuStat di SellerStatsController).
  final int terjual;

  const ItemsScreen({
    super.key,
    this.model,
    this.terjual = 0,
  });

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  bool _isAvailable = true;
  bool _isUpdating = false;

  // Data stan yang di-fetch dari Firestore
  StanModel? _stanData;
  bool _isLoadingStan = true;
  int _jumlahMenu = 0;
  String _namaPenjual = '-';
  String _emailPenjual = '-';
  String _noHpPenjual = '-';

  final _rupiahFormat =
  NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _isAvailable = widget.model?.isAvailable ?? true;

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));

    _animCtrl.forward();
    _loadStanData();
  }

  /// Fetch data stan + profil penjual dari Firestore berdasarkan penjualId menu.
  Future<void> _loadStanData() async {
    if (widget.model == null) {
      setState(() => _isLoadingStan = false);
      return;
    }
    try {
      final penjualId = widget.model!.penjualId;

      final menuSnapshot = await FirebaseFirestore.instance
          .collection('menus')
          .where('penjual_id', isEqualTo: penjualId)
          .get();

      final jumlahMenu = menuSnapshot.docs.length;

      final doc = await FirebaseFirestore.instance
          .collection('penjual')
          .doc(penjualId)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        setState(() {
          _stanData = StanModel.fromSnapshot(doc);
          _jumlahMenu = jumlahMenu;
          _namaPenjual = data['username'] ??
              data['nama'] ??
              data['displayName'] ??
              data['name'] ??
              '-';
          _emailPenjual = data['email'] ?? data['userEmail'] ?? '-';
          _noHpPenjual = data['phoneNumber'] ??
              data['no_hp'] ??
              data['phone'] ??
              '-';
        });
      }
    } catch (_) {
      // Gagal fetch -> tampilkan '-'
    } finally {
      setState(() => _isLoadingStan = false);
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  double get _pendapatanTotal =>
      (widget.model?.harga ?? 0) * widget.terjual;

  /// 0–1 untuk progress bar stok (maks referensi 100 unit)
  double get _stokProgress {
    final stok = widget.model?.stok ?? 0;
    return (stok / 100).clamp(0.0, 1.0);
  }

  Color get _stokColor {
    final stok = widget.model?.stok ?? 0;
    if (stok == 0) return Colors.red;
    if (stok <= 10) return Colors.orange;
    return Colors.green;
  }

  String get _stokLabel {
    final stok = widget.model?.stok ?? 0;
    if (stok == 0) return 'Habis';
    if (stok <= 10) return 'Hampir Habis';
    return 'Cukup';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yyyy, HH:mm').format(date);
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _toggleKetersediaan() async {
    if (widget.model == null || _isUpdating) return;
    setState(() => _isUpdating = true);
    try {
      final newVal = !_isAvailable;
      await Get.find<MenuRepository>()
          .toggleAvailability(widget.model!.menuId, newVal);
      setState(() => _isAvailable = newVal);
      Get.snackbar(
        newVal ? 'Menu Diaktifkan' : 'Menu Dinonaktifkan',
        newVal
            ? '${widget.model!.namaMenu} sekarang tersedia.'
            : '${widget.model!.namaMenu} tidak ditampilkan ke pembeli.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: newVal ? Colors.green : Colors.orange,
        colorText: Colors.white,
        icon: Icon(
          newVal ? Iconsax.tick_circle : Iconsax.pause_circle,
          color: Colors.white,
        ),
      );
    } catch (e) {
      Get.snackbar('Gagal', e.toString(),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    } finally {
      setState(() => _isUpdating = false);
    }
  }

  Future<void> _showEditStokDialog() async {
    if (widget.model == null) return;
    final ctrl = TextEditingController(
        text: widget.model!.stok.toString());
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: TColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Iconsax.box_add, color: TColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('Update Stok',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Jumlah Stok',
              prefixIcon: const Icon(Iconsax.box, color: TColors.primary),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                const BorderSide(color: TColors.primary, width: 2),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Masukkan jumlah stok';
              final n = int.tryParse(v);
              if (n == null || n < 0) return 'Angka tidak valid';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
            const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx);
              try {
                final newStok = int.parse(ctrl.text.trim());
                await Get.find<MenuRepository>()
                    .updateStok(widget.model!.menuId, newStok);
                setState(() {}); // refresh halaman
                Get.snackbar('Stok Diperbarui',
                    'Stok ${widget.model!.namaMenu} → $newStok unit.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.green,
                    colorText: Colors.white);
              } catch (e) {
                Get.snackbar('Gagal', e.toString(),
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white);
              }
            },
            child: const Text('Simpan',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    if (widget.model == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Menu')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Iconsax.warning_2, size: 60, color: Colors.grey[400]),
              const SizedBox(height: 12),
              Text('Data menu tidak tersedia',
                  style: TextStyle(color: Colors.grey[500], fontSize: 15)),
            ],
          ),
        ),
      );
    }

    final menu = widget.model!;

    return Scaffold(
      backgroundColor: dark ? TColors.black : const Color(0xFFF5F6FA),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: CustomScrollView(
            slivers: [
              // ── Hero AppBar ──────────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: TColors.primary,
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Foto menu
                      menu.fotoMenu.isNotEmpty
                          ? Image.network(
                        menu.fotoMenu,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _placeholderHero(dark),
                      )
                          : _placeholderHero(dark),

                      // Gradient overlay bawah
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.75),
                            ],
                            stops: const [0.45, 1.0],
                          ),
                        ),
                      ),

                      // Teks nama + badge di atas foto
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Badge kategori
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: TColors.primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                menu.kategori.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Nama menu
                            Text(
                              menu.namaMenu,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                                shadows: [
                                  Shadow(
                                    color: Colors.black45,
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Harga + badge status
                            Row(
                              children: [
                                Text(
                                  _rupiahFormat.format(menu.harga),
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.95),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                _StatusBadge(isAvailable: _isAvailable),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Body ────────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Stat Cards Row 1 ──────────────────────────────
                      _sectionTitle('Statistik Penjualan'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Iconsax.shopping_cart,
                              label: 'Total Terjual',
                              value: '${widget.terjual}',
                              unit: 'unit',
                              color: Colors.blue,
                              dark: dark,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              icon: Iconsax.money_recive,
                              label: 'Pendapatan',
                              value: _rupiahFormat
                                  .format(_pendapatanTotal),
                              unit: 'total',
                              color: Colors.green,
                              dark: dark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ── Stok Card ─────────────────────────────────────
                      _StokCard(
                        stok: menu.stok,
                        stokColor: _stokColor,
                        stokLabel: _stokLabel,
                        stokProgress: _stokProgress,
                        dark: dark,
                        onEditTap: _showEditStokDialog,
                      ),

                      const SizedBox(height: 24),

                      // ── Deskripsi ─────────────────────────────────────
                      if (menu.deskripsi.isNotEmpty) ...[
                        _sectionTitle('Deskripsi Menu'),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: _cardDecor(dark),
                          child: Text(
                            menu.deskripsi,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.6,
                              color:
                              dark ? Colors.grey[300] : Colors.grey[700],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // ── Info Detail ───────────────────────────────────
                      _sectionTitle('Informasi Detail'),
                      const SizedBox(height: 10),

                      // ── Sub-section: Identitas Menu ───────────────────
                      _subSectionTitle('Identitas Menu', dark),
                      const SizedBox(height: 8),
                      Container(
                        decoration: _cardDecor(dark),
                        child: Column(
                          children: [
                            _InfoRow(
                              icon: Iconsax.receipt_item,
                              label: 'Nama Menu',
                              value: menu.namaMenu,
                              dark: dark,
                              isFirst: true,
                              valueBold: true,
                            ),
                            _InfoRow(
                              icon: Iconsax.category_2,
                              label: 'Kategori',
                              value: menu.kategori,
                              dark: dark,
                              valueColor: TColors.primary,
                            ),
                            _InfoRow(
                              icon: _isAvailable
                                  ? Iconsax.tick_circle
                                  : Iconsax.close_circle,
                              label: 'Status Menu',
                              value: _isAvailable ? 'Tersedia' : 'Tidak Tersedia',
                              dark: dark,
                              valueColor: _isAvailable ? Colors.green : Colors.red,
                            ),
                            _InfoRow(
                              icon: Iconsax.calendar_add,
                              label: 'Tanggal Ditambahkan',
                              value: _formatDate(menu.createdAt),
                              dark: dark,
                            ),
                            _InfoRow(
                              icon: Iconsax.refresh,
                              label: 'Terakhir Diperbarui',
                              value: _formatDate(menu.updatedAt),
                              dark: dark,
                              isLast: true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Sub-section: Informasi Stan ───────────────────
                      _subSectionTitle('Informasi Stan', dark),
                      const SizedBox(height: 8),
                      Container(
                        decoration: _cardDecor(dark),
                        child: _isLoadingStan
                            ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2),
                            ),
                          ),
                        )
                            : Column(
                          children: [
                            _InfoRow(
                              icon: Iconsax.shop,
                              label: 'Nama Stan',
                              value: _stanData?.namaStan ?? '-',
                              dark: dark,
                              isFirst: true,
                              valueBold: true,
                            ),
                            _InfoRow(
                              icon: _stanData?.isOpen == true
                                  ? Iconsax.status_up
                                  : Iconsax.status,
                              label: 'Status Stan',
                              value: _stanData?.isOpen == true
                                  ? 'Sedang Buka'
                                  : 'Sedang Tutup',
                              dark: dark,
                              valueColor: _stanData?.isOpen == true
                                  ? Colors.green
                                  : Colors.red,
                            ),
                            _InfoRow(
                              icon: Iconsax.menu_board,
                              label: 'Jumlah Menu di Stan',
                              value: '$_jumlahMenu menu',
                              dark: dark,
                            ),
                            if (_stanData?.description != null &&
                                _stanData!.description!.isNotEmpty)
                              _InfoRow(
                                icon: Iconsax.document_text,
                                label: 'Deskripsi Stan',
                                value: _stanData!.description!,
                                dark: dark,
                              ),
                            _InfoRow(
                              icon: Iconsax.calendar_1,
                              label: 'Stan Dibuat',
                              value: _stanData != null
                                  ? _formatDate(_stanData!.createdAt)
                                  : '-',
                              dark: dark,
                              isLast: true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Sub-section: Informasi Penjual ────────────────
                      _subSectionTitle('Informasi Penjual', dark),
                      const SizedBox(height: 8),
                      Container(
                        decoration: _cardDecor(dark),
                        child: _isLoadingStan
                            ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2),
                            ),
                          ),
                        )
                            : Column(
                          children: [
                            _InfoRow(
                              icon: Iconsax.user,
                              label: 'Nama Penjual',
                              value: _namaPenjual,
                              dark: dark,
                              isFirst: true,
                              valueBold: true,
                            ),
                            _InfoRow(
                              icon: Iconsax.sms,
                              label: 'Email',
                              value: _emailPenjual,
                              dark: dark,
                              copyable: true,
                            ),
                            _InfoRow(
                              icon: Iconsax.call,
                              label: 'No. HP',
                              value: _noHpPenjual,
                              dark: dark,
                              copyable: true,
                            ),
                            _InfoRow(
                              icon: Iconsax.wallet_money,
                              label: 'Saldo Penjual',
                              value: _stanData != null
                                  ? _rupiahFormat
                                  .format(_stanData!.saldo)
                                  : '-',
                              dark: dark,
                              valueColor: Colors.green[700],
                              isLast: true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Aksi Cepat ────────────────────────────────────
                      _sectionTitle('Aksi Cepat'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _ActionButton(
                              icon: Iconsax.box_add,
                              label: 'Update Stok',
                              color: Colors.blue,
                              dark: dark,
                              onTap: _showEditStokDialog,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _isUpdating
                                ? const Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2),
                              ),
                            )
                                : _ActionButton(
                              icon: _isAvailable
                                  ? Iconsax.pause_circle
                                  : Iconsax.play_circle,
                              label: _isAvailable
                                  ? 'Nonaktifkan'
                                  : 'Aktifkan',
                              color: _isAvailable
                                  ? Colors.orange
                                  : Colors.green,
                              dark: dark,
                              onTap: _toggleKetersediaan,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Reusable helpers ──────────────────────────────────────────────────────

  Widget _placeholderHero(bool dark) => Container(
    color: TColors.primary.withOpacity(0.15),
    child: const Center(
      child: Icon(Iconsax.cake, size: 80, color: TColors.primary),
    ),
  );

  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  );

  Widget _subSectionTitle(String title, bool dark) => Padding(
    padding: const EdgeInsets.only(left: 4),
    child: Row(
      children: [
        Container(
          width: 3,
          height: 14,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: TColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: dark ? Colors.grey[300] : Colors.grey[700],
            letterSpacing: 0.3,
          ),
        ),
      ],
    ),
  );

  BoxDecoration _cardDecor(bool dark) => BoxDecoration(
    color: dark ? Colors.grey[850] : Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final bool isAvailable;
  const _StatusBadge({required this.isAvailable});

  @override
  Widget build(BuildContext context) {
    final color = isAvailable ? Colors.greenAccent : Colors.redAccent;
    final label = isAvailable ? 'Tersedia' : 'Tidak Tersedia';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        border: Border.all(color: color, width: 1.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color color;
  final bool dark;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          Text(label,
              style: TextStyle(fontSize: 11, color: Colors.grey[500])),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.bold, height: 1.1),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(unit,
              style: TextStyle(fontSize: 11, color: Colors.grey[400])),
        ],
      ),
    );
  }
}

class _StokCard extends StatelessWidget {
  final int stok;
  final Color stokColor;
  final String stokLabel;
  final double stokProgress;
  final bool dark;
  final VoidCallback onEditTap;

  const _StokCard({
    required this.stok,
    required this.stokColor,
    required this.stokLabel,
    required this.stokProgress,
    required this.dark,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: stokColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Iconsax.box, color: stokColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Stok Tersisa',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey[500])),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$stok',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 4),
                        Text('unit',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[400])),
                      ],
                    ),
                  ],
                ),
              ),
              // Badge status stok
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: stokColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  stokLabel,
                  style: TextStyle(
                      color: stokColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: stokProgress,
              minHeight: 8,
              backgroundColor: stokColor.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(stokColor),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0 unit',
                  style:
                  TextStyle(fontSize: 10, color: Colors.grey[400])),
              Text('100 unit',
                  style:
                  TextStyle(fontSize: 10, color: Colors.grey[400])),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool dark;
  final Color? valueColor;
  final bool isFirst;
  final bool isLast;
  final bool valueBold;

  /// Jika true, tampilkan ikon copy kecil di samping value.
  final bool copyable;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.dark,
    this.valueColor,
    this.isFirst = false,
    this.isLast = false,
    this.valueBold = false,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        valueColor ?? (dark ? Colors.white : Colors.black87);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ikon label
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(icon, size: 16, color: Colors.grey[500]),
              ),
              const SizedBox(width: 12),

              // Label
              SizedBox(
                width: 150, // bisa disesuaikan 140–170
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // Value + optional copy icon
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                          valueBold ? FontWeight.w700 : FontWeight.w600,
                          color: effectiveColor,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (copyable && value != '-') ...[
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: value));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('$label disalin'),
                              duration: const Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Icon(
                          Iconsax.copy,
                          size: 14,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            indent: 44,
            color: dark ? Colors.grey[800] : Colors.grey[100],
          ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool dark;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.dark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: dark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: dark ? Colors.white : Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}