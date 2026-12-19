package com.ramu.modules.orders.dto;

import com.ramu.modules.orders.entity.Order;
import com.ramu.modules.orders.entity.OrderItem;
import com.ramu.modules.orders.entity.OrderItemModifier;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

import java.util.List;
import java.util.UUID;

public class OrderDtos {

    public record OrderLineRequest(
            @NotNull UUID menuItemId,
            @NotNull @Min(1) @Max(99) Integer qty,
            List<UUID> modifierOptionIds,
            String notes
    ) {}

    public record CreateOrderRequest(
            @NotNull UUID outletId,
            @NotBlank @Pattern(regexp = "mobile_app|pos|table_qr") String channel,
            @NotBlank @Pattern(regexp = "dine_in|pickup") String fulfillmentType,
            UUID customerId,
            UUID diningTableId,
            String couponCode,
            String notes,
            @NotEmpty @Valid List<OrderLineRequest> items
    ) {}

    public record ModifyOrderRequest(
            UUID diningTableId,
            String couponCode,
            String notes,
            @NotEmpty @Valid List<OrderLineRequest> items
    ) {}

    public record VoidOrderRequest(
            @NotBlank String managerPin,
            @NotBlank String reason
    ) {}

    public record OrderItemDetail(OrderItem item, List<OrderItemModifier> modifiers) {}

    public record OrderDetailResponse(Order order, List<OrderItemDetail> items) {}
}
