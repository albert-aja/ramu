// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'ramu_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class RamuLocalizationsId extends RamuLocalizations {
  RamuLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitleMobile => 'Ramu Pelanggan';

  @override
  String get appTitlePos => 'Ramu POS / KDS';

  @override
  String get appTitleAdmin => 'Ramu Back-Office';

  @override
  String get adminSkeletonSubtitle => 'Konsol Manajemen (Kerangka Fase 1)';

  @override
  String apiLabel(String url) {
    return 'API: $url';
  }

  @override
  String get supabaseConfigured => 'Supabase: terkonfigurasi';

  @override
  String get supabaseNotConfigured =>
      'Supabase: belum terkonfigurasi (mode dev)';

  @override
  String healthStatusUp(String status, String service) {
    return 'Status: $status ($service)';
  }

  @override
  String apiOffline(String error) {
    return 'Offline / tidak terjangkau: $error';
  }

  @override
  String get refreshHealthCheck => 'Muat Ulang Status API';

  @override
  String get verifyConnection => 'Periksa Koneksi';

  @override
  String get langEnglish => 'EN';

  @override
  String get langIndonesian => 'ID';

  @override
  String get save => 'Simpan';

  @override
  String get cancel => 'Batal';

  @override
  String get confirm => 'Konfirmasi';

  @override
  String get refresh => 'Muat Ulang';

  @override
  String get retry => 'Coba Lagi';

  @override
  String get close => 'Tutup';

  @override
  String get submit => 'Kirim';

  @override
  String get signIn => 'Masuk';

  @override
  String get signOut => 'Keluar';

  @override
  String get loading => 'Memuat...';

  @override
  String errorGeneric(String message) {
    return 'Terjadi kesalahan: $message';
  }

  @override
  String get loginTitle => 'Masuk ke Ramu';

  @override
  String get loginSubtitle =>
      'Gunakan akun staf untuk mengakses POS, Waiter, atau KDS.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Kata Sandi';

  @override
  String get devQuickLoginTitle => 'Masuk Cepat Dev';

  @override
  String get devQuickLoginHint =>
      'Supabase belum dikonfigurasi. Ketuk akun contoh untuk token dev lokal.';

  @override
  String get invalidCredentials => 'Masukkan alamat email yang valid.';

  @override
  String get staffOnlyWarning => 'POS/KDS memerlukan akun staf.';

  @override
  String get roleOwner => 'Pemilik';

  @override
  String get roleManager => 'Manajer';

  @override
  String get roleCashier => 'Kasir';

  @override
  String get roleWaiter => 'Pramusaji';

  @override
  String get roleBarista => 'Barista';

  @override
  String get roleKitchen => 'Dapur';

  @override
  String get roleCustomer => 'Pelanggan';

  @override
  String get tabPos => 'POS';

  @override
  String get tabOpenOrders => 'Pesanan Aktif';

  @override
  String get tabKds => 'KDS';

  @override
  String get selectOutlet => 'Gerai';

  @override
  String get noOutletsAvailable => 'Tidak ada gerai aktif.';

  @override
  String get allCategories => 'Semua';

  @override
  String get soldOut86 => 'Habis (86)';

  @override
  String get dineIn => 'Makan di Tempat';

  @override
  String get pickup => 'Ambil Sendiri';

  @override
  String get selectTable => 'Meja';

  @override
  String get noTableSelected => 'Tanpa meja';

  @override
  String tableOptionLabel(String code, int capacity) {
    return 'Meja $code ($capacity kursi)';
  }

  @override
  String get cartTitle => 'Pesanan Saat Ini';

  @override
  String get cartEmpty => 'Ketuk menu untuk membuat pesanan.';

  @override
  String cartItemCount(int count) {
    return '$count item';
  }

  @override
  String get couponCodeLabel => 'Kode kupon (opsional)';

  @override
  String get orderNotesLabel => 'Catatan pesanan (opsional)';

  @override
  String get estimatedSubtotal => 'Est. Subtotal';

  @override
  String get serverPricingNote =>
      'Diskon, pajak, dan total akhir dihitung oleh server.';

  @override
  String get submitOrder => 'Simpan Pesanan';

  @override
  String get submitAndPay => 'Simpan & Bayar';

  @override
  String orderCreatedToast(String code) {
    return 'Pesanan $code dibuat.';
  }

  @override
  String get addToOrder => 'Tambah ke Pesanan';

  @override
  String get modifiersTitle => 'Pilih Tambahan';

  @override
  String get itemNotesLabel => 'Catatan item (opsional)';

  @override
  String get qtyLabel => 'Jumlah';

  @override
  String get clearCart => 'Kosongkan';

  @override
  String get menuEmpty => 'Tidak ada menu aktif tersedia.';

  @override
  String get openOrdersEmpty => 'Tidak ada pesanan sesuai filter.';

  @override
  String get filterAll => 'Semua';

  @override
  String get orderStatusPending => 'Menunggu Bayar';

  @override
  String get orderStatusQueued => 'Antre';

  @override
  String get orderStatusPreparing => 'Disiapkan';

  @override
  String get orderStatusReady => 'Siap';

  @override
  String get orderStatusCompleted => 'Selesai';

  @override
  String get orderStatusCancelled => 'Dibatalkan';

  @override
  String get payNow => 'Bayar';

  @override
  String get voidOrder => 'Batalkan';

  @override
  String get managerPinTitle => 'PIN Manajer Diperlukan';

  @override
  String get managerPinLabel => 'PIN Otorisasi Manajer';

  @override
  String get reasonLabel => 'Alasan';

  @override
  String get pinRequiredError => 'Masukkan PIN dan alasan.';

  @override
  String voidSuccess(String code) {
    return 'Pesanan $code dibatalkan.';
  }

  @override
  String paymentTitle(String code) {
    return 'Pembayaran — $code';
  }

  @override
  String get subtotalLabel => 'Subtotal';

  @override
  String get discountLabel => 'Diskon';

  @override
  String get taxLabel => 'Pajak';

  @override
  String get totalDueLabel => 'Total Tagihan';

  @override
  String get remainingDueLabel => 'Sisa';

  @override
  String get addPaymentMethod => 'Tambah Metode Bayar';

  @override
  String get fillRemaining => 'Isi Sisa';

  @override
  String get removeLeg => 'Hapus';

  @override
  String get paymentMethodCash => 'Tunai';

  @override
  String get paymentMethodCard => 'Kartu';

  @override
  String get paymentMethodEwallet => 'E-Wallet / QR';

  @override
  String get paymentMethodStoreCredit => 'Kredit Toko';

  @override
  String get amountLabel => 'Jumlah';

  @override
  String get externalRefLabel => 'Referensi (opsional)';

  @override
  String get capturePayment => 'Proses Pembayaran';

  @override
  String get paymentSuccessTitle => 'Pembayaran Berhasil';

  @override
  String pointsEarnedMessage(int points) {
    return 'Poin didapat: $points';
  }

  @override
  String get lowStockAlertsTitle => 'Peringatan Stok Rendah';

  @override
  String lowStockItemLine(
    String name,
    String sku,
    String qtyAfter,
    String reorder,
  ) {
    return '$name ($sku): sisa $qtyAfter (batas $reorder)';
  }

  @override
  String get cashDrawerOpenBadge => 'Laci Terbuka';

  @override
  String get cashDrawerClosedBadge => 'Laci Tutup';

  @override
  String get openCashDrawerTitle => 'Buka Laci Kas';

  @override
  String get closeCashDrawerTitle => 'Tutup Laci Kas';

  @override
  String get openingFloatLabel => 'Modal Awal';

  @override
  String get actualCashLabel => 'Kas Fisik Dihitung';

  @override
  String get expectedCashLabel => 'Kas Seharusnya';

  @override
  String get varianceLabel => 'Selisih';

  @override
  String get drawerNotesLabel => 'Catatan (opsional)';

  @override
  String get openDrawerAction => 'Buka Laci';

  @override
  String get closeDrawerAction => 'Tutup & Rekonsiliasi';

  @override
  String get drawerOpenedSuccess => 'Laci kas dibuka.';

  @override
  String drawerClosedSummary(String expected, String actual, String variance) {
    return 'Laci ditutup. Seharusnya $expected, Fisik $actual, Selisih $variance.';
  }

  @override
  String get invalidNumberError => 'Masukkan nominal yang valid (>= 0).';

  @override
  String get logWasteAction => 'Waste';

  @override
  String get logWasteTitle => 'Catat Bahan Terbuang';

  @override
  String get inventoryItemLabel => 'Item Inventaris';

  @override
  String wasteQtyLabel(String unit) {
    return 'Jumlah ($unit)';
  }

  @override
  String wasteLoggedSuccess(String name) {
    return 'Waste tercatat untuk $name.';
  }

  @override
  String get noInventoryItems => 'Tidak ada item inventaris aktif.';

  @override
  String get kdsStationAll => 'Semua Stasiun';

  @override
  String get kdsStationBar => 'Bar';

  @override
  String get kdsStationKitchen => 'Dapur';

  @override
  String get kdsStationRetail => 'Ritel';

  @override
  String get kdsRealtimeLive => 'Realtime Aktif';

  @override
  String get kdsPollingMode => 'Poll Otomatis 10d';

  @override
  String get kdsQueueEmpty => 'Semua beres — tidak ada tiket aktif.';

  @override
  String kdsElapsedMinutes(int minutes) {
    return '${minutes}m lalu';
  }

  @override
  String get kdsStartPrep => 'Mulai Buat';

  @override
  String get kdsMarkReady => 'Tandai Siap';

  @override
  String get kdsMarkServed => 'Tandai Disajikan';

  @override
  String get kdsStatusQueued => 'Antre';

  @override
  String get kdsStatusPreparing => 'Disiapkan';

  @override
  String get kdsStatusReady => 'Siap';

  @override
  String get kdsStatusServed => 'Disajikan';

  @override
  String kdsOrderPromotedReady(String code) {
    return 'Pesanan $code sekarang SIAP!';
  }
}
