package com.ramu.modules.loyalty.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.ramu.modules.loyalty.entity.CustomerCoupon;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.UUID;

@Mapper
public interface CustomerCouponMapper extends BaseMapper<CustomerCoupon> {

    CustomerCoupon selectByCodeForUpdate(@Param("code") String code);

    CustomerCoupon selectByIdForUpdate(@Param("id") UUID id);
}
