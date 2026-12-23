package com.example.operion.module.unitpart.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.anyCollection;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import com.example.operion.common.security.TenantContext;
import com.example.operion.module.airsoft.entity.AirsoftUnit;
import com.example.operion.module.airsoft.repository.AirsoftUnitRepository;
import com.example.operion.module.airsoft.service.UnitOperationalRuleService;
import com.example.operion.module.analytics.service.UnitHealthService;
import com.example.operion.module.inventory.services.PartStockService;
import com.example.operion.module.maintenance.entity.MaintenancePolicy;
import com.example.operion.module.maintenance.service.MaintenancePolicyService;
import com.example.operion.module.part.entity.Part;
import com.example.operion.module.part.entity.PartCategory;
import com.example.operion.module.part.repository.PartRepository;
import com.example.operion.module.parthistory.repository.PartConditionHistoryRepository;
import com.example.operion.module.partinstance.entity.PartInstance;
import com.example.operion.module.partinstance.repository.PartInstanceRepository;
import com.example.operion.module.serviceevent.repository.ServiceEventRepository;
import com.example.operion.module.tenant.entity.Tenant;
import com.example.operion.module.tenant.repository.TenantRepository;
import com.example.operion.module.tenant.service.TenantHierarchyService;
import com.example.operion.module.unitpart.dto.AirsoftUnitPartResponse;
import com.example.operion.module.unitpart.entity.AirsoftUnitPart;
import com.example.operion.module.unitpart.enums.UnitPartStatus;
import com.example.operion.module.unitpart.repository.AirsoftUnitPartRepository;
import com.example.operion.module.upload.service.UploadService;
import com.example.operion.module.workorder.repository.WorkOrderRepository;
import com.example.operion.module.workorder.service.WorkOrderService;

@ExtendWith(MockitoExtension.class)
class AirsoftUnitPartServiceTest {

  @Mock
  private UnitOperationalRuleService operationalRuleService;
  @Mock
  private UnitHealthService unitHealthService;
  @Mock
  private AirsoftUnitPartRepository repository;
  @Mock
  private TenantRepository tenantRepository;
  @Mock
  private AirsoftUnitRepository airsoftUnitRepository;
  @Mock
  private PartRepository partRepository;
  @Mock
  private PartConditionHistoryRepository historyRepository;
  @Mock
  private WorkOrderService workOrderService;
  @Mock
  private WorkOrderRepository workOrderRepository;
  @Mock
  private ServiceEventRepository serviceEventRepository;
  @Mock
  private PartStockService stockAdjustmentRequest;
  @Mock
  private PartInstanceRepository partInstanceRepository;
  @Mock
  private TenantHierarchyService tenantHierarchyService;
  @Mock
  private MaintenancePolicyService maintenancePolicyService;
  @Mock
  private UploadService uploadService;

  @InjectMocks
  private AirsoftUnitPartService service;

  private final UUID callerTenantId = UUID.randomUUID();
  private final UUID storeId = UUID.randomUUID();
  private final Tenant store = Tenant.builder().id(storeId).name("Blitz Tactical").build();

  @BeforeEach
  void signIn() {
    TenantContext.setTenantId(callerTenantId.toString());
  }

  @AfterEach
  void signOut() {
    TenantContext.clear();
  }

  /** The unit sits in a store below the caller (HQ reading a store's unit). */
  private AirsoftUnit unitInTree(UUID unitId) {
    AirsoftUnit unit = AirsoftUnit.builder().id(unitId).name("Test Unit").tenant(store).build();
    when(airsoftUnitRepository.findById(unitId)).thenReturn(Optional.of(unit));
    when(tenantHierarchyService.getEffectiveTenantIds(callerTenantId)).thenReturn(List.of(callerTenantId, storeId));
    return unit;
  }

  /** The store's own warning days: 45, not the default 30 (CLAUDE.md rule 6). */
  private void storeWarnsAt45Days() {
    when(maintenancePolicyService.getPolicyFor(storeId))
        .thenReturn(MaintenancePolicy.builder().partEndOfLifeWarningDays(45).build());
  }

  @Test
  void getInstalledPartsShouldExposeCategoryNameAndId() {
    UUID unitId = UUID.randomUUID();
    UUID categoryId = UUID.randomUUID();

    PartCategory category = PartCategory.builder()
        .id(categoryId)
        .name("Inner Barrel")
        .build();

    Part part = Part.builder()
        .name("Cylinder Head Mushroom")
        .brand("Brand")
        .category(category)
        .build();

    AirsoftUnit unit = unitInTree(unitId);
    storeWarnsAt45Days();

    AirsoftUnitPart installedPart = AirsoftUnitPart.builder()
        .airsoftUnit(unit)
        .part(part)
        .status(UnitPartStatus.INSTALLED)
        .build();

    when(repository.findByAirsoftUnitIdAndStatus(unitId, UnitPartStatus.INSTALLED))
        .thenReturn(List.of(installedPart));

    List<AirsoftUnitPartResponse> response = service.getInstalledParts(unitId);

    assertEquals(1, response.size());
    assertEquals("Inner Barrel", response.get(0).getCategory());
    assertEquals("Inner Barrel", response.get(0).getCategoryName());
    assertEquals(categoryId, response.get(0).getCategoryId());
  }

  @Test
  void aUnitOutsideTheCallersTreeIsNotFound() {
    UUID unitId = UUID.randomUUID();
    Tenant otherRoot = Tenant.builder().id(UUID.randomUUID()).build();
    when(airsoftUnitRepository.findById(unitId))
        .thenReturn(Optional.of(AirsoftUnit.builder().id(unitId).tenant(otherRoot).build()));
    when(tenantHierarchyService.getEffectiveTenantIds(callerTenantId)).thenReturn(List.of(callerTenantId, storeId));

    RuntimeException parts = assertThrows(RuntimeException.class, () -> service.getInstalledParts(unitId));
    RuntimeException history = assertThrows(RuntimeException.class, () -> service.getHistory(unitId));
    assertEquals("Unit not found", parts.getMessage());
    assertEquals("Unit not found", history.getMessage());
  }

  @Test
  void aMadeUpUnitIdGetsTheSameAnswer() {
    UUID unitId = UUID.randomUUID();
    when(airsoftUnitRepository.findById(unitId)).thenReturn(Optional.empty());

    assertEquals("Unit not found",
        assertThrows(RuntimeException.class, () -> service.getInstalledParts(unitId)).getMessage());
  }

  @Test
  void aFittedPartCarriesItsLifeByTheStoresOwnWarningDays() {
    UUID unitId = UUID.randomUUID();
    AirsoftUnit unit = unitInTree(unitId);
    storeWarnsAt45Days();

    UUID partId = UUID.randomUUID();
    UUID rowId = UUID.randomUUID();
    Part spring = Part.builder().id(partId).name("M110 Spring").category(PartCategory.builder().name("Spring").build())
        .expectedLifespanDays(240).build();
    // 40 days left: due soon at 45 warning days, still good at the default 30.
    AirsoftUnitPart row = AirsoftUnitPart.builder().id(rowId).airsoftUnit(unit).tenant(store).part(spring)
        .status(UnitPartStatus.INSTALLED).installedDate(LocalDate.now().minusDays(200)).build();

    when(repository.findByAirsoftUnitIdAndStatus(unitId, UnitPartStatus.INSTALLED)).thenReturn(List.of(row));
    when(partInstanceRepository.findByInstalledUnitPart_IdIn(anyCollection()))
        .thenReturn(List.of(PartInstance.builder().barcode("SPR-000123").installedUnitPart(row).build()));
    UUID photoId = UUID.randomUUID();
    when(uploadService.latestAttachedIds(eq("PART"), anyCollection())).thenReturn(Map.of(partId, photoId));

    AirsoftUnitPartResponse r = service.getInstalledParts(unitId).get(0);

    assertEquals(partId, r.getPartId());
    assertEquals(240, r.getExpectedLifespanDays());
    assertEquals(200L, r.getDaysOnUnit());
    assertEquals(40L, r.getDaysLeft());
    assertEquals("DUE_SOON", r.getLifeStatus());
    assertEquals("SPR-000123", r.getBarcode());
    assertEquals(photoId, r.getPhotoUploadId()); // BE-44: the item's photo
  }

  @Test
  void aRemovedPartGetsItsDaysOnTheUnitButNoStatus() {
    UUID unitId = UUID.randomUUID();
    AirsoftUnit unit = unitInTree(unitId);
    storeWarnsAt45Days();

    Part head = Part.builder().id(UUID.randomUUID()).name("Piston Head").category(PartCategory.builder().name("Piston").build())
        .expectedLifespanDays(365).build();
    LocalDate installed = LocalDate.of(2026, 5, 16);
    AirsoftUnitPart row = AirsoftUnitPart.builder().id(UUID.randomUUID()).airsoftUnit(unit).tenant(store).part(head)
        .status(UnitPartStatus.REMOVED).installedDate(installed).removedDate(installed.plusDays(48)).build();

    when(repository.findByAirsoftUnitIdOrderByInstalledDateDesc(unitId)).thenReturn(List.of(row));

    AirsoftUnitPartResponse r = service.getHistory(unitId).get(0);

    assertEquals(48L, r.getDaysOnUnit());
    assertEquals(48L, r.getUsageDays());
    assertNull(r.getDaysLeft());
    assertNull(r.getLifeStatus());
    assertNull(r.getBarcode());
    assertNull(r.getPhotoUploadId());
  }
}
