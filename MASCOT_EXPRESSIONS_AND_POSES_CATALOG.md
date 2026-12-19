# Mascot Expressions & Poses Catalog — Ramu

Catalog of recommended mascot expressions and poses aligned with implemented Ramu screens and user flows (updated after every feature).

---

## Ramu Cat Mascot Cast (Colors & Patterns)

Visual style matches `assets/mascot.jpeg` (espresso-brown `#352319` monoline outlines, chubby craft-cafe proportions, flat muted warm colors on `#F6F3EB` cream canvas).

| Cat Variant | Slug | Coat Color & Pattern | Apron Color | Primary Roles |
|---|---|---|---|---|
| **Calico** | `calico` | Cream-white fur with soft caramel-orange & espresso-brown patches | Muted sage green | Barista, KDS, Welcome, Guest greeting |
| **Orange Ginger Tabby** | `ginger_tabby` | Honey-ginger / terracotta with darker tabby stripes (`M` forehead, ringed tail) & cream muzzle/belly | Espresso brown | Cashier, Host, Table QR, Checkout |
| **Tuxedo Black-and-White** | `tuxedo` | Charcoal-espresso black fur with crisp cream chest bib, muzzle & paws; round espresso-rimmed glasses | Warm latte beige | Manager, Owner, Finance, Auditor |
| **Siamese Cream-Point** | `siamese` | Oat-cream body with toasted chocolate-brown ears, face mask, paws & tail tip | Terracotta / rust | Kitchen chef, Prep, 86 / Sold Out, Host |
| **Blue-Gray Tabby** | `gray_tabby` | Slate-gray / warm silver fur with darker gray tabby stripes & cream chest | Warm kraft tan | Inventory, Transfer/Delivery, Offline/Sync |
| **Tortoiseshell** | `tortie` | Marbled cinnamon, golden-caramel & cocoa-brown patches with small cream chin | Muted olive sage | Rewards, Loyalty, Promos |

## Generated Mascot Assets (`assets/mascots/` & `clients/packages/ramu_core/assets/mascots/`)

10 of 24 planned assets generated in 1:1 square JPEG (all locale-neutral except universal `86` chalk sign and QR pattern). On retry, `11_tuxedo_manager_pin_lock.jpg` succeeded before `10_siamese_kitchen_preparing` hit `HTTP 429 RESOURCE_EXHAUSTED: You have exhausted your capacity on this model. Your quota will reset after 4h46m16s.`

| File | Cat Variant | UI Moment | Size |
|---|---|---|---|
| `01_calico_barista_welcome.jpg` | Calico | Staff/Customer welcome & barista greeting | 572 KB |
| `02_ginger_tabby_cashier_success.jpg` | Orange Ginger Tabby | Payment captured success & receipt stars | 639 KB |
| `03_tuxedo_manager_finance.jpg` | Tuxedo (glasses) | Finance P&L positive net profit chart | 494 KB |
| `04_siamese_kitchen_soldout.jpg` | Siamese Cream-Point | Menu item `86` / Sold Out empty tray | 503 KB |
| `05_gray_tabby_inventory_alert.jpg` | Blue-Gray Tabby | Low-stock beans jar & inventory clipboard alert | 570 KB |
| `06_tortie_rewards_celebrate.jpg` | Tortoiseshell | Reward redeemed celebration & voucher stars | 535 KB |
| `07_ensemble_cat_crew_banner.jpg` | All 6 Cats | Group hero crew banner behind wooden pour-over bar | 597 KB |
| `08_calico_barista_kds_ready.jpg` | Calico | KDS / Pickup Board order ready service bell | 566 KB |
| `09_ginger_tabby_host_table_qr.jpg` | Orange Ginger Tabby | Table QR dine-in host with wooden A-frame QR tent | 523 KB |
| `11_tuxedo_manager_pin_lock.jpg` | Tuxedo (glasses) | Manager override PIN padlock & clipboard | 532 KB |

Remaining queued poses (`10`, `12`–`24`) currently alias to the closest existing bundled asset inside `RamuMascotPose` (`ramu_core`) and await image-generation quota reset.

## Flutter UI Integration Map

Shared widgets exported by `ramu_core` (`lib/src/widgets/ramu_mascot.dart`): `RamuMascotPose`, `RamuMascot`, `RamuMascotEmptyState` (loaded via `package: 'ramu_core'`, cream `#F6F3EB` backdrop, graceful `Icons.pets` fallback).

| App | Screen / Widget | Pose(s) | Placement |
|---|---|---|---|
| `apps/mobile` | `MobileMenuTab` | `hostTableQr`, `kitchenSoldOut`, `baristaWelcome` | Active Table QR banner, `86` sold-out thumbnail, empty menu |
| `apps/mobile` | `TableQrDialog` | `hostTableQr`, `qrCameraFallback` | Dialog header, camera permission/unavailable fallback |
| `apps/mobile` | `MobileCartCheckoutSheet` | `cartEmpty`, `baristaWelcome` | Empty cart state, `Order Placed` confirmation dialog |
| `apps/mobile` | `MobilePromosTab` | `promoMegaphone` | Empty promos state |
| `apps/mobile` | `MobileRewardsTab` | `rewardsCelebrate`, `rewardsKeepBrewing` | Loyalty balance hero card, empty rewards/coupons/history |
| `apps/mobile` | `MobileOrdersTab` | `baristaWelcome` | Empty orders state |
| `apps/mobile` | `MobileReservationsTab` | `hostReserved` | Empty reservations state |
| `apps/mobile` | `CustomerAuthSheet` | `baristaWelcome` | Sign-in/Sign-up sheet header |
| `apps/pos` | `PosLoginScreen` | `ensembleCrew` | All-6-cats hero emblem above sign-in form |
| `apps/pos` | `PosRegisterView` | `baristaWelcome`, `cartEmpty`, `kitchenSoldOut` | Empty menu, empty cart, `86` sold-out card badge |
| `apps/pos` | `SplitPaymentDialog` | `cashierSuccess`, `inventoryAlert` | Payment captured dialog, low-stock alert header |
| `apps/pos` | `ManagerPinDialog` | `managerPinLock` | High-trust PIN override header |
| `apps/pos` | `KdsBoardView` | `kdsIdleCaughtUp`, `kdsReady` | Empty queue state, `ready` ticket header badge |
| `apps/pos` | `PickupBoardScreen` | `kitchenPreparing`, `kdsReady`, `kdsIdleCaughtUp` | Column header emblems, empty column states |
| `apps/admin` | `AdminLoginScreen` | `managerFinance` | Back-office login header |
| `apps/admin` | `AdminFinanceView` | `managerFinance` | `Net Profit` KPI card, empty ledger state |
| `apps/admin` | `AdminInventoryView` | `inventoryAlert`, `baristaWelcome`, `inventoryPoReceived`, `deliveryTransfer` | Low-stock row leading, empty recipes/POs/transfers |
| `apps/admin` | `AdminMenuView` | `kitchenSoldOut` | Unavailable `86` item leading |
| `apps/admin` | `AdminAuditView` | `auditorScroll` | Empty audit log state |

---

## Phase 2 — Auth, Role Routing, POS Register, Cash Drawer, Waste & KDS

### 1. Auth & Role Routing (`PosLoginScreen`, `PosShellScreen`)
| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| Staff login idle | Ramu Barista Mascot | Warm, attentive smile | Holding apron strap & waving hello beside coffee cup | Welcoming morning-shift vibe |
| Dev quick sign-in mode | Ramu Barista Mascot | Playful wink | Holding sticky-note badge labeled `DEV` | Clear visual separation from production login |
| Invalid credentials / error | Ramu Barista Mascot | Gentle confused frown | Scratching chin, small `?` bubble above head | Friendly, never scolding |
| Non-staff account warning | Ramu Barista Mascot | Polite apologetic expression | Holding up "Staff Only" wooden sign | Guides customer back to mobile app |
| Role greeting (`barista` / `kitchen`) | Ramu Kitchen/Bar Mascot | Energetic, focused grin | Holding portafilter (bar) or whisk/tongs (kitchen) | Matches station identity |

### 2. POS Register & Menu (`PosRegisterView`, `ModifierPickerDialog`)
| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| Cart empty | Ramu Cashier Mascot | Curious, ready smile | Leaning over clean counter with open notepad | Encourages tapping first item |
| Cart active with items | Ramu Cashier Mascot | Happy, organized focus | Tapping tablet register while counting items | Keeps checkout flow upbeat |
| Item marked `86 / Sold Out` | Ramu Kitchen Mascot | Sheepish shrug | Holding empty pastry tray / flipped "Sold Out" chalkboard | Softens 86 disappointment |
| Modifier picker open | Ramu Barista Mascot | Helpful grin | Presenting oat milk carton & espresso shot glass | Reinforces customization options |

### 3. Split Payment & Cash Drawer (`SplitPaymentDialog`, `CashDrawerDialog`)
| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| Balanced split payment ready | Ramu Cashier Mascot | Confident nod | Holding two payment cards / QR stand cleanly matched | Signals exact sum reached |
| Payment captured success | Ramu Cashier Mascot | Celebratory beaming smile | Giving thumbs-up with receipt ribbon & star points | Highlights loyalty points earned |
| Low-stock alert after sale | Ramu Inventory Mascot | Alert, wide-eyed (calm) | Checking clipboard beside nearly empty beans jar | Warns without alarming rush flow |
| Cash drawer open | Ramu Cashier Mascot | Ready, neat expression | Standing beside open cash tray with neat bills | Clear drawer-active visual cue |
| Cash drawer reconciled (`variance == 0`) | Ramu Cashier Mascot | Proud, relieved smile | Checkmark badge + locked drawer key | Celebrates exact closeout |
| Cash drawer variance (`variance != 0`) | Ramu Cashier Mascot | Thoughtful squinting | Holding magnifying glass over calculator tape | Encourages calm recount |

### 4. Waste Log & Manager PIN (`WasteLogDialog`, `ManagerPinDialog`)
| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| Logging waste | Ramu Inventory Mascot | Mindful, conscientious | Writing on ledger while dropping spilled cup into bin | Frames waste tracking constructively |
| Manager PIN prompt | Ramu Manager Mascot | Serious, trustworthy | Holding brass padlock & clipboard | Visually marks high-trust override |
| Manager PIN denied | Ramu Manager Mascot | Firm, polite shake | Crossing arms beside red lock icon | Zero ambiguity on rejection |
| Order void confirmed | Ramu Manager Mascot | Calm, resolved nod | Stamping `VOID` onto ticket stub | Confirms audit entry recorded |

### 5. KDS Live Queue (`KdsBoardView`)
| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| KDS queue empty ("All caught up") | Ramu Barista Mascot | Relaxed, content smile | Polishing espresso machine / sipping mug | Celebrates zero backlog |
| Ticket `queued` | Ramu Barista Mascot | Alert anticipation | Tapping ticket rail gently | Ready to start prep |
| Ticket `preparing` | Ramu Barista/Kitchen Mascot | Determined focus | Steaming milk pitcher / plating croissant | Conveys active motion |
| Order promoted to `ready` | Ramu Barista Mascot | Excited proud grin | Ringing service bell with steaming tray | Celebrates parent order roll-up |
| Offline / polling fallback | Ramu Tech Mascot | Calm patient look | Holding small radio antenna syncing arrows | Explains auto-poll 10s mode |

---

## Phase 3 — Customer Mobile App

### 1. Customer Auth & Outlet Selection (`CustomerAuthSheet`, `MobileMenuTab`)
| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| Guest welcome / sign-in sheet | Ramu Barista Mascot | Warm, inviting smile | Holding steaming takeaway cup and waving | Encourages sign-up without blocking browsing |
| Outlet picker modal | Ramu Guide Mascot | Helpful, bright smile | Pointing at mini cafe map pin | Friendly outlet switching cue |
| Outlet switch cart-clear notice | Ramu Guide Mascot | Gentle heads-up glance | Holding small broom/empty basket | Communicates cart reset softly |

### 2. Checkout, Promos & Loyalty (`MobileCartCheckoutSheet`, `MobilePromosTab`, `MobileRewardsTab`)
| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| Order placed (pay at counter) | Ramu Barista Mascot | Happy, reassuring grin | Holding numbered pickup ticket & waving toward counter | Sets clear payment expectation |
| Active promo banner / news | Ramu Promo Mascot | Enthusiastic wink | Holding megaphone / coffee coupon ribbon | Draws eye to global & outlet deals |
| No active promos | Ramu Promo Mascot | Relaxed smile | Sipping latte on sofa | Clean calm empty state |
| High points balance | Ramu Rewards Mascot | Sparkling proud grin | Holding golden coffee bean stars | Celebrates loyalty progress |
| Reward redeemed success | Ramu Rewards Mascot | Celebratory cheer | Tossing confetti + holding voucher ticket | Reinforces instant coupon issuance |
| Reward out of stock / low points | Ramu Rewards Mascot | Encouraging smile | Holding "Keep Brewing!" mini card | Keeps tone positive |
| Coupon applied to cart | Ramu Cashier Mascot | Satisfied wink | Clipping ticket onto order bag | Confirms discount attached |
| Empty coupon wallet / ledger | Ramu Rewards Mascot | Curious inviting look | Holding empty ribbon folder | Invites browsing catalog |

### 3. Live Orders & Reservations (`MobileOrdersTab`, `MobileReservationsTab`)
| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| No orders yet | Ramu Barista Mascot | Friendly wave | Holding blank coffee sleeve | Nudges back to Menu tab |
| Live order tracking | Ramu Barista Mascot | Energetic focused smile | Watching timer bell beside steaming cup | Matches `order_status_events` Realtime badge |
| Book a table form | Ramu Host Mascot | Welcoming polite bow | Holding table reservation card & tiny vase | Sets warm hospitality mood |
| Reservation requested success | Ramu Host Mascot | Beaming nod | Placing "RESERVED" wooden block on table | Confirms booking request |
| No reservations yet | Ramu Host Mascot | Calm inviting smile | Pulling out cozy cafe chair | Invites booking next visit |

---

## Phase 4 — Management Back-Office Console

### 1. Auth & Finance P&L (`AdminLoginScreen`, `AdminFinanceView`)
| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| Management login | Ramu Owner Mascot | Confident warm smile | Wearing neat glasses, holding ledger tablet | Signals HQ executive tone |
| Positive net profit | Ramu Finance Mascot | Proud celebratory grin | Holding upward green line chart clipboard | Reinforces healthy margin |
| Negative net profit / loss | Ramu Finance Mascot | Calm analytical focus | Examining calculator tape carefully | Objective, non-alarming |
| Empty ledger date range | Ramu Finance Mascot | Curious relaxed smile | Flipping blank calendar page | Encourages adjusting date filter |

### 2. Inventory, Recipes & Supply Chain (`AdminInventoryView`)
| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| Low / negative stock warning | Ramu Inventory Mascot | Alert wide-eyed look | Holding nearly empty bean scoop beside warning tag | Drives timely restock PO |
| PO received successfully | Ramu Inventory Mascot | Happy relieved smile | Checking off delivered coffee sack with pen | Marks stock replenishment |
| Inter-outlet transfer in transit | Ramu Delivery Mascot | Determined cheerful grin | Carrying sealed crate between two cafe pin markers | Shows branch-to-branch stock move |
| Recipes empty | Ramu Barista Mascot | Helpful curious smile | Holding blank recipe index card & measuring spoon | Invites linking BOM ingredients |

### 3. Menu 86, HR, Promos & Audit (`AdminMenuView`, `AdminHrView`, `AdminPromosRewardsView`, `AdminAuditView`)
| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| Menu item toggled 86 | Ramu Manager Mascot | Polite nod | Flipping mini chalkboard sign to "86" | Confirms outlet availability update |
| Shift clocked in | Ramu Barista Mascot | Bright energetic wave | Punching retro time-clock card | Marks shift start |
| Empty shifts / audit logs | Ramu Manager Mascot | Calm tidy smile | Resting clipboard on neat desk | Clean empty state |
| Audit log inspection | Ramu Auditor Mascot | Sharp attentive focus | Holding magnifying glass over immutable scroll | Reinforces governance & PIN accountability |

---

## Phase 5 — Table QR Dine-In Ordering & Pickup Status Board

| UI State / Moment | Mascot | Expression | Pose / Prop | Notes |
|---|---|---|---|---|
| Table QR scan / entry dialog | Ramu Host Mascot | Welcoming cheerful smile | Holding miniature wooden table tent with QR code | Guides instant guest dine-in ordering |
| Table QR active banner | Ramu Host Mascot | Attentive friendly nod | Pointing to table number plaque beside coffee cup | Confirms locked outlet & table |
| Pickup board `Preparing` empty | Ramu Barista Mascot | Relaxed content grin | Polishing steam wand beside quiet bar | Clean idle kiosk state |
| Pickup board `Ready for Pickup` | Ramu Barista Mascot | Big celebratory smile | Ringing counter bell while holding steaming cup | Easy-to-spot high-contrast cue from across the cafe |
| Camera QR scanner permission denied / fallback | Ramu Customer Mascot | Helpful apologetic smile | Pointing gently from a covered camera lens to a table tent number | Guides guests to enter the table token manually without friction |
| Menu / Promo / Merch image fallback placeholder | Ramu Brand Mascot | Minimal warm line-art smile | Silhouette holding a steaming cup / tote bag / megaphone depending on bucket | Keeps cards cohesive and polished while loading or when offline/unconfigured |
