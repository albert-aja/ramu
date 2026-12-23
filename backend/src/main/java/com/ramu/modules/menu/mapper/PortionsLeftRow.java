package com.ramu.modules.menu.mapper;

import lombok.Data;

import java.util.UUID;

@Data
public class PortionsLeftRow {
    private UUID menuItemId;
    private Integer portionsLeft;
}
