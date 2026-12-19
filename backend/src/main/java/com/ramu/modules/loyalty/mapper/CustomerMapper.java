package com.ramu.modules.loyalty.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.ramu.modules.loyalty.entity.Customer;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.UUID;

@Mapper
public interface CustomerMapper extends BaseMapper<Customer> {

    Customer selectByIdForUpdate(@Param("id") UUID id);
}
