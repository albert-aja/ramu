package com.ramu.config;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.mapper.StaffMapper;
import com.ramu.modules.inventory.entity.InventoryItem;
import com.ramu.modules.inventory.entity.OutletInventory;
import com.ramu.modules.inventory.entity.RecipeItem;
import com.ramu.modules.inventory.mapper.InventoryItemMapper;
import com.ramu.modules.inventory.mapper.OutletInventoryMapper;
import com.ramu.modules.inventory.mapper.RecipeItemMapper;
import com.ramu.modules.loyalty.entity.Customer;
import com.ramu.modules.loyalty.entity.Reward;
import com.ramu.modules.loyalty.mapper.CustomerMapper;
import com.ramu.modules.loyalty.mapper.RewardMapper;
import com.ramu.modules.menu.entity.*;
import com.ramu.modules.menu.mapper.*;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.mapper.OutletMapper;
import com.ramu.modules.promos.entity.Promo;
import com.ramu.modules.promos.mapper.PromoMapper;
import com.ramu.modules.reservations.entity.DiningTable;
import com.ramu.modules.reservations.mapper.DiningTableMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.UUID;

@Slf4j
@Component
@Profile("dev")
@RequiredArgsConstructor
public class DevDataSeeder implements CommandLineRunner {

    private static final String DEV_MANAGER_PIN = "123456";

    private final OutletMapper outletMapper;
    private final StaffMapper staffMapper;
    private final DiningTableMapper tableMapper;
    private final MenuCategoryMapper categoryMapper;
    private final MenuItemMapper menuItemMapper;
    private final ModifierOptionMapper modifierMapper;
    private final MenuItemModifierLinkMapper modLinkMapper;
    private final OutletMenuAvailabilityMapper availabilityMapper;
    private final InventoryItemMapper invItemMapper;
    private final OutletInventoryMapper outletInvMapper;
    private final RecipeItemMapper recipeMapper;
    private final RewardMapper rewardMapper;
    private final PromoMapper promoMapper;
    private final CustomerMapper customerMapper;
    private final PasswordEncoder passwordEncoder;

    @Override
    @Transactional
    public void run(String... args) {
        Long existing = outletMapper.selectCount(new LambdaQueryWrapper<Outlet>()
                .eq(Outlet::getCode, "JKT-SCBD"));
        if (existing != null && existing > 0) {
            log.info("DevDataSeeder: seed data already present, skipping.");
            return;
        }
        log.info("DevDataSeeder: seeding Ramu dev dataset...");
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);

        // 1. Outlets
        Outlet scbd = createOutlet("JKT-SCBD", "Ramu SCBD Flagship", "SCBD Lot 8, South Jakarta", now);
        Outlet kmg = createOutlet("JKT-KMG", "Ramu Kemang Roastery", "Jl. Kemang Raya 45, South Jakarta", now);

        // 2. Staff across all roles (BCrypt-hashed manager/owner PIN)
        String pinHash = passwordEncoder.encode(DEV_MANAGER_PIN);
        createStaff(null, "Raka Pratama", "owner@ramu.cafe", "owner", "monthly", "25000000.00", pinHash, now);
        createStaff(scbd.getId(), "Siti Rahma", "manager.scbd@ramu.cafe", "manager", "monthly", "12000000.00", pinHash, now);
        createStaff(scbd.getId(), "Budi Santoso", "cashier.scbd@ramu.cafe", "cashier", "hourly", "35000.00", null, now);
        createStaff(scbd.getId(), "Dina Kusuma", "waiter.scbd@ramu.cafe", "waiter", "hourly", "32000.00", null, now);
        createStaff(scbd.getId(), "Andi Wijaya", "barista.scbd@ramu.cafe", "barista", "hourly", "40000.00", null, now);
        createStaff(scbd.getId(), "Nadia Putri", "kitchen.scbd@ramu.cafe", "kitchen", "hourly", "40000.00", null, now);

        // 3. Dining tables per outlet
        for (Outlet o : new Outlet[]{scbd, kmg}) {
            for (int i = 1; i <= 4; i++) {
                DiningTable t = new DiningTable();
                t.setId(UUID.randomUUID());
                t.setOutletId(o.getId());
                t.setTableCode(String.format("T%02d", i));
                t.setCapacity(i <= 2 ? 2 : 4);
                t.setStatus("available");
                t.setQrToken(o.getCode().toLowerCase() + "-t0" + i + "-" + UUID.randomUUID().toString().substring(0, 8));
                t.setIsActive(true);
                t.setCreatedAt(now);
                t.setUpdatedAt(now);
                tableMapper.insert(t);
            }
        }

        // 4. Menu categories & items
        MenuCategory catCoffee = createCategory("Espresso & Coffee", "bar", 1, now);
        MenuCategory catPastry = createCategory("Pastry & Kitchen", "kitchen", 2, now);
        MenuCategory catRetail = createCategory("Beans & Merch", "retail", 3, now);

        MenuItem icedLatte = createMenuItem(catCoffee.getId(), "COF-LATTE", "Iced Oat Latte",
                "Double espresso with silky chilled oat milk", "42000.00", "menu-images/iced-oat-latte.jpg", 1, now);
        MenuItem americano = createMenuItem(catCoffee.getId(), "COF-AMERICANO", "Americano",
                "House blend double shot over ice or hot water", "30000.00", "menu-images/americano.jpg", 2, now);
        MenuItem croissant = createMenuItem(catPastry.getId(), "PST-CROISSANT", "Butter Croissant",
                "Flaky French butter laminated pastry baked daily", "28000.00", "menu-images/croissant.jpg", 1, now);
        createMenuItem(catRetail.getId(), "RTL-HOUSE-250", "House Blend 250g",
                "Whole bean espresso roast", "125000.00", "merch-images/house-blend-250.jpg", 1, now);

        // Price override on Kemang for Americano
        OutletMenuAvailability kmgOverride = new OutletMenuAvailability();
        kmgOverride.setId(UUID.randomUUID());
        kmgOverride.setOutletId(kmg.getId());
        kmgOverride.setMenuItemId(americano.getId());
        kmgOverride.setIsAvailable(true);
        kmgOverride.setPriceOverride(new BigDecimal("28000.00"));
        kmgOverride.setUpdatedAt(now);
        availabilityMapper.insert(kmgOverride);

        // 5. Modifiers & links
        ModifierOption oatMilk = createModifier("milk", "Oat Milk", "8000.00", 1, now);
        ModifierOption lessSweet = createModifier("sweetness", "Less Sweet", "0.00", 1, now);
        ModifierOption extraShot = createModifier("espresso", "Extra Espresso Shot", "10000.00", 1, now);
        ModifierOption largeSize = createModifier("size", "Large Size", "6000.00", 1, now);

        for (MenuItem drink : new MenuItem[]{icedLatte, americano}) {
            for (ModifierOption mod : new ModifierOption[]{oatMilk, lessSweet, extraShot, largeSize}) {
                MenuItemModifierLink link = new MenuItemModifierLink();
                link.setId(UUID.randomUUID());
                link.setMenuItemId(drink.getId());
                link.setModifierOptionId(mod.getId());
                modLinkMapper.insert(link);
            }
        }

        // 6. Inventory & recipes (base + modifier)
        InventoryItem beans = createInvItem("ING-BEANS", "Espresso Beans", "ingredient", "g", "500.000", "0.2800", now);
        InventoryItem oatInv = createInvItem("ING-OAT", "Oat Milk", "ingredient", "ml", "1000.000", "0.0450", now);
        InventoryItem freshMilk = createInvItem("ING-MILK", "Fresh Milk", "ingredient", "ml", "2000.000", "0.0240", now);
        InventoryItem cup16 = createInvItem("PKG-CUP16", "Cup 16oz", "packaging", "pcs", "50.000", "1.2000", now);
        InventoryItem dough = createInvItem("ING-CROISSANT", "Croissant Dough", "ingredient", "pcs", "10.000", "9.5000", now);

        for (Outlet o : new Outlet[]{scbd, kmg}) {
            seedStock(o.getId(), beans.getId(), "5000.000", now);
            seedStock(o.getId(), oatInv.getId(), "4000.000", now);
            seedStock(o.getId(), freshMilk.getId(), "6000.000", now);
            seedStock(o.getId(), cup16.getId(), "200.000", now);
            seedStock(o.getId(), dough.getId(), "30.000", now);
        }

        addRecipe(icedLatte.getId(), null, beans.getId(), "18.000", now);
        addRecipe(icedLatte.getId(), null, freshMilk.getId(), "180.000", now);
        addRecipe(icedLatte.getId(), null, cup16.getId(), "1.000", now);
        addRecipe(americano.getId(), null, beans.getId(), "18.000", now);
        addRecipe(americano.getId(), null, cup16.getId(), "1.000", now);
        addRecipe(croissant.getId(), null, dough.getId(), "1.000", now);
        // Modifier recipes
        addRecipe(null, oatMilk.getId(), oatInv.getId(), "180.000", now);
        addRecipe(null, extraShot.getId(), beans.getId(), "9.000", now);

        // 7. Rewards
        createReward("DISC10K", "IDR 10k Off", "discount_coupon", 25L, "fixed", "10000.00", null, null, null, now);
        createReward("DISC15PCT", "15% Off Order", "discount_coupon", 40L, "percent", "15.00", null, null, null, now);
        createReward("FREE_AMERICANO", "Free Americano", "free_item", 30L, null, null, americano.getId(), null, null, now);
        createReward("RAMU_TOTE", "Ramu Canvas Tote", "merch", 150L, null, null, null, "merch-images/tote.jpg", 20, now);

        // 8. Promos
        Promo globalPromo = new Promo();
        globalPromo.setId(UUID.randomUUID());
        globalPromo.setOutletId(null);
        globalPromo.setTitle("Ramu Roastery Launch");
        globalPromo.setBody("Earn double smiles with every cup brewed across Ramu outlets.");
        globalPromo.setImageStoragePath("promo-banners/launch.jpg");
        globalPromo.setStartsAt(now.minusDays(1));
        globalPromo.setEndsAt(now.plusDays(60));
        globalPromo.setIsActive(true);
        globalPromo.setCreatedAt(now);
        globalPromo.setUpdatedAt(now);
        promoMapper.insert(globalPromo);

        Promo scbdPromo = new Promo();
        scbdPromo.setId(UUID.randomUUID());
        scbdPromo.setOutletId(scbd.getId());
        scbdPromo.setTitle("SCBD Morning Ritual");
        scbdPromo.setBody("Pair your morning coffee with a warm butter croissant at Ramu SCBD.");
        scbdPromo.setImageStoragePath("promo-banners/scbd-morning.jpg");
        scbdPromo.setStartsAt(now.minusDays(1));
        scbdPromo.setEndsAt(now.plusDays(30));
        scbdPromo.setIsActive(true);
        scbdPromo.setCreatedAt(now);
        scbdPromo.setUpdatedAt(now);
        promoMapper.insert(scbdPromo);

        // 9. Sample customer
        Customer customer = new Customer();
        customer.setId(UUID.randomUUID());
        customer.setAuthUserId(UUID.fromString("11111111-1111-1111-1111-111111111111"));
        customer.setFullName("Ayu Lestari");
        customer.setEmail("member@ramu.cafe");
        customer.setPhone("+628123456789");
        customer.setPointsBalance(100L);
        customer.setVersion(0);
        customer.setCreatedAt(now);
        customer.setUpdatedAt(now);
        customerMapper.insert(customer);

        log.info("DevDataSeeder: completed seeding 2 outlets, 6 staff, menu, recipes, inventory, rewards, promos, customer.");
    }

    private Outlet createOutlet(String code, String name, String address, OffsetDateTime now) {
        Outlet o = new Outlet();
        o.setId(UUID.randomUUID());
        o.setCode(code);
        o.setName(name);
        o.setAddress(address);
        o.setTimezone("Asia/Jakarta");
        o.setCurrencyCode("IDR");
        o.setTaxRate(new BigDecimal("0.1100"));
        o.setLoyaltyEarnDivisor(new BigDecimal("10000.00"));
        o.setIsActive(true);
        o.setCreatedAt(now);
        o.setUpdatedAt(now);
        outletMapper.insert(o);
        return o;
    }

    private void createStaff(UUID outletId, String name, String email, String role,
                             String payType, String payRate, String pinHash, OffsetDateTime now) {
        Staff s = new Staff();
        s.setId(UUID.randomUUID());
        s.setAuthUserId(UUID.randomUUID());
        s.setOutletId(outletId);
        s.setFullName(name);
        s.setEmail(email);
        s.setRole(role);
        s.setPayType(payType);
        s.setPayRate(new BigDecimal(payRate));
        s.setPinHash(pinHash);
        s.setIsActive(true);
        s.setHiredDate(LocalDate.now(ZoneOffset.UTC));
        s.setCreatedAt(now);
        s.setUpdatedAt(now);
        staffMapper.insert(s);
    }

    private MenuCategory createCategory(String name, String station, int sort, OffsetDateTime now) {
        MenuCategory c = new MenuCategory();
        c.setId(UUID.randomUUID());
        c.setName(name);
        c.setStation(station);
        c.setSortOrder(sort);
        c.setIsActive(true);
        c.setCreatedAt(now);
        c.setUpdatedAt(now);
        categoryMapper.insert(c);
        return c;
    }

    private MenuItem createMenuItem(UUID catId, String sku, String name, String desc,
                                    String price, String img, int sort, OffsetDateTime now) {
        MenuItem i = new MenuItem();
        i.setId(UUID.randomUUID());
        i.setCategoryId(catId);
        i.setSku(sku);
        i.setName(name);
        i.setDescription(desc);
        i.setBasePrice(new BigDecimal(price));
        i.setImageStoragePath(img);
        i.setSortOrder(sort);
        i.setIsActive(true);
        i.setCreatedAt(now);
        i.setUpdatedAt(now);
        menuItemMapper.insert(i);
        return i;
    }

    private ModifierOption createModifier(String group, String name, String delta, int sort, OffsetDateTime now) {
        ModifierOption m = new ModifierOption();
        m.setId(UUID.randomUUID());
        m.setGroupName(group);
        m.setName(name);
        m.setPriceDelta(new BigDecimal(delta));
        m.setSortOrder(sort);
        m.setIsActive(true);
        m.setCreatedAt(now);
        m.setUpdatedAt(now);
        modifierMapper.insert(m);
        return m;
    }

    private InventoryItem createInvItem(String sku, String name, String type, String unit,
                                        String reorder, String cost, OffsetDateTime now) {
        InventoryItem it = new InventoryItem();
        it.setId(UUID.randomUUID());
        it.setSku(sku);
        it.setName(name);
        it.setItemType(type);
        it.setUnit(unit);
        it.setReorderPoint(new BigDecimal(reorder));
        it.setUnitCost(new BigDecimal(cost));
        it.setIsActive(true);
        it.setCreatedAt(now);
        it.setUpdatedAt(now);
        invItemMapper.insert(it);
        return it;
    }

    private void seedStock(UUID outletId, UUID invItemId, String qty, OffsetDateTime now) {
        OutletInventory oi = new OutletInventory();
        oi.setId(UUID.randomUUID());
        oi.setOutletId(outletId);
        oi.setInventoryItemId(invItemId);
        oi.setQtyOnHand(new BigDecimal(qty));
        oi.setVersion(0);
        oi.setUpdatedAt(now);
        outletInvMapper.insert(oi);
    }

    private void addRecipe(UUID menuItemId, UUID modId, UUID invItemId, String qty, OffsetDateTime now) {
        RecipeItem r = new RecipeItem();
        r.setId(UUID.randomUUID());
        r.setMenuItemId(menuItemId);
        r.setModifierOptionId(modId);
        r.setInventoryItemId(invItemId);
        r.setQtyRequired(new BigDecimal(qty));
        r.setCreatedAt(now);
        recipeMapper.insert(r);
    }

    private void createReward(String code, String name, String type, long cost,
                              String discType, String discVal, UUID freeItemId,
                              String img, Integer stock, OffsetDateTime now) {
        Reward r = new Reward();
        r.setId(UUID.randomUUID());
        r.setCode(code);
        r.setName(name);
        r.setRewardType(type);
        r.setPointsCost(cost);
        r.setDiscountType(discType);
        r.setDiscountValue(discVal != null ? new BigDecimal(discVal) : null);
        r.setFreeMenuItemId(freeItemId);
        r.setImageStoragePath(img);
        r.setStockLimit(stock);
        r.setStockRemaining(stock);
        r.setValidDays(30);
        r.setIsActive(true);
        r.setVersion(0);
        r.setCreatedAt(now);
        r.setUpdatedAt(now);
        rewardMapper.insert(r);
    }
}
