package com.example.operion.module.part.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyCollection;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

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
import org.springframework.security.access.AccessDeniedException;

import com.example.operion.common.security.ScopeContext;
import com.example.operion.common.security.TenantContext;
import com.example.operion.module.auth.enums.Scope;
import com.example.operion.module.part.dto.PartResponse;
import com.example.operion.module.part.entity.Part;
import com.example.operion.module.part.entity.PartCategory;
import com.example.operion.module.part.repository.PartCategoryRepository;
import com.example.operion.module.part.repository.PartRepository;
import com.example.operion.module.part.repository.PartTypeRepository;
import com.example.operion.module.tenant.entity.Tenant;
import com.example.operion.module.tenant.repository.TenantRepository;
import com.example.operion.module.tenant.service.TenantHierarchyService;
import com.example.operion.module.unitpart.repository.AirsoftUnitPartRepository;
import com.example.operion.module.upload.entity.Upload;
import com.example.operion.module.upload.enums.UploadPurpose;
import com.example.operion.module.upload.service.UploadService;

/** BE-44: an item's photo is an upload attached as ("PART", item id); the latest one shows. */
@ExtendWith(MockitoExtension.class)
class PartServicePhotoTest {

  @Mock
  private PartRepository repository;
  @Mock
  private TenantRepository tenantRepository;
  @Mock
  private PartCategoryRepository categoryRepository;
  @Mock
  private PartTypeRepository partTypeRepository;
  @Mock
  private AirsoftUnitPartRepository unitPartRepository;
  @Mock
  private TenantHierarchyService tenantHierarchyService;
  @Mock
  private HqCatalogService hqCatalogService;
  @Mock
  private UploadService uploadService;

  @InjectMocks
  private PartService service;

  private final UUID storeId = UUID.randomUUID();
  private final UUID partId = UUID.randomUUID();
  private final UUID uploadId = UUID.randomUUID();
  private Part slide;

  @BeforeEach
  void signInAsManager() {
    TenantContext.setTenantId(storeId.toString());
    ScopeContext.setScope(Scope.MANAGER.name());
    Tenant store = Tenant.builder().id(storeId).name("Blitz Tactical").build();
    slide = Part.builder().id(partId).name("Hi-Capa Slide").tenant(store)
        .category(PartCategory.builder().name("External Mechanical").build()).build();
  }

  @AfterEach
  void signOut() {
    TenantContext.clear();
    ScopeContext.clear();
  }

  private Upload upload(String contentType) {
    return Upload.builder().id(uploadId).purpose(UploadPurpose.PART_PHOTO).contentType(contentType)
        .attachedType(PartService.PHOTO_ATTACHED_TYPE).attachedId(partId).build();
  }

  @Test
  void aManagerSetsTheStoresItemPhotoAndTheItemSaysSo() {
    when(repository.findByIdAndTenantId(partId, storeId)).thenReturn(Optional.of(slide));
    when(uploadService.attach(uploadId, UploadPurpose.PART_PHOTO, "PART", partId)).thenReturn(upload("image/jpeg"));
    when(uploadService.latestAttachedIds(eq("PART"), anyCollection())).thenReturn(Map.of(partId, uploadId));

    PartResponse response = service.setPhoto(partId, uploadId);

    assertEquals(uploadId, response.getPhotoUploadId());
  }

  @Test
  void aPdfIsNotAPhoto() {
    when(repository.findByIdAndTenantId(partId, storeId)).thenReturn(Optional.of(slide));
    when(uploadService.attach(uploadId, UploadPurpose.PART_PHOTO, "PART", partId)).thenReturn(upload("application/pdf"));

    RuntimeException e = assertThrows(RuntimeException.class, () -> service.setPhoto(partId, uploadId));
    assertEquals("An item's photo must be an image: JPEG, PNG or WebP", e.getMessage());
  }

  @Test
  void anotherStoresItemIsNotFoundAndNothingIsAttached() {
    when(repository.findByIdAndTenantId(partId, storeId)).thenReturn(Optional.empty());

    RuntimeException e = assertThrows(RuntimeException.class, () -> service.setPhoto(partId, uploadId));
    assertEquals("Part not found", e.getMessage());
    verify(uploadService, never()).attach(any(), any(), any(), any());
  }

  @Test
  void belowManagerCannotSetAPhoto() {
    ScopeContext.setScope(Scope.SUPERVISOR.name());

    assertThrows(AccessDeniedException.class, () -> service.setPhoto(partId, uploadId));
    verify(uploadService, never()).attach(any(), any(), any(), any());
  }

  @Test
  void anItemWithoutAPhotoSaysNull() {
    when(tenantHierarchyService.readScope(null)).thenReturn(List.of(storeId));
    when(repository.findByTenantIdInAndActiveTrue(List.of(storeId))).thenReturn(List.of(slide));

    assertNull(service.getAll(null).get(0).getPhotoUploadId());
  }
}
