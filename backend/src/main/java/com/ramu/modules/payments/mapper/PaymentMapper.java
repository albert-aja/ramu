package com.ramu.modules.payments.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.ramu.modules.payments.entity.Payment;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface PaymentMapper extends BaseMapper<Payment> {}
