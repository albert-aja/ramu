// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'ramu_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class RamuLocalizationsEn extends RamuLocalizations {
  RamuLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitleMobile => 'Ramu Customer';

  @override
  String get appTitlePos => 'Ramu POS / KDS';

  @override
  String get appTitleAdmin => 'Ramu Back-Office';

  @override
  String get adminSkeletonSubtitle => 'Management Console (Phase 1 Skeleton)';

  @override
  String apiLabel(String url) {
    return 'API: $url';
  }

  @override
  String get supabaseConfigured => 'Supabase: configured';

  @override
  String get supabaseNotConfigured => 'Supabase: not configured (dev mode)';

  @override
  String healthStatusUp(String status, String service) {
    return 'Status: $status ($service)';
  }

  @override
  String apiOffline(String error) {
    return 'Offline / unreachable: $error';
  }

  @override
  String get refreshHealthCheck => 'Refresh Health Check';

  @override
  String get verifyConnection => 'Verify Connection';

  @override
  String get langEnglish => 'EN';

  @override
  String get langIndonesian => 'ID';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get refresh => 'Refresh';

  @override
  String get retry => 'Retry';

  @override
  String get close => 'Close';

  @override
  String get submit => 'Submit';

  @override
  String get signIn => 'Sign In';

  @override
  String get signOut => 'Sign Out';

  @override
  String get loading => 'Loading...';

  @override
  String errorGeneric(String message) {
    return 'Something went wrong: $message';
  }

  @override
  String get loginTitle => 'Sign in to Ramu';

  @override
  String get loginSubtitle =>
      'Use your staff account to access POS, Waiter, or KDS.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get devQuickLoginTitle => 'Dev Quick Sign-In';

  @override
  String get devQuickLoginHint =>
      'Supabase is not configured. Tap a seeded account to mint a local dev token.';

  @override
  String get invalidCredentials => 'Please enter a valid email address.';

  @override
  String get staffOnlyWarning => 'POS/KDS requires a staff account.';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleCashier => 'Cashier';

  @override
  String get roleWaiter => 'Waiter';

  @override
  String get roleBarista => 'Barista';

  @override
  String get roleKitchen => 'Kitchen';

  @override
  String get roleCustomer => 'Customer';

  @override
  String get tabPos => 'POS';

  @override
  String get tabOpenOrders => 'Open Orders';

  @override
  String get tabKds => 'KDS';

  @override
  String get selectOutlet => 'Outlet';

  @override
  String get noOutletsAvailable => 'No active outlets found.';

  @override
  String get allCategories => 'All';

  @override
  String get soldOut86 => '86 / Sold Out';

  @override
  String get dineIn => 'Dine-In';

  @override
  String get pickup => 'Pickup';

  @override
  String get selectTable => 'Table';

  @override
  String get noTableSelected => 'No table';

  @override
  String tableOptionLabel(String code, int capacity) {
    return 'Table $code ($capacity seats)';
  }

  @override
  String get cartTitle => 'Current Order';

  @override
  String get cartEmpty => 'Tap menu items to build an order.';

  @override
  String cartItemCount(int count) {
    return '$count items';
  }

  @override
  String get couponCodeLabel => 'Coupon code (optional)';

  @override
  String get orderNotesLabel => 'Order notes (optional)';

  @override
  String get estimatedSubtotal => 'Est. Subtotal';

  @override
  String get serverPricingNote =>
      'Final discount, tax, and total are computed by the server.';

  @override
  String get submitOrder => 'Submit Order';

  @override
  String get submitAndPay => 'Submit & Pay';

  @override
  String orderCreatedToast(String code) {
    return 'Order $code created.';
  }

  @override
  String get addToOrder => 'Add to Order';

  @override
  String get modifiersTitle => 'Customize Modifiers';

  @override
  String get itemNotesLabel => 'Item note (optional)';

  @override
  String get qtyLabel => 'Quantity';

  @override
  String get clearCart => 'Clear';

  @override
  String get menuEmpty => 'No active menu items available.';

  @override
  String get openOrdersEmpty => 'No orders matching this filter.';

  @override
  String get filterAll => 'All';

  @override
  String get orderStatusPending => 'Pending Payment';

  @override
  String get orderStatusQueued => 'Queued';

  @override
  String get orderStatusPreparing => 'Preparing';

  @override
  String get orderStatusReady => 'Ready';

  @override
  String get orderStatusCompleted => 'Completed';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get payNow => 'Pay Now';

  @override
  String get voidOrder => 'Void';

  @override
  String get managerPinTitle => 'Manager PIN Required';

  @override
  String get managerPinLabel => 'Manager Override PIN';

  @override
  String get reasonLabel => 'Reason';

  @override
  String get pinRequiredError => 'Enter PIN and reason.';

  @override
  String voidSuccess(String code) {
    return 'Order $code voided.';
  }

  @override
  String paymentTitle(String code) {
    return 'Payment — $code';
  }

  @override
  String get subtotalLabel => 'Subtotal';

  @override
  String get discountLabel => 'Discount';

  @override
  String get taxLabel => 'Tax';

  @override
  String get totalDueLabel => 'Total Due';

  @override
  String get remainingDueLabel => 'Remaining';

  @override
  String get addPaymentMethod => 'Add Split Method';

  @override
  String get fillRemaining => 'Fill Remaining';

  @override
  String get removeLeg => 'Remove';

  @override
  String get paymentMethodCash => 'Cash';

  @override
  String get paymentMethodCard => 'Card';

  @override
  String get paymentMethodEwallet => 'E-Wallet / QR';

  @override
  String get paymentMethodStoreCredit => 'Store Credit';

  @override
  String get amountLabel => 'Amount';

  @override
  String get externalRefLabel => 'Reference (optional)';

  @override
  String get capturePayment => 'Capture Payment';

  @override
  String get paymentSuccessTitle => 'Payment Captured';

  @override
  String pointsEarnedMessage(int points) {
    return 'Points earned: $points';
  }

  @override
  String get lowStockAlertsTitle => 'Low-Stock Alerts';

  @override
  String lowStockItemLine(
    String name,
    String sku,
    String qtyAfter,
    String reorder,
  ) {
    return '$name ($sku): $qtyAfter left (reorder at $reorder)';
  }

  @override
  String get cashDrawerOpenBadge => 'Drawer Open';

  @override
  String get cashDrawerClosedBadge => 'Drawer Closed';

  @override
  String get openCashDrawerTitle => 'Open Cash Drawer';

  @override
  String get closeCashDrawerTitle => 'Close Cash Drawer';

  @override
  String get openingFloatLabel => 'Opening Float';

  @override
  String get actualCashLabel => 'Counted Actual Cash';

  @override
  String get expectedCashLabel => 'Expected Cash';

  @override
  String get varianceLabel => 'Variance';

  @override
  String get drawerNotesLabel => 'Notes (optional)';

  @override
  String get openDrawerAction => 'Open Drawer';

  @override
  String get closeDrawerAction => 'Close & Reconcile';

  @override
  String get drawerOpenedSuccess => 'Cash drawer opened.';

  @override
  String drawerClosedSummary(String expected, String actual, String variance) {
    return 'Drawer closed. Expected $expected, Actual $actual, Variance $variance.';
  }

  @override
  String get invalidNumberError => 'Enter a valid non-negative amount.';

  @override
  String get logWasteAction => 'Waste';

  @override
  String get logWasteTitle => 'Log Inventory Waste';

  @override
  String get inventoryItemLabel => 'Inventory Item';

  @override
  String wasteQtyLabel(String unit) {
    return 'Quantity ($unit)';
  }

  @override
  String wasteLoggedSuccess(String name) {
    return 'Waste recorded for $name.';
  }

  @override
  String get noInventoryItems => 'No active inventory items found.';

  @override
  String get kdsStationAll => 'All Stations';

  @override
  String get kdsStationBar => 'Bar';

  @override
  String get kdsStationKitchen => 'Kitchen';

  @override
  String get kdsStationRetail => 'Retail';

  @override
  String get kdsRealtimeLive => 'Realtime Live';

  @override
  String get kdsPollingMode => 'Auto-Poll 10s';

  @override
  String get kdsQueueEmpty => 'All caught up — no active tickets.';

  @override
  String kdsElapsedMinutes(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String get kdsStartPrep => 'Start Prep';

  @override
  String get kdsMarkReady => 'Mark Ready';

  @override
  String get kdsMarkServed => 'Mark Served';

  @override
  String get kdsStatusQueued => 'Queued';

  @override
  String get kdsStatusPreparing => 'Preparing';

  @override
  String get kdsStatusReady => 'Ready';

  @override
  String get kdsStatusServed => 'Served';

  @override
  String kdsOrderPromotedReady(String code) {
    return 'Order $code is now READY!';
  }

  @override
  String get customerLoginTitle => 'Welcome to Ramu';

  @override
  String get customerLoginSubtitle =>
      'Sign in to place orders, earn points, redeem rewards, and book tables.';

  @override
  String get createAccount => 'Create Account';

  @override
  String get switchToSignUp => 'New here? Create an account';

  @override
  String get switchToSignIn => 'Already have an account? Sign in';

  @override
  String get signInRequiredTitle => 'Sign in to continue';

  @override
  String get signInRequiredBody =>
      'Use your Ramu member account to access this feature.';

  @override
  String get customerDevHint =>
      'Supabase is not configured. Tap below to sign in with the seeded dev customer.';

  @override
  String get customerOnlyWarning => 'Please sign in with a customer account.';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get navMenu => 'Menu';

  @override
  String get navPromos => 'Promos';

  @override
  String get navRewards => 'Rewards';

  @override
  String get navOrders => 'Orders';

  @override
  String get navReserve => 'Reserve';

  @override
  String get chooseOutlet => 'Change';

  @override
  String get outletPickerTitle => 'Choose Outlet';

  @override
  String get outletSwitchClearsCart =>
      'Switching outlets clears your current cart.';

  @override
  String get viewCart => 'View Cart';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get selectCoupon => 'Coupon';

  @override
  String get noCouponApplied => 'No coupon';

  @override
  String get placeOrder => 'Place Order';

  @override
  String orderPlacedTitle(String code) {
    return 'Order Placed — $code';
  }

  @override
  String get orderPlacedNote =>
      'Pay at the cashier counter to send your order to the bar & kitchen.';

  @override
  String orderDetailTitle(String code) {
    return 'Order Details — $code';
  }

  @override
  String get orderItemsTitle => 'Items';

  @override
  String get promosTitle => 'Promos & News';

  @override
  String get promosEmpty => 'No active promos at the moment.';

  @override
  String get promoGlobalBadge => 'All Outlets';

  @override
  String get promoOutletBadge => 'This Outlet';

  @override
  String promoValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get loyaltyBalanceLabel => 'Points Balance';

  @override
  String pointsUnit(int points) {
    return '$points pts';
  }

  @override
  String get rewardsCatalogTab => 'Catalog';

  @override
  String get myCouponsTab => 'My Coupons';

  @override
  String get pointsHistoryTab => 'History';

  @override
  String get rewardsEmpty => 'No active rewards right now.';

  @override
  String get redeemAction => 'Redeem';

  @override
  String get redeemConfirmTitle => 'Redeem Reward';

  @override
  String redeemConfirmBody(int points, String name) {
    return 'Spend $points pts for $name?';
  }

  @override
  String redeemSuccessToast(String code) {
    return 'Redeemed! Coupon code: $code';
  }

  @override
  String get insufficientPoints => 'Not enough points';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String stockLeftLabel(int count) {
    return '$count left';
  }

  @override
  String get couponAvailable => 'Available';

  @override
  String get couponUsed => 'Used';

  @override
  String get couponExpired => 'Expired';

  @override
  String couponExpiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String get applyCouponToCart => 'Apply to Cart';

  @override
  String couponAppliedToast(String code) {
    return 'Coupon $code applied to cart.';
  }

  @override
  String get noCouponsYet => 'No coupons redeemed yet.';

  @override
  String get noPointsHistoryYet => 'No points activity yet.';

  @override
  String get ledgerEarn => 'Earned';

  @override
  String get ledgerRedeem => 'Redeemed';

  @override
  String get ledgerExpire => 'Expired';

  @override
  String get ledgerAdjust => 'Adjusted';

  @override
  String get signInForRewardsPrompt =>
      'Sign in to view your points balance, redeem rewards, and manage coupons.';

  @override
  String get myOrdersTitle => 'My Orders';

  @override
  String get myOrdersEmpty => 'You have not placed any orders yet.';

  @override
  String get orderLiveBadge => 'Live Updates';

  @override
  String pointsEarnedTag(int points) {
    return '+$points pts';
  }

  @override
  String get signInForOrdersPrompt => 'Sign in to view and track your orders.';

  @override
  String get reservationsTitle => 'Table Reservations';

  @override
  String get newReservationTitle => 'Book a Table';

  @override
  String get bookTableAction => 'Book Table';

  @override
  String get guestNameLabel => 'Guest Name';

  @override
  String get guestPhoneLabel => 'Phone (optional)';

  @override
  String get partySizeLabel => 'Party Size';

  @override
  String get dateLabel => 'Date';

  @override
  String get timeLabel => 'Time';

  @override
  String get reservationNotesLabel => 'Special requests (optional)';

  @override
  String reservationBookedToast(String name) {
    return 'Reservation requested for $name.';
  }

  @override
  String get noReservationsYet => 'No table reservations yet.';

  @override
  String get resStatusPending => 'Pending';

  @override
  String get resStatusConfirmed => 'Confirmed';

  @override
  String get resStatusSeated => 'Seated';

  @override
  String get resStatusCancelled => 'Cancelled';

  @override
  String get resStatusNoShow => 'No-show';

  @override
  String get guestNameRequired => 'Please enter a guest name.';

  @override
  String get signInForReservationsPrompt =>
      'Sign in to book a table and track your reservations.';
}
