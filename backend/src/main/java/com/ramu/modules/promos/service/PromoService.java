package com.ramu.modules.promos.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.common.ApiException;
import com.ramu.common.ErrorCode;
import com.ramu.modules.promos.dto.PromoRequest;
import com.ramu.modules.promos.entity.Promo;
import com.ramu.modules.promos.mapper.PromoMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PromoService {

    private final PromoMapper promoMapper;

    public List<Promo> listActive(UUID outletId) {
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        return promoMapper.selectList(new LambdaQueryWrapper<Promo>()
                .eq(Promo::getIsActive, true)
                .le(Promo::getStartsAt, now)
                .and(w -> w.isNull(Promo::getEndsAt).or().ge(Promo::getEndsAt, now))
                .and(outletId != null, w -> w.isNull(Promo::getOutletId).or().eq(Promo::getOutletId, outletId))
                .orderByDesc(Promo::getStartsAt));
    }

    public List<Promo> listAll() {
        return promoMapper.selectList(new LambdaQueryWrapper<Promo>().orderByDesc(Promo::getCreatedAt));
    }

    public Promo create(PromoRequest req) {
        validateWindow(req);
        OffsetDateTime now = OffsetDateTime.now(ZoneOffset.UTC);
        Promo p = new Promo();
        p.setId(UUID.randomUUID());
        apply(p, req);
        p.setCreatedAt(now);
        p.setUpdatedAt(now);
        promoMapper.insert(p);
        return p;
    }

    public Promo update(UUID id, PromoRequest req) {
        validateWindow(req);
        Promo p = promoMapper.selectById(id);
        if (p == null) {
            throw ApiException.notFound("Promo not found: " + id);
        }
        apply(p, req);
        p.setUpdatedAt(OffsetDateTime.now(ZoneOffset.UTC));
        promoMapper.updateById(p);
        return p;
    }

    public void delete(UUID id) {
        promoMapper.deleteById(id);
    }

    private void validateWindow(PromoRequest req) {
        if (req.endsAt() != null && !req.endsAt().isAfter(req.startsAt())) {
            throw ApiException.badRequest(ErrorCode.VALIDATION_ERROR, "endsAt must be after startsAt");
        }
    }

    private void apply(Promo p, PromoRequest req) {
        p.setOutletId(req.outletId());
        p.setTitle(req.title().trim());
        p.setBody(req.body().trim());
        p.setImageStoragePath(req.imageStoragePath());
        p.setStartsAt(req.startsAt());
        p.setEndsAt(req.endsAt());
        p.setIsActive(req.isActive() != null ? req.isActive() : Boolean.TRUE);
    }
}
