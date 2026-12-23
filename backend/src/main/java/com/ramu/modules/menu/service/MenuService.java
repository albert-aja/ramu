package com.ramu.modules.menu.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.common.MoneyUtils;
import com.ramu.modules.menu.dto.MenuRequests.*;
import com.ramu.modules.menu.dto.OutletMenuResponse;
import com.ramu.modules.menu.entity.*;
import com.ramu.modules.menu.mapper.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class MenuService {

    private final MenuCategoryMapper categoryMapper;
    private final MenuItemMapper itemMapper;
    private final ModifierOptionMapper modifierMapper;
    private final MenuItemModifierLinkMapper linkMapper;
    private final OutletMenuAvailabilityMapper availabilityMapper;
    private final DailyStockService dailyStockService;

    public OutletMenuResponse getOutletMenu(UUID outletId) {
        List<MenuCategory> categories = categoryMapper.selectList(new LambdaQueryWrapper<MenuCategory>()
                .eq(MenuCategory::getIsActive, true)
                .orderByAsc(MenuCategory::getSortOrder)
                .orderByAsc(MenuCategory::getName));
        List<MenuItem> items = itemMapper.selectList(new LambdaQueryWrapper<MenuItem>()
                .eq(MenuItem::getIsActive, true)
                .orderByAsc(MenuItem::getSortOrder)
                .orderByAsc(MenuItem::getName));
        List<ModifierOption> modifiers = modifierMapper.selectList(new LambdaQueryWrapper<ModifierOption>()
                .eq(ModifierOption::getIsActive, true)
                .orderByAsc(ModifierOption::getGroupName)
                .orderByAsc(ModifierOption::getSortOrder));
        List<MenuItemModifierLink> links = linkMapper.selectList(null);
        List<OutletMenuAvailability> avails = availabilityMapper.selectList(
                new LambdaQueryWrapper<OutletMenuAvailability>().eq(OutletMenuAvailability::getOutletId, outletId));

        Map<UUID, ModifierOption> modById = modifiers.stream()
                .collect(Collectors.toMap(ModifierOption::getId, m -> m));
        Map<UUID, List<OutletMenuResponse.ModifierView>> modsByItem = new HashMap<>();
        for (MenuItemModifierLink link : links) {
            ModifierOption m = modById.get(link.getModifierOptionId());
            if (m != null) {
                modsByItem.computeIfAbsent(link.getMenuItemId(), k -> new ArrayList<>())
                        .add(new OutletMenuResponse.ModifierView(
                                m.getId(), m.getGroupName(), m.getName(), MoneyUtils.scaleMoney(m.getPriceDelta())));
            }
        }
        Map<UUID, OutletMenuAvailability> availByItem = avails.stream()
                .collect(Collectors.toMap(OutletMenuAvailability::getMenuItemId, a -> a));
        Map<UUID, Integer> portionsLeft = dailyStockService.portionsLeftToday(outletId);
        Map<UUID, List<MenuItem>> itemsByCat = items.stream()
                .collect(Collectors.groupingBy(MenuItem::getCategoryId));

        List<OutletMenuResponse.CategoryView> catViews = categories.stream().map(cat -> {
            List<OutletMenuResponse.ItemView> itemViews = itemsByCat.getOrDefault(cat.getId(), List.of()).stream()
                    .map(it -> {
                        OutletMenuAvailability avail = availByItem.get(it.getId());
                        boolean isAvailable = avail == null || Boolean.TRUE.equals(avail.getIsAvailable());
                        var effective = (avail != null && avail.getPriceOverride() != null)
                                ? MoneyUtils.scaleMoney(avail.getPriceOverride())
                                : MoneyUtils.scaleMoney(it.getBasePrice());
                        return new OutletMenuResponse.ItemView(
                                it.getId(),
                                it.getSku(),
                                it.getName(),
                                it.getDescription(),
                                MoneyUtils.scaleMoney(it.getBasePrice()),
                                effective,
                                isAvailable,
                                it.getImageStoragePath(),
                                modsByItem.getOrDefault(it.getId(), List.of()),
                                portionsLeft.get(it.getId())
                        );
                    }).toList();
            return new OutletMenuResponse.CategoryView(cat.getId(), cat.getName(), cat.getStation(), cat.getSortOrder(), itemViews);
        }).toList();

        return new OutletMenuResponse(outletId, catViews);
    }

    public MenuCategory createCategory(CategoryRequest req) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        MenuCategory c = new MenuCategory();
        c.setId(UUID.randomUUID());
        c.setName(req.name().trim());
        c.setStation(req.station());
        c.setSortOrder(req.sortOrder() != null ? req.sortOrder() : 0);
        c.setIsActive(req.isActive() != null ? req.isActive() : Boolean.TRUE);
        c.setCreatedAt(now);
        c.setUpdatedAt(now);
        categoryMapper.insert(c);
        return c;
    }

    public MenuCategory updateCategory(UUID id, CategoryRequest req) {
        MenuCategory c = categoryMapper.selectById(id);
        if (c == null) {
            throw ApiException.notFound("Menu category not found: " + id);
        }
        c.setName(req.name().trim());
        c.setStation(req.station());
        if (req.sortOrder() != null) c.setSortOrder(req.sortOrder());
        if (req.isActive() != null) c.setIsActive(req.isActive());
        c.setUpdatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        categoryMapper.updateById(c);
        return c;
    }

    public MenuItem createItem(MenuItemRequest req) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        MenuItem item = new MenuItem();
        item.setId(UUID.randomUUID());
        item.setCategoryId(req.categoryId());
        item.setSku(req.sku().trim().toUpperCase());
        item.setName(req.name().trim());
        item.setDescription(req.description());
        item.setBasePrice(MoneyUtils.scaleMoney(req.basePrice()));
        item.setImageStoragePath(req.imageStoragePath());
        item.setSortOrder(req.sortOrder() != null ? req.sortOrder() : 0);
        item.setIsActive(req.isActive() != null ? req.isActive() : Boolean.TRUE);
        item.setCreatedAt(now);
        item.setUpdatedAt(now);
        itemMapper.insert(item);
        return item;
    }

    public MenuItem updateItem(UUID id, MenuItemRequest req) {
        MenuItem item = itemMapper.selectById(id);
        if (item == null) {
            throw ApiException.notFound("Menu item not found: " + id);
        }
        item.setCategoryId(req.categoryId());
        item.setSku(req.sku().trim().toUpperCase());
        item.setName(req.name().trim());
        item.setDescription(req.description());
        item.setBasePrice(MoneyUtils.scaleMoney(req.basePrice()));
        item.setImageStoragePath(req.imageStoragePath());
        if (req.sortOrder() != null) item.setSortOrder(req.sortOrder());
        if (req.isActive() != null) item.setIsActive(req.isActive());
        item.setUpdatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        itemMapper.updateById(item);
        return item;
    }

    public ModifierOption createModifier(ModifierOptionRequest req) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        ModifierOption opt = new ModifierOption();
        opt.setId(UUID.randomUUID());
        opt.setGroupName(req.groupName().trim());
        opt.setName(req.name().trim());
        opt.setPriceDelta(MoneyUtils.scaleMoney(req.priceDelta()));
        opt.setSortOrder(req.sortOrder() != null ? req.sortOrder() : 0);
        opt.setIsActive(req.isActive() != null ? req.isActive() : Boolean.TRUE);
        opt.setCreatedAt(now);
        opt.setUpdatedAt(now);
        modifierMapper.insert(opt);
        return opt;
    }

    public ModifierOption updateModifier(UUID id, ModifierOptionRequest req) {
        ModifierOption opt = modifierMapper.selectById(id);
        if (opt == null) {
            throw ApiException.notFound("Modifier option not found: " + id);
        }
        opt.setGroupName(req.groupName().trim());
        opt.setName(req.name().trim());
        opt.setPriceDelta(MoneyUtils.scaleMoney(req.priceDelta()));
        if (req.sortOrder() != null) opt.setSortOrder(req.sortOrder());
        if (req.isActive() != null) opt.setIsActive(req.isActive());
        opt.setUpdatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        modifierMapper.updateById(opt);
        return opt;
    }

    public MenuItemModifierLink linkModifier(ModifierLinkRequest req) {
        MenuItemModifierLink existing = linkMapper.selectOne(new LambdaQueryWrapper<MenuItemModifierLink>()
                .eq(MenuItemModifierLink::getMenuItemId, req.menuItemId())
                .eq(MenuItemModifierLink::getModifierOptionId, req.modifierOptionId()));
        if (existing != null) {
            return existing;
        }
        MenuItemModifierLink link = new MenuItemModifierLink();
        link.setId(UUID.randomUUID());
        link.setMenuItemId(req.menuItemId());
        link.setModifierOptionId(req.modifierOptionId());
        linkMapper.insert(link);
        return link;
    }

    public OutletMenuAvailability upsertOutletAvailability(UUID outletId, UUID menuItemId, OutletAvailabilityRequest req) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        OutletMenuAvailability existing = availabilityMapper.selectOne(new LambdaQueryWrapper<OutletMenuAvailability>()
                .eq(OutletMenuAvailability::getOutletId, outletId)
                .eq(OutletMenuAvailability::getMenuItemId, menuItemId));
        if (existing == null) {
            OutletMenuAvailability avail = new OutletMenuAvailability();
            avail.setId(UUID.randomUUID());
            avail.setOutletId(outletId);
            avail.setMenuItemId(menuItemId);
            avail.setIsAvailable(req.isAvailable());
            avail.setPriceOverride(req.priceOverride() != null ? MoneyUtils.scaleMoney(req.priceOverride()) : null);
            avail.setUpdatedAt(now);
            availabilityMapper.insert(avail);
            return avail;
        }
        existing.setIsAvailable(req.isAvailable());
        existing.setPriceOverride(req.priceOverride() != null ? MoneyUtils.scaleMoney(req.priceOverride()) : null);
        existing.setUpdatedAt(now);
        availabilityMapper.updateById(existing);
        return existing;
    }
}
