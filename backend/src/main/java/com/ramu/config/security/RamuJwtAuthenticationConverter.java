package com.ramu.config.security;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.ramu.modules.hr.entity.Staff;
import com.ramu.modules.hr.mapper.StaffMapper;
import com.ramu.modules.loyalty.entity.Customer;
import com.ramu.modules.loyalty.mapper.CustomerMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.core.convert.converter.Converter;
import org.springframework.security.authentication.AbstractAuthenticationToken;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

@Component
@RequiredArgsConstructor
public class RamuJwtAuthenticationConverter implements Converter<Jwt, AbstractAuthenticationToken> {

    private final StaffMapper staffMapper;
    private final CustomerMapper customerMapper;

    @Override
    public AbstractAuthenticationToken convert(Jwt jwt) {
        UUID authUserId = UUID.fromString(jwt.getSubject());
        String email = jwt.getClaimAsString("email");
        List<GrantedAuthority> authorities = new ArrayList<>();

        Staff staff = staffMapper.selectOne(new LambdaQueryWrapper<Staff>()
                .eq(Staff::getAuthUserId, authUserId)
                .eq(Staff::getIsActive, true));

        RamuPrincipal principal;
        if (staff != null) {
            authorities.add(new SimpleGrantedAuthority("ROLE_STAFF"));
            authorities.add(new SimpleGrantedAuthority("ROLE_" + staff.getRole().toUpperCase(Locale.ROOT)));
            principal = new RamuPrincipal(
                    authUserId,
                    "staff",
                    staff.getId(),
                    null,
                    staff.getOutletId(),
                    staff.getRole(),
                    staff.getEmail()
            );
        } else {
            Customer customer = customerMapper.selectOne(new LambdaQueryWrapper<Customer>()
                    .eq(Customer::getAuthUserId, authUserId));
            if (customer != null) {
                authorities.add(new SimpleGrantedAuthority("ROLE_CUSTOMER"));
                principal = new RamuPrincipal(
                        authUserId,
                        "customer",
                        null,
                        customer.getId(),
                        null,
                        "customer",
                        customer.getEmail() != null ? customer.getEmail() : email
                );
            } else {
                authorities.add(new SimpleGrantedAuthority("ROLE_AUTHENTICATED"));
                principal = new RamuPrincipal(authUserId, "unregistered", null, null, null, "guest", email);
            }
        }

        return new UsernamePasswordAuthenticationToken(principal, jwt, authorities);
    }
}
