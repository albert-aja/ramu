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

  @override
  String get customerLoginTitle => 'Selamat Datang di Ramu';

  @override
  String get customerLoginSubtitle =>
      'Masuk untuk memesan, mengumpulkan poin, menukar hadiah, dan memesan meja.';

  @override
  String get createAccount => 'Buat Akun';

  @override
  String get switchToSignUp => 'Belum punya akun? Daftar';

  @override
  String get switchToSignIn => 'Sudah punya akun? Masuk';

  @override
  String get signInRequiredTitle => 'Masuk untuk melanjutkan';

  @override
  String get signInRequiredBody =>
      'Gunakan akun member Ramu Anda untuk mengakses fitur ini.';

  @override
  String get customerDevHint =>
      'Supabase belum dikonfigurasi. Ketuk di bawah untuk masuk dengan akun dev.';

  @override
  String get customerOnlyWarning => 'Silakan masuk dengan akun pelanggan.';

  @override
  String signedInAs(String name) {
    return 'Masuk sebagai $name';
  }

  @override
  String get navMenu => 'Menu';

  @override
  String get navPromos => 'Promo';

  @override
  String get navRewards => 'Hadiah';

  @override
  String get navOrders => 'Pesanan';

  @override
  String get navReserve => 'Reservasi';

  @override
  String get chooseOutlet => 'Ganti';

  @override
  String get outletPickerTitle => 'Pilih Gerai';

  @override
  String get outletSwitchClearsCart =>
      'Mengganti gerai akan mengosongkan keranjang Anda.';

  @override
  String get viewCart => 'Lihat Keranjang';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get selectCoupon => 'Kupon';

  @override
  String get noCouponApplied => 'Tanpa kupon';

  @override
  String get placeOrder => 'Buat Pesanan';

  @override
  String orderPlacedTitle(String code) {
    return 'Pesanan Dibuat — $code';
  }

  @override
  String get orderPlacedNote =>
      'Bayar di kasir untuk meneruskan pesanan ke bar & dapur.';

  @override
  String orderDetailTitle(String code) {
    return 'Detail Pesanan — $code';
  }

  @override
  String get orderItemsTitle => 'Daftar Item';

  @override
  String get promosTitle => 'Promo & Berita';

  @override
  String get promosEmpty => 'Belum ada promo aktif saat ini.';

  @override
  String get promoGlobalBadge => 'Semua Gerai';

  @override
  String get promoOutletBadge => 'Gerai Ini';

  @override
  String promoValidUntil(String date) {
    return 'Berlaku hingga $date';
  }

  @override
  String get loyaltyBalanceLabel => 'Saldo Poin';

  @override
  String pointsUnit(int points) {
    return '$points poin';
  }

  @override
  String get rewardsCatalogTab => 'Katalog';

  @override
  String get myCouponsTab => 'Kupon Saya';

  @override
  String get pointsHistoryTab => 'Riwayat';

  @override
  String get rewardsEmpty => 'Belum ada hadiah aktif saat ini.';

  @override
  String get redeemAction => 'Tukar';

  @override
  String get redeemConfirmTitle => 'Tukar Hadiah';

  @override
  String redeemConfirmBody(int points, String name) {
    return 'Gunakan $points poin untuk $name?';
  }

  @override
  String redeemSuccessToast(String code) {
    return 'Berhasil ditukar! Kode kupon: $code';
  }

  @override
  String get insufficientPoints => 'Poin tidak cukup';

  @override
  String get outOfStock => 'Stok habis';

  @override
  String stockLeftLabel(int count) {
    return 'Sisa $count';
  }

  @override
  String get couponAvailable => 'Tersedia';

  @override
  String get couponUsed => 'Terpakai';

  @override
  String get couponExpired => 'Kedaluwarsa';

  @override
  String couponExpiresOn(String date) {
    return 'Berlaku s.d. $date';
  }

  @override
  String get applyCouponToCart => 'Pakai di Keranjang';

  @override
  String couponAppliedToast(String code) {
    return 'Kupon $code diterapkan ke keranjang.';
  }

  @override
  String get noCouponsYet => 'Belum ada kupon yang ditukar.';

  @override
  String get noPointsHistoryYet => 'Belum ada riwayat poin.';

  @override
  String get ledgerEarn => 'Didapat';

  @override
  String get ledgerRedeem => 'Ditukar';

  @override
  String get ledgerExpire => 'Kedaluwarsa';

  @override
  String get ledgerAdjust => 'Penyesuaian';

  @override
  String get signInForRewardsPrompt =>
      'Masuk untuk melihat saldo poin, menukar hadiah, dan mengelola kupon.';

  @override
  String get myOrdersTitle => 'Pesanan Saya';

  @override
  String get myOrdersEmpty => 'Anda belum membuat pesanan.';

  @override
  String get orderLiveBadge => 'Update Langsung';

  @override
  String pointsEarnedTag(int points) {
    return '+$points poin';
  }

  @override
  String get signInForOrdersPrompt =>
      'Masuk untuk melihat dan memantau pesanan Anda.';

  @override
  String get reservationsTitle => 'Reservasi Meja';

  @override
  String get newReservationTitle => 'Pesan Meja';

  @override
  String get bookTableAction => 'Pesan Meja';

  @override
  String get guestNameLabel => 'Nama Tamu';

  @override
  String get guestPhoneLabel => 'Telepon (opsional)';

  @override
  String get partySizeLabel => 'Jumlah Tamu';

  @override
  String get dateLabel => 'Tanggal';

  @override
  String get timeLabel => 'Jam';

  @override
  String get reservationNotesLabel => 'Permintaan khusus (opsional)';

  @override
  String reservationBookedToast(String name) {
    return 'Reservasi diminta untuk $name.';
  }

  @override
  String get noReservationsYet => 'Belum ada reservasi meja.';

  @override
  String get resStatusPending => 'Menunggu';

  @override
  String get resStatusConfirmed => 'Dikonfirmasi';

  @override
  String get resStatusSeated => 'Sudah Duduk';

  @override
  String get resStatusCancelled => 'Dibatalkan';

  @override
  String get resStatusNoShow => 'Tidak Hadir';

  @override
  String get guestNameRequired => 'Silakan masukkan nama tamu.';

  @override
  String get signInForReservationsPrompt =>
      'Masuk untuk memesan meja dan melihat reservasi Anda.';

  @override
  String get adminLoginSubtitle =>
      'Masuk dengan akun Pemilik atau Manajer untuk membuka back-office.';

  @override
  String get adminOnlyWarning =>
      'Back-office memerlukan akun Pemilik atau Manajer.';

  @override
  String get allOutlets => 'Semua Gerai';

  @override
  String get adminNavFinance => 'Keuangan';

  @override
  String get adminNavInventory => 'Inventaris';

  @override
  String get adminNavMenu => 'Menu & 86';

  @override
  String get adminNavHr => 'HR & Shift';

  @override
  String get adminNavPromos => 'Promo';

  @override
  String get adminNavAudit => 'Log Audit';

  @override
  String get totalIncome => 'Total Pemasukan';

  @override
  String get totalExpense => 'Total Pengeluaran';

  @override
  String get netProfit => 'Laba Bersih';

  @override
  String get pnlBreakdownTitle => 'Rincian Kategori';

  @override
  String get pnlEmpty =>
      'Tidak ada catatan buku besar pada rentang tanggal ini.';

  @override
  String get ledgerTitle => 'Buku Besar Keuangan';

  @override
  String get addLedgerEntry => 'Tambah Entri';

  @override
  String get entryTypeIncome => 'Pemasukan';

  @override
  String get entryTypeExpense => 'Pengeluaran';

  @override
  String get categoryLabel => 'Kategori';

  @override
  String get descriptionLabel => 'Deskripsi';

  @override
  String get entryRecordedToast => 'Entri buku besar dicatat.';

  @override
  String get fromDateLabel => 'Dari';

  @override
  String get toDateLabel => 'Sampai';

  @override
  String get invTabStock => 'Stok';

  @override
  String get invTabRecipes => 'Resep';

  @override
  String get invTabPos => 'Purchase Order';

  @override
  String get invTabTransfers => 'Transfer';

  @override
  String get lowStockBadge => 'Stok Rendah';

  @override
  String get inStockBadge => 'Aman';

  @override
  String get adjustStockAction => 'Sesuaikan';

  @override
  String get adjustStockTitle => 'Penyesuaian Stok Manual';

  @override
  String get qtyDeltaLabel => 'Perubahan Qty (+/-)';

  @override
  String stockAdjustedToast(String name) {
    return 'Stok disesuaikan untuk $name.';
  }

  @override
  String get addInventoryItem => 'Tambah Item';

  @override
  String get skuLabel => 'SKU';

  @override
  String get nameLabel => 'Nama';

  @override
  String get itemTypeLabel => 'Tipe';

  @override
  String get unitLabel => 'Satuan';

  @override
  String get reorderPointLabel => 'Batas Pesan Ulang';

  @override
  String get unitCostLabel => 'Biaya Satuan';

  @override
  String itemCreatedToast(String name) {
    return '$name dibuat.';
  }

  @override
  String get selectMenuItem => 'Item Menu';

  @override
  String get addRecipeAction => 'Tambah Bahan';

  @override
  String get qtyRequiredLabel => 'Qty Dibutuhkan';

  @override
  String get recipesEmpty => 'Belum ada bahan resep terhubung.';

  @override
  String get deleteAction => 'Hapus';

  @override
  String get addSupplierAction => 'Tambah Pemasok';

  @override
  String get supplierLabel => 'Pemasok';

  @override
  String get contactNameLabel => 'Nama Kontak';

  @override
  String get createPoAction => 'Buat PO';

  @override
  String get qtyOrderedLabel => 'Qty Dipesan';

  @override
  String get receiveAction => 'Terima';

  @override
  String get poEmpty => 'Belum ada purchase order.';

  @override
  String poReceivedToast(String number) {
    return 'PO $number diterima.';
  }

  @override
  String get createTransferAction => 'Buat Transfer';

  @override
  String get fromOutletLabel => 'Gerai Asal';

  @override
  String get toOutletLabel => 'Gerai Tujuan';

  @override
  String get shipAction => 'Kirim';

  @override
  String get transfersEmpty => 'Belum ada transfer stok.';

  @override
  String get sameOutletError => 'Gerai asal dan tujuan harus berbeda.';

  @override
  String get needTwoOutletsError =>
      'Minimal dua gerai diperlukan untuk transfer.';

  @override
  String get availableToggleLabel => 'Tersedia';

  @override
  String get priceOverrideLabel => 'Harga Khusus';

  @override
  String get clearOverrideAction => 'Hapus Harga Khusus';

  @override
  String get addMenuItemAction => 'Tambah Menu';

  @override
  String get basePriceLabel => 'Harga Dasar';

  @override
  String get overrideUpdatedToast => 'Ketersediaan / harga diperbarui.';

  @override
  String get hrTabStaff => 'Staf';

  @override
  String get hrTabShifts => 'Shift';

  @override
  String get addStaffAction => 'Tambah Staf';

  @override
  String get roleLabel => 'Peran';

  @override
  String get payTypeLabel => 'Tipe Gaji';

  @override
  String get payRateLabel => 'Tarif Gaji';

  @override
  String get optionalPinLabel => 'PIN Otorisasi (opsional, 4-12 digit)';

  @override
  String get pinConfiguredBadge => 'PIN Aktif';

  @override
  String get scheduleShiftAction => 'Jadwalkan Shift';

  @override
  String get selectStaffLabel => 'Staf';

  @override
  String get clockInAction => 'Absen Masuk';

  @override
  String get clockOutAction => 'Absen Pulang';

  @override
  String get shiftsEmpty => 'Belum ada jadwal shift.';

  @override
  String get staffEmpty => 'Tidak ada staf ditemukan.';

  @override
  String get promosTab => 'Promo';

  @override
  String get rewardsTab => 'Hadiah';

  @override
  String get addPromoAction => 'Tambah Promo';

  @override
  String get promoTitleLabel => 'Judul';

  @override
  String get promoBodyLabel => 'Isi';

  @override
  String get globalPromoToggle => 'Global (semua gerai)';

  @override
  String get addRewardAction => 'Tambah Hadiah';

  @override
  String get codeLabel => 'Kode';

  @override
  String get rewardTypeLabel => 'Tipe Hadiah';

  @override
  String get pointsCostLabel => 'Biaya Poin';

  @override
  String get discountValueLabel => 'Nilai Diskon';

  @override
  String get stockLimitLabel => 'Batas Stok (opsional)';

  @override
  String get auditActionFilter => 'Filter aksi';

  @override
  String get auditEntityFilter => 'Filter entitas';

  @override
  String get auditEmpty => 'Tidak ada log audit ditemukan.';

  @override
  String get tableQrAction => 'QR Meja';

  @override
  String get tableQrTitle => 'Pindai atau Masukkan QR Meja';

  @override
  String get tableQrHint =>
      'Masukkan kode QR di meja Anda untuk pesan dine-in tanpa perlu masuk.';

  @override
  String get tableQrTokenLabel => 'Token QR Meja';

  @override
  String get tableQrConnect => 'Mulai Pesan Meja';

  @override
  String tableQrActiveBanner(String tableCode, String outletName) {
    return 'Meja $tableCode • $outletName';
  }

  @override
  String get tableQrLeave => 'Keluar';

  @override
  String get tableQrInvalidError =>
      'Token QR meja tidak ditemukan atau tidak aktif.';

  @override
  String get tableQrGuestNote =>
      'Memesan dine-in melalui QR Meja — tanpa perlu login.';

  @override
  String get pickupBoardTitle => 'Status Pengambilan Pesanan';

  @override
  String get pickupBoardLaunchAction => 'Layar Antrean';

  @override
  String get pickupPreparingColumn => 'Sedang Disiapkan';

  @override
  String get pickupReadyColumn => 'Siap Diambil';

  @override
  String get pickupEmptyPreparing => 'Belum ada pesanan yang sedang disiapkan.';

  @override
  String get pickupEmptyReady => 'Belum ada pesanan siap diambil.';

  @override
  String get pickupReadyBannerNote => 'Tunjukkan nomor tiket Anda di konter.';

  @override
  String get tableQrOpenCameraAction => 'Pindai QR dengan Kamera';

  @override
  String get tableQrCloseCameraAction => 'Tutup Kamera';

  @override
  String get tableQrCameraHint => 'Arahkan kamera ke kode QR di meja Anda.';

  @override
  String get tableQrCameraPermissionDenied =>
      'Izin kamera ditolak. Masukkan token meja di bawah ini.';

  @override
  String get tableQrCameraUnavailable =>
      'Pemindai kamera tidak tersedia di perangkat ini. Masukkan token meja di bawah ini.';

  @override
  String get tableQrToggleTorch => 'Nyalakan/matikan lampu kilat';

  @override
  String get tableQrSwitchCamera => 'Ganti kamera';

  @override
  String get tableQrScanAgain => 'Pindai Ulang';

  @override
  String get financeTabPnl => 'Laba Rugi';

  @override
  String get financeTabPerformance => 'Performa';

  @override
  String get perfHeatmapTitle => 'Penjualan per Hari dan Jam';

  @override
  String get perfTopItemsTitle => 'Menu Terlaris';

  @override
  String get perfTopItemsHint =>
      'Diurutkan dari jumlah terjual. Nilai sebelum diskon dan pajak.';

  @override
  String get perfStaffTitle => 'Produktivitas Staf';

  @override
  String get perfStaffColumn => 'Staf';

  @override
  String get perfOrdersColumn => 'Pesanan';

  @override
  String get perfSalesColumn => 'Penjualan';

  @override
  String get perfHoursColumn => 'Jam';

  @override
  String get perfPerHourColumn => 'Penjualan / Jam';

  @override
  String get perfEmpty =>
      'Tidak ada penjualan atau shift pada rentang tanggal ini.';

  @override
  String get perfLow => 'Rendah';

  @override
  String get perfHigh => 'Tinggi';

  @override
  String get weekdayMon => 'Sen';

  @override
  String get weekdayTue => 'Sel';

  @override
  String get weekdayWed => 'Rab';

  @override
  String get weekdayThu => 'Kam';

  @override
  String get weekdayFri => 'Jum';

  @override
  String get weekdaySat => 'Sab';

  @override
  String get weekdaySun => 'Min';

  @override
  String perfCellTooltip(String day, String hour, String sales, int count) {
    return '$day $hour.00 · $sales · $count pesanan';
  }

  @override
  String perfQtySold(int qty) {
    return '$qty terjual';
  }

  @override
  String get soldOutToday => 'Habis hari ini';

  @override
  String portionsLeftToday(int count) {
    return 'Sisa $count hari ini';
  }

  @override
  String get dailyCapAction => 'Batas harian';

  @override
  String get dailyCapFieldLabel => 'Sisa porsi yang dijual hari ini';

  @override
  String get dailyCapRemoveAction => 'Hapus batas';

  @override
  String get dailyCapUpdatedToast => 'Batas harian diperbarui';

  @override
  String get dailyLimitReachedError =>
      'Porsi hari ini tidak cukup. Menu diperbarui.';

  @override
  String get homeHeadline => 'Mau pesan apa hari ini?';

  @override
  String get menuSearchHint => 'Cari makanan dan minuman';

  @override
  String get menuNoMatch => 'Tidak ada yang cocok dengan pencarian.';
}
