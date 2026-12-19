package com.ramu.modules.outlets.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.modules.outlets.dto.OutletRequest;
import com.ramu.modules.outlets.entity.Outlet;
import com.ramu.modules.outlets.mapper.OutletMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class OutletService {

    private final OutletMapper outletMapper;

    public List<Outlet> listActive() {
        return outletMapper.selectList(new LambdaQueryWrapper<Outlet>()
                .eq(Outlet::getIsActive, true)
                .orderByAsc(Outlet::getName));
    }

    public List<Outlet> listAll() {
        return outletMapper.selectList(new LambdaQueryWrapper<Outlet>().orderByAsc(Outlet::getName));
    }

    public Outlet getById(UUID id) {
        Outlet outlet = outletMapper.selectById(id);
        if (outlet == null) {
            throw ApiException.notFound("Outlet not found: " + id);
        }
        return outlet;
    }

    public Outlet create(OutletRequest req) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        Outlet outlet = new Outlet();
        outlet.setId(UUID.randomUUID());
        apply(outlet, req);
        outlet.setCreatedAt(now);
        outlet.setUpdatedAt(now);
        outletMapper.insert(outlet);
        return outlet;
    }

    public Outlet update(UUID id, OutletRequest req) {
        Outlet outlet = getById(id);
        apply(outlet, req);
        outlet.setUpdatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        outletMapper.updateById(outlet);
        return outlet;
    }

    private void apply(Outlet outlet, OutletRequest req) {
        outlet.setCode(req.code().trim().toUpperCase());
        outlet.setName(req.name().trim());
        outlet.setAddress(req.address());
        outlet.setTimezone(req.timezone().trim());
        outlet.setCurrencyCode(req.currencyCode().trim().toUpperCase());
        outlet.setTaxRate(req.taxRate());
        outlet.setLoyaltyEarnDivisor(req.loyaltyEarnDivisor());
        outlet.setIsActive(req.isActive() != null ? req.isActive() : Boolean.TRUE);
    }
}
