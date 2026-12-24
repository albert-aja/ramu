import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'ramu_localizations_en.dart';
import 'ramu_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of RamuLocalizations
/// returned by `RamuLocalizations.of(context)`.
///
/// Applications need to include `RamuLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/ramu_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: RamuLocalizations.localizationsDelegates,
///   supportedLocales: RamuLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the RamuLocalizations.supportedLocales
/// property.
abstract class RamuLocalizations {
  RamuLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static RamuLocalizations of(BuildContext context) {
    return Localizations.of<RamuLocalizations>(context, RamuLocalizations)!;
  }

  static const LocalizationsDelegate<RamuLocalizations> delegate =
      _RamuLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitleMobile.
  ///
  /// In en, this message translates to:
  /// **'Ramu Customer'**
  String get appTitleMobile;

  /// No description provided for @appTitlePos.
  ///
  /// In en, this message translates to:
  /// **'Ramu POS / KDS'**
  String get appTitlePos;

  /// No description provided for @appTitleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Ramu Back-Office'**
  String get appTitleAdmin;

  /// No description provided for @adminSkeletonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Management Console (Phase 1 Skeleton)'**
  String get adminSkeletonSubtitle;

  /// No description provided for @apiLabel.
  ///
  /// In en, this message translates to:
  /// **'API: {url}'**
  String apiLabel(String url);

  /// No description provided for @supabaseConfigured.
  ///
  /// In en, this message translates to:
  /// **'Supabase: configured'**
  String get supabaseConfigured;

  /// No description provided for @supabaseNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Supabase: not configured (dev mode)'**
  String get supabaseNotConfigured;

  /// No description provided for @healthStatusUp.
  ///
  /// In en, this message translates to:
  /// **'Status: {status} ({service})'**
  String healthStatusUp(String status, String service);

  /// No description provided for @apiOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline / unreachable: {error}'**
  String apiOffline(String error);

  /// No description provided for @refreshHealthCheck.
  ///
  /// In en, this message translates to:
  /// **'Refresh Health Check'**
  String get refreshHealthCheck;

  /// No description provided for @verifyConnection.
  ///
  /// In en, this message translates to:
  /// **'Verify Connection'**
  String get verifyConnection;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get langEnglish;

  /// No description provided for @langIndonesian.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get langIndonesian;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {message}'**
  String errorGeneric(String message);

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Ramu'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your staff account to access POS, Waiter, or KDS.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @devQuickLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Dev Quick Sign-In'**
  String get devQuickLoginTitle;

  /// No description provided for @devQuickLoginHint.
  ///
  /// In en, this message translates to:
  /// **'Supabase is not configured. Tap a seeded account to mint a local dev token.'**
  String get devQuickLoginHint;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get invalidCredentials;

  /// No description provided for @staffOnlyWarning.
  ///
  /// In en, this message translates to:
  /// **'POS/KDS requires a staff account.'**
  String get staffOnlyWarning;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get roleCashier;

  /// No description provided for @roleWaiter.
  ///
  /// In en, this message translates to:
  /// **'Waiter'**
  String get roleWaiter;

  /// No description provided for @roleBarista.
  ///
  /// In en, this message translates to:
  /// **'Barista'**
  String get roleBarista;

  /// No description provided for @roleKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get roleKitchen;

  /// No description provided for @roleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get roleCustomer;

  /// No description provided for @tabPos.
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get tabPos;

  /// No description provided for @tabOpenOrders.
  ///
  /// In en, this message translates to:
  /// **'Open Orders'**
  String get tabOpenOrders;

  /// No description provided for @tabKds.
  ///
  /// In en, this message translates to:
  /// **'KDS'**
  String get tabKds;

  /// No description provided for @selectOutlet.
  ///
  /// In en, this message translates to:
  /// **'Outlet'**
  String get selectOutlet;

  /// No description provided for @noOutletsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No active outlets found.'**
  String get noOutletsAvailable;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @soldOut86.
  ///
  /// In en, this message translates to:
  /// **'86 / Sold Out'**
  String get soldOut86;

  /// No description provided for @dineIn.
  ///
  /// In en, this message translates to:
  /// **'Dine-In'**
  String get dineIn;

  /// No description provided for @pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickup;

  /// No description provided for @selectTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get selectTable;

  /// No description provided for @noTableSelected.
  ///
  /// In en, this message translates to:
  /// **'No table'**
  String get noTableSelected;

  /// No description provided for @tableOptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Table {code} ({capacity} seats)'**
  String tableOptionLabel(String code, int capacity);

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Current Order'**
  String get cartTitle;

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap menu items to build an order.'**
  String get cartEmpty;

  /// No description provided for @cartItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String cartItemCount(int count);

  /// No description provided for @couponCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Coupon code (optional)'**
  String get couponCodeLabel;

  /// No description provided for @orderNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Order notes (optional)'**
  String get orderNotesLabel;

  /// No description provided for @estimatedSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Est. Subtotal'**
  String get estimatedSubtotal;

  /// No description provided for @serverPricingNote.
  ///
  /// In en, this message translates to:
  /// **'Final discount, tax, and total are computed by the server.'**
  String get serverPricingNote;

  /// No description provided for @submitOrder.
  ///
  /// In en, this message translates to:
  /// **'Submit Order'**
  String get submitOrder;

  /// No description provided for @submitAndPay.
  ///
  /// In en, this message translates to:
  /// **'Submit & Pay'**
  String get submitAndPay;

  /// No description provided for @orderCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Order {code} created.'**
  String orderCreatedToast(String code);

  /// No description provided for @addToOrder.
  ///
  /// In en, this message translates to:
  /// **'Add to Order'**
  String get addToOrder;

  /// No description provided for @modifiersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize Modifiers'**
  String get modifiersTitle;

  /// No description provided for @itemNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Item note (optional)'**
  String get itemNotesLabel;

  /// No description provided for @qtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get qtyLabel;

  /// No description provided for @clearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearCart;

  /// No description provided for @menuEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active menu items available.'**
  String get menuEmpty;

  /// No description provided for @openOrdersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No orders matching this filter.'**
  String get openOrdersEmpty;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @orderStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending Payment'**
  String get orderStatusPending;

  /// No description provided for @orderStatusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get orderStatusQueued;

  /// No description provided for @orderStatusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get orderStatusPreparing;

  /// No description provided for @orderStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get orderStatusReady;

  /// No description provided for @orderStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderStatusCompleted;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay Now'**
  String get payNow;

  /// No description provided for @voidOrder.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get voidOrder;

  /// No description provided for @managerPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Manager PIN Required'**
  String get managerPinTitle;

  /// No description provided for @managerPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Manager Override PIN'**
  String get managerPinLabel;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reasonLabel;

  /// No description provided for @pinRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN and reason.'**
  String get pinRequiredError;

  /// No description provided for @voidSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order {code} voided.'**
  String voidSuccess(String code);

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment — {code}'**
  String paymentTitle(String code);

  /// No description provided for @subtotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotalLabel;

  /// No description provided for @discountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discountLabel;

  /// No description provided for @taxLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get taxLabel;

  /// No description provided for @totalDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Due'**
  String get totalDueLabel;

  /// No description provided for @remainingDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remainingDueLabel;

  /// No description provided for @addPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Add Split Method'**
  String get addPaymentMethod;

  /// No description provided for @fillRemaining.
  ///
  /// In en, this message translates to:
  /// **'Fill Remaining'**
  String get fillRemaining;

  /// No description provided for @removeLeg.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeLeg;

  /// No description provided for @paymentMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentMethodCash;

  /// No description provided for @paymentMethodCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get paymentMethodCard;

  /// No description provided for @paymentMethodEwallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet / QR'**
  String get paymentMethodEwallet;

  /// No description provided for @paymentMethodStoreCredit.
  ///
  /// In en, this message translates to:
  /// **'Store Credit'**
  String get paymentMethodStoreCredit;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @externalRefLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference (optional)'**
  String get externalRefLabel;

  /// No description provided for @capturePayment.
  ///
  /// In en, this message translates to:
  /// **'Capture Payment'**
  String get capturePayment;

  /// No description provided for @paymentSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Captured'**
  String get paymentSuccessTitle;

  /// No description provided for @pointsEarnedMessage.
  ///
  /// In en, this message translates to:
  /// **'Points earned: {points}'**
  String pointsEarnedMessage(int points);

  /// No description provided for @lowStockAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Low-Stock Alerts'**
  String get lowStockAlertsTitle;

  /// No description provided for @lowStockItemLine.
  ///
  /// In en, this message translates to:
  /// **'{name} ({sku}): {qtyAfter} left (reorder at {reorder})'**
  String lowStockItemLine(
    String name,
    String sku,
    String qtyAfter,
    String reorder,
  );

  /// No description provided for @cashDrawerOpenBadge.
  ///
  /// In en, this message translates to:
  /// **'Drawer Open'**
  String get cashDrawerOpenBadge;

  /// No description provided for @cashDrawerClosedBadge.
  ///
  /// In en, this message translates to:
  /// **'Drawer Closed'**
  String get cashDrawerClosedBadge;

  /// No description provided for @openCashDrawerTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Cash Drawer'**
  String get openCashDrawerTitle;

  /// No description provided for @closeCashDrawerTitle.
  ///
  /// In en, this message translates to:
  /// **'Close Cash Drawer'**
  String get closeCashDrawerTitle;

  /// No description provided for @openingFloatLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening Float'**
  String get openingFloatLabel;

  /// No description provided for @actualCashLabel.
  ///
  /// In en, this message translates to:
  /// **'Counted Actual Cash'**
  String get actualCashLabel;

  /// No description provided for @expectedCashLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected Cash'**
  String get expectedCashLabel;

  /// No description provided for @varianceLabel.
  ///
  /// In en, this message translates to:
  /// **'Variance'**
  String get varianceLabel;

  /// No description provided for @drawerNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get drawerNotesLabel;

  /// No description provided for @openDrawerAction.
  ///
  /// In en, this message translates to:
  /// **'Open Drawer'**
  String get openDrawerAction;

  /// No description provided for @closeDrawerAction.
  ///
  /// In en, this message translates to:
  /// **'Close & Reconcile'**
  String get closeDrawerAction;

  /// No description provided for @drawerOpenedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cash drawer opened.'**
  String get drawerOpenedSuccess;

  /// No description provided for @drawerClosedSummary.
  ///
  /// In en, this message translates to:
  /// **'Drawer closed. Expected {expected}, Actual {actual}, Variance {variance}.'**
  String drawerClosedSummary(String expected, String actual, String variance);

  /// No description provided for @invalidNumberError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative amount.'**
  String get invalidNumberError;

  /// No description provided for @logWasteAction.
  ///
  /// In en, this message translates to:
  /// **'Waste'**
  String get logWasteAction;

  /// No description provided for @logWasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Inventory Waste'**
  String get logWasteTitle;

  /// No description provided for @inventoryItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Inventory Item'**
  String get inventoryItemLabel;

  /// No description provided for @wasteQtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity ({unit})'**
  String wasteQtyLabel(String unit);

  /// No description provided for @wasteLoggedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Waste recorded for {name}.'**
  String wasteLoggedSuccess(String name);

  /// No description provided for @noInventoryItems.
  ///
  /// In en, this message translates to:
  /// **'No active inventory items found.'**
  String get noInventoryItems;

  /// No description provided for @kdsStationAll.
  ///
  /// In en, this message translates to:
  /// **'All Stations'**
  String get kdsStationAll;

  /// No description provided for @kdsStationBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get kdsStationBar;

  /// No description provided for @kdsStationKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get kdsStationKitchen;

  /// No description provided for @kdsStationRetail.
  ///
  /// In en, this message translates to:
  /// **'Retail'**
  String get kdsStationRetail;

  /// No description provided for @kdsRealtimeLive.
  ///
  /// In en, this message translates to:
  /// **'Realtime Live'**
  String get kdsRealtimeLive;

  /// No description provided for @kdsPollingMode.
  ///
  /// In en, this message translates to:
  /// **'Auto-Poll 10s'**
  String get kdsPollingMode;

  /// No description provided for @kdsQueueEmpty.
  ///
  /// In en, this message translates to:
  /// **'All caught up — no active tickets.'**
  String get kdsQueueEmpty;

  /// No description provided for @kdsElapsedMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String kdsElapsedMinutes(int minutes);

  /// No description provided for @kdsStartPrep.
  ///
  /// In en, this message translates to:
  /// **'Start Prep'**
  String get kdsStartPrep;

  /// No description provided for @kdsMarkReady.
  ///
  /// In en, this message translates to:
  /// **'Mark Ready'**
  String get kdsMarkReady;

  /// No description provided for @kdsMarkServed.
  ///
  /// In en, this message translates to:
  /// **'Mark Served'**
  String get kdsMarkServed;

  /// No description provided for @kdsStatusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get kdsStatusQueued;

  /// No description provided for @kdsStatusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get kdsStatusPreparing;

  /// No description provided for @kdsStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get kdsStatusReady;

  /// No description provided for @kdsStatusServed.
  ///
  /// In en, this message translates to:
  /// **'Served'**
  String get kdsStatusServed;

  /// No description provided for @kdsOrderPromotedReady.
  ///
  /// In en, this message translates to:
  /// **'Order {code} is now READY!'**
  String kdsOrderPromotedReady(String code);

  /// No description provided for @customerLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Ramu'**
  String get customerLoginTitle;

  /// No description provided for @customerLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to place orders, earn points, redeem rewards, and book tables.'**
  String get customerLoginSubtitle;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @switchToSignUp.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get switchToSignUp;

  /// No description provided for @switchToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get switchToSignIn;

  /// No description provided for @signInRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get signInRequiredTitle;

  /// No description provided for @signInRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Use your Ramu member account to access this feature.'**
  String get signInRequiredBody;

  /// No description provided for @customerDevHint.
  ///
  /// In en, this message translates to:
  /// **'Supabase is not configured. Tap below to sign in with the seeded dev customer.'**
  String get customerDevHint;

  /// No description provided for @customerOnlyWarning.
  ///
  /// In en, this message translates to:
  /// **'Please sign in with a customer account.'**
  String get customerOnlyWarning;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// No description provided for @navMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @navPromos.
  ///
  /// In en, this message translates to:
  /// **'Promos'**
  String get navPromos;

  /// No description provided for @navRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get navRewards;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navReserve.
  ///
  /// In en, this message translates to:
  /// **'Reserve'**
  String get navReserve;

  /// No description provided for @chooseOutlet.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get chooseOutlet;

  /// No description provided for @outletPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Outlet'**
  String get outletPickerTitle;

  /// No description provided for @outletSwitchClearsCart.
  ///
  /// In en, this message translates to:
  /// **'Switching outlets clears your current cart.'**
  String get outletSwitchClearsCart;

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View Cart'**
  String get viewCart;

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// No description provided for @selectCoupon.
  ///
  /// In en, this message translates to:
  /// **'Coupon'**
  String get selectCoupon;

  /// No description provided for @noCouponApplied.
  ///
  /// In en, this message translates to:
  /// **'No coupon'**
  String get noCouponApplied;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place Order'**
  String get placeOrder;

  /// No description provided for @orderPlacedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Placed — {code}'**
  String orderPlacedTitle(String code);

  /// No description provided for @orderPlacedNote.
  ///
  /// In en, this message translates to:
  /// **'Pay at the cashier counter to send your order to the bar & kitchen.'**
  String get orderPlacedNote;

  /// No description provided for @orderDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Details — {code}'**
  String orderDetailTitle(String code);

  /// No description provided for @orderItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get orderItemsTitle;

  /// No description provided for @promosTitle.
  ///
  /// In en, this message translates to:
  /// **'Promos & News'**
  String get promosTitle;

  /// No description provided for @promosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active promos at the moment.'**
  String get promosEmpty;

  /// No description provided for @promoGlobalBadge.
  ///
  /// In en, this message translates to:
  /// **'All Outlets'**
  String get promoGlobalBadge;

  /// No description provided for @promoOutletBadge.
  ///
  /// In en, this message translates to:
  /// **'This Outlet'**
  String get promoOutletBadge;

  /// No description provided for @promoValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String promoValidUntil(String date);

  /// No description provided for @loyaltyBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Points Balance'**
  String get loyaltyBalanceLabel;

  /// No description provided for @pointsUnit.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String pointsUnit(int points);

  /// No description provided for @rewardsCatalogTab.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get rewardsCatalogTab;

  /// No description provided for @myCouponsTab.
  ///
  /// In en, this message translates to:
  /// **'My Coupons'**
  String get myCouponsTab;

  /// No description provided for @pointsHistoryTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get pointsHistoryTab;

  /// No description provided for @rewardsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active rewards right now.'**
  String get rewardsEmpty;

  /// No description provided for @redeemAction.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get redeemAction;

  /// No description provided for @redeemConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Redeem Reward'**
  String get redeemConfirmTitle;

  /// No description provided for @redeemConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Spend {points} pts for {name}?'**
  String redeemConfirmBody(int points, String name);

  /// No description provided for @redeemSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Redeemed! Coupon code: {code}'**
  String redeemSuccessToast(String code);

  /// No description provided for @insufficientPoints.
  ///
  /// In en, this message translates to:
  /// **'Not enough points'**
  String get insufficientPoints;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @stockLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String stockLeftLabel(int count);

  /// No description provided for @couponAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get couponAvailable;

  /// No description provided for @couponUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get couponUsed;

  /// No description provided for @couponExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get couponExpired;

  /// No description provided for @couponExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String couponExpiresOn(String date);

  /// No description provided for @applyCouponToCart.
  ///
  /// In en, this message translates to:
  /// **'Apply to Cart'**
  String get applyCouponToCart;

  /// No description provided for @couponAppliedToast.
  ///
  /// In en, this message translates to:
  /// **'Coupon {code} applied to cart.'**
  String couponAppliedToast(String code);

  /// No description provided for @noCouponsYet.
  ///
  /// In en, this message translates to:
  /// **'No coupons redeemed yet.'**
  String get noCouponsYet;

  /// No description provided for @noPointsHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No points activity yet.'**
  String get noPointsHistoryYet;

  /// No description provided for @ledgerEarn.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get ledgerEarn;

  /// No description provided for @ledgerRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeemed'**
  String get ledgerRedeem;

  /// No description provided for @ledgerExpire.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get ledgerExpire;

  /// No description provided for @ledgerAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjusted'**
  String get ledgerAdjust;

  /// No description provided for @signInForRewardsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your points balance, redeem rewards, and manage coupons.'**
  String get signInForRewardsPrompt;

  /// No description provided for @myOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrdersTitle;

  /// No description provided for @myOrdersEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not placed any orders yet.'**
  String get myOrdersEmpty;

  /// No description provided for @orderLiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Live Updates'**
  String get orderLiveBadge;

  /// No description provided for @pointsEarnedTag.
  ///
  /// In en, this message translates to:
  /// **'+{points} pts'**
  String pointsEarnedTag(int points);

  /// No description provided for @signInForOrdersPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view and track your orders.'**
  String get signInForOrdersPrompt;

  /// No description provided for @reservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Table Reservations'**
  String get reservationsTitle;

  /// No description provided for @newReservationTitle.
  ///
  /// In en, this message translates to:
  /// **'Book a Table'**
  String get newReservationTitle;

  /// No description provided for @bookTableAction.
  ///
  /// In en, this message translates to:
  /// **'Book Table'**
  String get bookTableAction;

  /// No description provided for @guestNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Guest Name'**
  String get guestNameLabel;

  /// No description provided for @guestPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get guestPhoneLabel;

  /// No description provided for @partySizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Party Size'**
  String get partySizeLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @reservationNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Special requests (optional)'**
  String get reservationNotesLabel;

  /// No description provided for @reservationBookedToast.
  ///
  /// In en, this message translates to:
  /// **'Reservation requested for {name}.'**
  String reservationBookedToast(String name);

  /// No description provided for @noReservationsYet.
  ///
  /// In en, this message translates to:
  /// **'No table reservations yet.'**
  String get noReservationsYet;

  /// No description provided for @resStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get resStatusPending;

  /// No description provided for @resStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get resStatusConfirmed;

  /// No description provided for @resStatusSeated.
  ///
  /// In en, this message translates to:
  /// **'Seated'**
  String get resStatusSeated;

  /// No description provided for @resStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get resStatusCancelled;

  /// No description provided for @resStatusNoShow.
  ///
  /// In en, this message translates to:
  /// **'No-show'**
  String get resStatusNoShow;

  /// No description provided for @guestNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a guest name.'**
  String get guestNameRequired;

  /// No description provided for @signInForReservationsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to book a table and track your reservations.'**
  String get signInForReservationsPrompt;

  /// No description provided for @adminLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with an Owner or Manager account to access the back-office.'**
  String get adminLoginSubtitle;

  /// No description provided for @adminOnlyWarning.
  ///
  /// In en, this message translates to:
  /// **'Back-office requires an Owner or Manager account.'**
  String get adminOnlyWarning;

  /// No description provided for @allOutlets.
  ///
  /// In en, this message translates to:
  /// **'All Outlets'**
  String get allOutlets;

  /// No description provided for @adminNavFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get adminNavFinance;

  /// No description provided for @adminNavInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get adminNavInventory;

  /// No description provided for @adminNavMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu & 86'**
  String get adminNavMenu;

  /// No description provided for @adminNavHr.
  ///
  /// In en, this message translates to:
  /// **'HR & Shifts'**
  String get adminNavHr;

  /// No description provided for @adminNavPromos.
  ///
  /// In en, this message translates to:
  /// **'Promos'**
  String get adminNavPromos;

  /// No description provided for @adminNavAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit Logs'**
  String get adminNavAudit;

  /// No description provided for @totalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncome;

  /// No description provided for @totalExpense.
  ///
  /// In en, this message translates to:
  /// **'Total Expense'**
  String get totalExpense;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get netProfit;

  /// No description provided for @pnlBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Category Breakdown'**
  String get pnlBreakdownTitle;

  /// No description provided for @pnlEmpty.
  ///
  /// In en, this message translates to:
  /// **'No ledger entries in this date range.'**
  String get pnlEmpty;

  /// No description provided for @ledgerTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance Ledger'**
  String get ledgerTitle;

  /// No description provided for @addLedgerEntry.
  ///
  /// In en, this message translates to:
  /// **'Add Entry'**
  String get addLedgerEntry;

  /// No description provided for @entryTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get entryTypeIncome;

  /// No description provided for @entryTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get entryTypeExpense;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @entryRecordedToast.
  ///
  /// In en, this message translates to:
  /// **'Ledger entry recorded.'**
  String get entryRecordedToast;

  /// No description provided for @fromDateLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromDateLabel;

  /// No description provided for @toDateLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toDateLabel;

  /// No description provided for @invTabStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get invTabStock;

  /// No description provided for @invTabRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get invTabRecipes;

  /// No description provided for @invTabPos.
  ///
  /// In en, this message translates to:
  /// **'Purchase Orders'**
  String get invTabPos;

  /// No description provided for @invTabTransfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get invTabTransfers;

  /// No description provided for @lowStockBadge.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get lowStockBadge;

  /// No description provided for @inStockBadge.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get inStockBadge;

  /// No description provided for @adjustStockAction.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjustStockAction;

  /// No description provided for @adjustStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Manual Stock Adjustment'**
  String get adjustStockTitle;

  /// No description provided for @qtyDeltaLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty Delta (+/-)'**
  String get qtyDeltaLabel;

  /// No description provided for @stockAdjustedToast.
  ///
  /// In en, this message translates to:
  /// **'Stock adjusted for {name}.'**
  String stockAdjustedToast(String name);

  /// No description provided for @addInventoryItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get addInventoryItem;

  /// No description provided for @skuLabel.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get skuLabel;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @itemTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get itemTypeLabel;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @reorderPointLabel.
  ///
  /// In en, this message translates to:
  /// **'Reorder Point'**
  String get reorderPointLabel;

  /// No description provided for @unitCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit Cost'**
  String get unitCostLabel;

  /// No description provided for @itemCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Created {name}.'**
  String itemCreatedToast(String name);

  /// No description provided for @selectMenuItem.
  ///
  /// In en, this message translates to:
  /// **'Menu Item'**
  String get selectMenuItem;

  /// No description provided for @addRecipeAction.
  ///
  /// In en, this message translates to:
  /// **'Add Ingredient'**
  String get addRecipeAction;

  /// No description provided for @qtyRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty Required'**
  String get qtyRequiredLabel;

  /// No description provided for @recipesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recipe ingredients linked yet.'**
  String get recipesEmpty;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @addSupplierAction.
  ///
  /// In en, this message translates to:
  /// **'Add Supplier'**
  String get addSupplierAction;

  /// No description provided for @supplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierLabel;

  /// No description provided for @contactNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Name'**
  String get contactNameLabel;

  /// No description provided for @createPoAction.
  ///
  /// In en, this message translates to:
  /// **'Create PO'**
  String get createPoAction;

  /// No description provided for @qtyOrderedLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty Ordered'**
  String get qtyOrderedLabel;

  /// No description provided for @receiveAction.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receiveAction;

  /// No description provided for @poEmpty.
  ///
  /// In en, this message translates to:
  /// **'No purchase orders yet.'**
  String get poEmpty;

  /// No description provided for @poReceivedToast.
  ///
  /// In en, this message translates to:
  /// **'PO {number} received.'**
  String poReceivedToast(String number);

  /// No description provided for @createTransferAction.
  ///
  /// In en, this message translates to:
  /// **'Create Transfer'**
  String get createTransferAction;

  /// No description provided for @fromOutletLabel.
  ///
  /// In en, this message translates to:
  /// **'From Outlet'**
  String get fromOutletLabel;

  /// No description provided for @toOutletLabel.
  ///
  /// In en, this message translates to:
  /// **'To Outlet'**
  String get toOutletLabel;

  /// No description provided for @shipAction.
  ///
  /// In en, this message translates to:
  /// **'Ship'**
  String get shipAction;

  /// No description provided for @transfersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stock transfers yet.'**
  String get transfersEmpty;

  /// No description provided for @sameOutletError.
  ///
  /// In en, this message translates to:
  /// **'Source and destination outlets must differ.'**
  String get sameOutletError;

  /// No description provided for @needTwoOutletsError.
  ///
  /// In en, this message translates to:
  /// **'At least two outlets are required for transfers.'**
  String get needTwoOutletsError;

  /// No description provided for @availableToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availableToggleLabel;

  /// No description provided for @priceOverrideLabel.
  ///
  /// In en, this message translates to:
  /// **'Price Override'**
  String get priceOverrideLabel;

  /// No description provided for @clearOverrideAction.
  ///
  /// In en, this message translates to:
  /// **'Clear Override'**
  String get clearOverrideAction;

  /// No description provided for @addMenuItemAction.
  ///
  /// In en, this message translates to:
  /// **'Add Menu Item'**
  String get addMenuItemAction;

  /// No description provided for @basePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Base Price'**
  String get basePriceLabel;

  /// No description provided for @overrideUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Availability / price updated.'**
  String get overrideUpdatedToast;

  /// No description provided for @hrTabStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get hrTabStaff;

  /// No description provided for @hrTabShifts.
  ///
  /// In en, this message translates to:
  /// **'Shifts'**
  String get hrTabShifts;

  /// No description provided for @addStaffAction.
  ///
  /// In en, this message translates to:
  /// **'Add Staff'**
  String get addStaffAction;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @payTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pay Type'**
  String get payTypeLabel;

  /// No description provided for @payRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Pay Rate'**
  String get payRateLabel;

  /// No description provided for @optionalPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Override PIN (optional, 4-12 digits)'**
  String get optionalPinLabel;

  /// No description provided for @pinConfiguredBadge.
  ///
  /// In en, this message translates to:
  /// **'PIN Set'**
  String get pinConfiguredBadge;

  /// No description provided for @scheduleShiftAction.
  ///
  /// In en, this message translates to:
  /// **'Schedule Shift'**
  String get scheduleShiftAction;

  /// No description provided for @selectStaffLabel.
  ///
  /// In en, this message translates to:
  /// **'Staff Member'**
  String get selectStaffLabel;

  /// No description provided for @clockInAction.
  ///
  /// In en, this message translates to:
  /// **'Clock In'**
  String get clockInAction;

  /// No description provided for @clockOutAction.
  ///
  /// In en, this message translates to:
  /// **'Clock Out'**
  String get clockOutAction;

  /// No description provided for @shiftsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shifts scheduled.'**
  String get shiftsEmpty;

  /// No description provided for @staffEmpty.
  ///
  /// In en, this message translates to:
  /// **'No staff found.'**
  String get staffEmpty;

  /// No description provided for @promosTab.
  ///
  /// In en, this message translates to:
  /// **'Promos'**
  String get promosTab;

  /// No description provided for @rewardsTab.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewardsTab;

  /// No description provided for @addPromoAction.
  ///
  /// In en, this message translates to:
  /// **'Add Promo'**
  String get addPromoAction;

  /// No description provided for @promoTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get promoTitleLabel;

  /// No description provided for @promoBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get promoBodyLabel;

  /// No description provided for @globalPromoToggle.
  ///
  /// In en, this message translates to:
  /// **'Global (all outlets)'**
  String get globalPromoToggle;

  /// No description provided for @addRewardAction.
  ///
  /// In en, this message translates to:
  /// **'Add Reward'**
  String get addRewardAction;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @rewardTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reward Type'**
  String get rewardTypeLabel;

  /// No description provided for @pointsCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Points Cost'**
  String get pointsCostLabel;

  /// No description provided for @discountValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount Value'**
  String get discountValueLabel;

  /// No description provided for @stockLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock Limit (optional)'**
  String get stockLimitLabel;

  /// No description provided for @auditActionFilter.
  ///
  /// In en, this message translates to:
  /// **'Action filter'**
  String get auditActionFilter;

  /// No description provided for @auditEntityFilter.
  ///
  /// In en, this message translates to:
  /// **'Entity filter'**
  String get auditEntityFilter;

  /// No description provided for @auditEmpty.
  ///
  /// In en, this message translates to:
  /// **'No audit logs found.'**
  String get auditEmpty;

  /// No description provided for @tableQrAction.
  ///
  /// In en, this message translates to:
  /// **'Table QR'**
  String get tableQrAction;

  /// No description provided for @tableQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan or Enter Table QR'**
  String get tableQrTitle;

  /// No description provided for @tableQrHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the QR token on your table stand to order dine-in without signing in.'**
  String get tableQrHint;

  /// No description provided for @tableQrTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Table QR Token'**
  String get tableQrTokenLabel;

  /// No description provided for @tableQrConnect.
  ///
  /// In en, this message translates to:
  /// **'Start Table Order'**
  String get tableQrConnect;

  /// No description provided for @tableQrActiveBanner.
  ///
  /// In en, this message translates to:
  /// **'Table {tableCode} • {outletName}'**
  String tableQrActiveBanner(String tableCode, String outletName);

  /// No description provided for @tableQrLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get tableQrLeave;

  /// No description provided for @tableQrInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Table QR token not found or inactive.'**
  String get tableQrInvalidError;

  /// No description provided for @tableQrGuestNote.
  ///
  /// In en, this message translates to:
  /// **'Ordering for dine-in via Table QR — no sign-in required.'**
  String get tableQrGuestNote;

  /// No description provided for @pickupBoardTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Pickup Status'**
  String get pickupBoardTitle;

  /// No description provided for @pickupBoardLaunchAction.
  ///
  /// In en, this message translates to:
  /// **'Pickup Board'**
  String get pickupBoardLaunchAction;

  /// No description provided for @pickupPreparingColumn.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get pickupPreparingColumn;

  /// No description provided for @pickupReadyColumn.
  ///
  /// In en, this message translates to:
  /// **'Ready for Pickup'**
  String get pickupReadyColumn;

  /// No description provided for @pickupEmptyPreparing.
  ///
  /// In en, this message translates to:
  /// **'No orders in preparation right now.'**
  String get pickupEmptyPreparing;

  /// No description provided for @pickupEmptyReady.
  ///
  /// In en, this message translates to:
  /// **'No orders waiting for pickup yet.'**
  String get pickupEmptyReady;

  /// No description provided for @pickupReadyBannerNote.
  ///
  /// In en, this message translates to:
  /// **'Please show your ticket number at the counter.'**
  String get pickupReadyBannerNote;

  /// No description provided for @tableQrOpenCameraAction.
  ///
  /// In en, this message translates to:
  /// **'Scan QR with Camera'**
  String get tableQrOpenCameraAction;

  /// No description provided for @tableQrCloseCameraAction.
  ///
  /// In en, this message translates to:
  /// **'Close Camera'**
  String get tableQrCloseCameraAction;

  /// No description provided for @tableQrCameraHint.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the QR code on your table stand.'**
  String get tableQrCameraHint;

  /// No description provided for @tableQrCameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission denied. Enter the table token below instead.'**
  String get tableQrCameraPermissionDenied;

  /// No description provided for @tableQrCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera scanner is unavailable on this device. Enter the table token below instead.'**
  String get tableQrCameraUnavailable;

  /// No description provided for @tableQrToggleTorch.
  ///
  /// In en, this message translates to:
  /// **'Toggle flashlight'**
  String get tableQrToggleTorch;

  /// No description provided for @tableQrSwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get tableQrSwitchCamera;

  /// No description provided for @tableQrScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan Again'**
  String get tableQrScanAgain;

  /// No description provided for @financeTabPnl.
  ///
  /// In en, this message translates to:
  /// **'Profit & Loss'**
  String get financeTabPnl;

  /// No description provided for @financeTabPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get financeTabPerformance;

  /// No description provided for @perfHeatmapTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales by Day and Hour'**
  String get perfHeatmapTitle;

  /// No description provided for @perfTopItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Top Items'**
  String get perfTopItemsTitle;

  /// No description provided for @perfTopItemsHint.
  ///
  /// In en, this message translates to:
  /// **'Ranked by quantity sold. Amounts are before discount and tax.'**
  String get perfTopItemsHint;

  /// No description provided for @perfStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff Productivity'**
  String get perfStaffTitle;

  /// No description provided for @perfStaffColumn.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get perfStaffColumn;

  /// No description provided for @perfOrdersColumn.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get perfOrdersColumn;

  /// No description provided for @perfSalesColumn.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get perfSalesColumn;

  /// No description provided for @perfHoursColumn.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get perfHoursColumn;

  /// No description provided for @perfPerHourColumn.
  ///
  /// In en, this message translates to:
  /// **'Sales / Hour'**
  String get perfPerHourColumn;

  /// No description provided for @perfEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sales or shifts in this date range.'**
  String get perfEmpty;

  /// No description provided for @perfLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get perfLow;

  /// No description provided for @perfHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get perfHigh;

  /// No description provided for @weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySun;

  /// No description provided for @perfCellTooltip.
  ///
  /// In en, this message translates to:
  /// **'{day} {hour}:00 · {sales} · {count} orders'**
  String perfCellTooltip(String day, String hour, String sales, int count);

  /// No description provided for @perfQtySold.
  ///
  /// In en, this message translates to:
  /// **'{qty} sold'**
  String perfQtySold(int qty);

  /// No description provided for @soldOutToday.
  ///
  /// In en, this message translates to:
  /// **'Sold out today'**
  String get soldOutToday;

  /// No description provided for @portionsLeftToday.
  ///
  /// In en, this message translates to:
  /// **'{count} left today'**
  String portionsLeftToday(int count);

  /// No description provided for @dailyCapAction.
  ///
  /// In en, this message translates to:
  /// **'Daily cap'**
  String get dailyCapAction;

  /// No description provided for @dailyCapFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Portions left to sell today'**
  String get dailyCapFieldLabel;

  /// No description provided for @dailyCapRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove cap'**
  String get dailyCapRemoveAction;

  /// No description provided for @dailyCapUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Daily cap updated'**
  String get dailyCapUpdatedToast;

  /// No description provided for @dailyLimitReachedError.
  ///
  /// In en, this message translates to:
  /// **'Not enough portions left today. Menu refreshed.'**
  String get dailyLimitReachedError;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'What would you like today?'**
  String get homeHeadline;

  /// No description provided for @menuSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search food and drinks'**
  String get menuSearchHint;

  /// No description provided for @menuNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search.'**
  String get menuNoMatch;
}

class _RamuLocalizationsDelegate
    extends LocalizationsDelegate<RamuLocalizations> {
  const _RamuLocalizationsDelegate();

  @override
  Future<RamuLocalizations> load(Locale locale) {
    return SynchronousFuture<RamuLocalizations>(
      lookupRamuLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_RamuLocalizationsDelegate old) => false;
}

RamuLocalizations lookupRamuLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return RamuLocalizationsEn();
    case 'id':
      return RamuLocalizationsId();
  }

  throw FlutterError(
    'RamuLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
