package com.ramu.modules.promos.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@TableName("promos")
public class Promo {

    @TableId
    private UUID id;

    private UUID outletId;

    private String title;

    private String body;

    private String imageStoragePath;

    private OffsetDateTime startsAt;

    private OffsetDateTime endsAt;

    private Boolean isActive;

    private OffsetDateTime createdAt;

    private OffsetDateTime updatedAt;
}
