package com.ramu.modules.loyalty.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.ramu.modules.loyalty.entity.Reward;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.UUID;

@Mapper
public interface RewardMapper extends BaseMapper<Reward> {

    Reward selectByIdForUpdate(@Param("id") UUID id);
}
