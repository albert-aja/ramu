package com.ramu.modules.menu.controller;

import com.ramu.common.ApiResponse;
import com.ramu.modules.menu.dto.OutletMenuResponse;
import com.ramu.modules.menu.service.MenuService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/public/outlets")
@RequiredArgsConstructor
@Tag(name = "Menu (Public)")
public class PublicMenuController {

    private final MenuService menuService;

    @GetMapping("/{outletId}/menu")
    @Operation(summary = "Get outlet-specific menu with 86 availability and effective prices")
    public ApiResponse<OutletMenuResponse> getOutletMenu(@PathVariable UUID outletId) {
        return ApiResponse.ok(menuService.getOutletMenu(outletId));
    }
}
