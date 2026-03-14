/// Status order
enum OrderStatus {
  menungguKonfirmasi('Menunggu Konfirmasi'),
  dikonfirmasi('Dikonfirmasi'),
  sedangDisiapkan('Sedang Disiapkan'),
  siapDiambil('Siap Diambil'),
  selesai('Selesai'),
  dibatalkan('Dibatalkan');

  final String label;
  const OrderStatus(this.label);
}

/// Kategori menu
enum KategoriMenu {
  makanan('Makanan'),
  minuman('Minuman'),
  camilan('Camilan');

  final String label;
  const KategoriMenu(this.label);
}

/// Metode Pembayaran
enum PaymentMethod {
  tunai('Tunai'),
  transfer('Saldo');

  final String label;
  const PaymentMethod(this.label);
}

/// User Type
enum UserType {
  pembeli('Pembeli'),
  penjual('Penjual');

  final String label;
  const UserType(this.label);
}