package com.example.operion.module.maintenance.service;

import java.util.UUID;

import org.springframework.stereotype.Service;

import com.example.operion.common.security.TenantContext;
import com.example.operion.module.maintenance.entity.MaintenancePolicy;
import com.example.operion.module.maintenance.repository.MaintenancePolicyRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class MaintenancePolicyService {

  private final MaintenancePolicyRepository repository;

  /**
   * The signed-in store's settings. BE-38: a store that never saved any (every
   * store but BLITZ_BDG, and every new one) gets the defaults, not an error;
   * before, its nightly unit checks all failed with "not configured".
   */
  public MaintenancePolicy getCurrentPolicy() {

    return getPolicyFor(UUID.fromString(
        TenantContext.getTenantId()));
  }

  /**
   * BE-42: a given store's settings, or the defaults. For reads across the
   * caller's tree, where a store's records follow that store's own settings
   * (like burn rate, BE-26), not the caller's.
   */
  public MaintenancePolicy getPolicyFor(UUID tenantId) {

    return repository.findByTenantId(tenantId)
        .orElseGet(() -> MaintenancePolicy.builder().build());
  }

}