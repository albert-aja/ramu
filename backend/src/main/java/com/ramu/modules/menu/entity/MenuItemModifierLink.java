package com.ramu.modules.menu.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.util.UUID;

@Data
@TableName("menu_item_modifier_links")
public class MenuItemModifierLink {

    @TableId
    private UUID id;

    private UUID menuItemId;

    private UUID modifierOptionId;
}
