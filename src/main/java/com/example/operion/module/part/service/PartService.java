package com.example.operion.module.part.service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;

import com.example.operion.common.security.CallerRoles;
import com.example.operion.common.security.ScopeContext;
import com.example.operion.common.security.TenantContext;
import com.example.operion.module.auth.enums.Role;
import com.example.operion.module.auth.enums.Scope;
import com.example.operion.module.part.dto.CreatePartRequest;
import com.example.operion.module.part.dto.LinkCatalogPartRequest;
import com.example.operion.module.part.dto.PartResponse;
import com.example.operion.module.part.dto.PartsByCategoryResponse;
import com.example.operion.module.part.dto.RetirePartRequest;
import com.example.operion.module.part.dto.UpdateHqFlagsRequest;
import com.example.operion.module.part.dto.UpdatePartRequest;
import com.example.operion.module.part.entity.Part;
import com.example.operion.module.part.entity.PartCategory;
import com.example.operion.module.part.entity.PartType;
import com.example.operion.module.part.repository.PartCategoryRepository;
import com.example.operion.module.part.repository.PartRepository;
import com.example.operion.module.part.repository.PartTypeRepository;
import com.example.operion.module.tenant.entity.Tenant;
import com.example.operion.module.tenant.repository.TenantRepository;
import com.example.operion.module.tenant.service.TenantHierarchyService;
import com.example.operion.module.unitpart.enums.UnitPartStatus;
import com.example.operion.module.unitpart.repository.AirsoftUnitPartRepository;
import com.example.operion.module.upload.entity.Upload;
import com.example.operion.module.upload.enums.UploadPurpose;
import com.example.operion.module.upload.service.UploadService;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class PartService {

        private final PartRepository repository;

        private final TenantRepository tenantRepository;

        private final PartCategoryRepository categoryRepository;

        private final PartTypeRepository partTypeRepository;

        private final AirsoftUnitPartRepository unitPartRepository;

        private final TenantHierarchyService tenantHierarchyService;

        private final HqCatalogService hqCatalogService;

        private final UploadService uploadService;

        /** BE-44: an item's photos are uploads attached as ("PART", item id); the latest is shown. */
        public static final String PHOTO_ATTACHED_TYPE = "PART";

        public PartResponse create(CreatePartRequest request) {

                requireItemEditor();

                if (request.getCategoryId() == null) {
                        throw new RuntimeException("Category is required");
                }

                if (request.getPartTypeId() == null) {
                        throw new RuntimeException("Part Type is required");
                }

                UUID tenantId = UUID.fromString(
                                TenantContext.getTenantId());

                Tenant tenant = tenantRepository
                                .findById(tenantId)
                                .orElseThrow();

                // BE-29: categories and types are HQ's, one list for the whole tree
                UUID rootId = tenantHierarchyService.getRootTenantId(tenantId);

                // PartCategory category;

                // if (request.getCategoryId() != null) {
                PartCategory category = categoryRepository
                                .findByIdAndTenantId(
                                                request.getCategoryId(),
                                                rootId)
                                .orElseThrow(() -> new RuntimeException(
                                                "Category not found"));
                // System.out.println(category);
                // }

                PartType partType = partTypeRepository
                                .findByIdAndTenantId(
                                                request.getPartTypeId(),
                                                rootId)
                                .orElseThrow(() -> new RuntimeException(
                                                "Part Type not found"));

                if (!partType.getCategory().getId().equals(category.getId())) {

                        throw new RuntimeException(
                                        "Selected Part Type does not belong to selected Category.");

                }
                // else if (request.getCategory() != null
                // && !request.getCategory().isBlank()) {
                // category = categoryRepository
                // .findByTenantIdAndName(
                // tenantId,
                // request.getCategory())
                // .orElseGet(() -> categoryRepository.save(
                // PartCategory.builder()
                // .tenant(tenant)
                // .name(request.getCategory())
                // .build()));
                // // System.out.println(category);
                // }
                // else {
                // throw new RuntimeException("Category is required");
                // }

                Part part = Part.builder()
                                .tenant(tenant)
                                .name(request.getName())
                                .brand(request.getBrand())
                                .category(category)
                                .partType(partType)
                                .legacyCategory(category.getName())
                                .minimumStock(request.getMinimumStock())
                                .reorderQuantity(request.getReorderQuantity())
                                .manualDailyUsage(request.getManualDailyUsage())
                                .manualReorderPoint(request.getManualReorderPoint())
                                .expectedLifespanDays(request.getExpectedLifespanDays())
                                .notes(request.getNotes())
                                .build();

                Part saved = repository.save(part);

                return map(saved);
        }

        /** {@code tenantId} (BE-26): one store inside the caller's tree; null = the whole tree. */
        public List<PartResponse> getAll(UUID tenantId) {

                List<UUID> tenantIds = tenantHierarchyService.readScope(tenantId);

                List<Part> parts = repository.findByTenantIdInAndActiveTrue(tenantIds);

                Map<UUID, UUID> photos = photosOf(parts);

                return parts.stream()
                                .map(part -> map(part, photos))
                                .toList();
        }

        public List<PartsByCategoryResponse> getAllGroupByCategory() {

                UUID tenantId = UUID.fromString(
                                TenantContext.getTenantId());

                List<UUID> tenantIds = tenantHierarchyService.getEffectiveTenantIds(tenantId);

                List<Part> parts = repository.findByTenantIdInAndActiveTrue(tenantIds);

                Map<UUID, UUID> photos = photosOf(parts);

                Map<UUID, List<Part>> byCategoryId = parts.stream()
                                .collect(Collectors.groupingBy(
                                                p -> p.getCategory().getId(),
                                                LinkedHashMap::new,
                                                Collectors.toList()));

                return byCategoryId.values()
                                .stream()
                                .map(group -> {

                                        PartCategory category = group.get(0).getCategory();

                                        return PartsByCategoryResponse.builder()
                                                        .categoryId(category.getId())
                                                        .categoryName(category.getName())
                                                        .parts(group.stream().map(part -> map(part, photos)).toList())
                                                        .build();
                                })
                                .sorted(Comparator.comparing(
                                                PartsByCategoryResponse::getCategoryName,
                                                Comparator.nullsLast(String.CASE_INSENSITIVE_ORDER)))
                                .toList();
        }

        /**
         * BE-44: give an item its photo (the brief's one per part in the
         * catalogue). Who: as for editing the item (Manager+ or an ADMIN), on an
         * item of the caller's own store. The upload must be the caller's own,
         * not attached yet, made with purpose PART_PHOTO, and an image. A newer
         * photo replaces the one shown; older ones stay attached.
         */
        @Transactional
        public PartResponse setPhoto(UUID partId, UUID uploadId) {

                requireItemEditor();

                if (uploadId == null) {
                        throw new RuntimeException("Upload is required");
                }

                UUID tenantId = UUID.fromString(
                                TenantContext.getTenantId());

                Part part = repository
                                .findByIdAndTenantId(partId, tenantId)
                                .orElseThrow(() -> new RuntimeException("Part not found"));

                Upload upload = uploadService.attach(
                                uploadId,
                                UploadPurpose.PART_PHOTO,
                                PHOTO_ATTACHED_TYPE,
                                part.getId());

                if (upload.getContentType() == null || !upload.getContentType().startsWith("image/")) {
                        throw new RuntimeException("An item's photo must be an image: JPEG, PNG or WebP");
                }

                // attach clears the persistence context (its conditional UPDATE),
                // so read the item again before mapping its lazy category and type
                return map(repository.findByIdAndTenantId(partId, tenantId).orElseThrow());
        }

        private Map<UUID, UUID> photosOf(List<Part> parts) {

                return uploadService.latestAttachedIds(
                                PHOTO_ATTACHED_TYPE,
                                parts.stream().map(Part::getId).toList());
        }

        private PartResponse map(Part part) {

                return map(part, photosOf(List.of(part)));
        }

        private PartResponse map(Part part, Map<UUID, UUID> photos) {

                PartCategory category = part.getCategory();
                PartType partType = part.getPartType();

                return PartResponse.builder()
                                .id(part.getId())
                                .name(part.getName())
                                .brand(part.getBrand())

                                .category(category != null ? category.getName() : null)
                                .categoryId(category != null ? category.getId() : null)
                                .categoryName(category != null ? category.getName() : null)

                                .partTypeId(partType != null ? partType.getId() : null)
                                .partTypeName(partType != null ? partType.getName() : null)
                                .expectedLifespanDays(part.getExpectedLifespanDays())
                                .currentStock(part.getCurrentStock())
                                .minimumStock(part.getMinimumStock())
                                .reorderQuantity(part.getReorderQuantity())
                                .manualDailyUsage(part.getManualDailyUsage())
                                .manualReorderPoint(part.getManualReorderPoint())
                                .notes(part.getNotes())
                                .retired(part.getRetired())
                                .retiredAt(part.getRetiredAt())
                                .catalogPartId(part.getCatalogPart() != null ? part.getCatalogPart().getId() : null)
                                .soldByHq(hqCatalogService.isSoldByHq(part))
                                .mandatoryFromHq(hqCatalogService.isMandatoryFromHq(part))
                                .tenantId(part.getTenant().getId())
                                .tenantName(part.getTenant().getName())
                                .hqPrice(hqCatalogService.canSeeHqPrice() ? hqCatalogService.hqPriceOf(part) : null)
                                .photoUploadId(photos.get(part.getId()))
                                .build();
        }

        /**
         * BE-21: HQ marks one of its own items as sold to stores and/or
         * mandatory (stores must buy it from HQ). HQ admins only; a store's
         * part isn't found here, because the flags live on HQ rows.
         */
        @Transactional
        public PartResponse updateHqFlags(UUID partId, UpdateHqFlagsRequest request) {

                hqCatalogService.requireHqCatalogAdmin();

                UUID tenantId = UUID.fromString(TenantContext.getTenantId());

                Part part = repository
                                .findByIdAndTenantId(partId, tenantId)
                                .orElseThrow(() -> new RuntimeException("Part not found"));

                boolean sold = request.getSoldByHq() != null ? request.getSoldByHq() : part.isSoldByHq();
                boolean mandatory = request.getMandatoryFromHq() != null
                                ? request.getMandatoryFromHq()
                                : part.isMandatoryFromHq();

                if (mandatory && !sold) {
                        throw new RuntimeException(
                                        "An item stores must buy from HQ has to be sold by HQ too");
                }

                // BE-28: HQ's price; an item can't be sold without one
                if (request.getPrice() != null && request.getPrice().signum() <= 0) {
                        throw new RuntimeException("HQ's price must be more than 0");
                }

                BigDecimal price = request.getPrice() != null ? request.getPrice() : part.getHqPrice();

                if (sold && price == null) {
                        throw new RuntimeException("Set HQ's price before selling this item");
                }

                part.setSoldByHq(sold);
                part.setMandatoryFromHq(mandatory);
                part.setHqPrice(price);

                return map(repository.save(part));
        }

        /**
         * BE-21: say which HQ catalog item an existing store part is, so the
         * store's first order of it doesn't create a second "6mm BBs".
         * HQ admins: any store item in their tree, link, re-link or unlink.
         * BE-25: the store's own MANAGER+ may also link their own unlinked item
         * to an item HQ sells, but never change or remove a link (unlinking
         * takes an item out of the mandatory-from-HQ rule). For everyone: one
         * store item per HQ item, and both counted the same way.
         */
        @Transactional
        public PartResponse linkToCatalog(UUID partId, LinkCatalogPartRequest request) {

                if (!hqCatalogService.isHqCatalogAdmin()) {
                        return linkOwnItem(partId, request);
                }

                UUID rootId = UUID.fromString(TenantContext.getTenantId());
                List<UUID> tree = tenantHierarchyService.getEffectiveTenantIds(rootId);

                Part part = repository.findById(partId)
                                .filter(p -> tree.contains(p.getTenant().getId()))
                                .filter(p -> !p.getTenant().getId().equals(rootId))
                                .orElseThrow(() -> new RuntimeException("Part not found"));

                if (request.getCatalogPartId() == null) {
                        part.setCatalogPart(null);
                        return map(repository.save(part));
                }

                Part item = repository.findByIdAndTenantId(request.getCatalogPartId(), rootId)
                                .orElseThrow(() -> new RuntimeException("Catalog item not found"));

                return link(part, item);
        }

        /** BE-25: the Store Manager's path — create a link only, own store, to an item HQ sells. */
        private PartResponse linkOwnItem(UUID partId, LinkCatalogPartRequest request) {

                UUID tenantId = UUID.fromString(TenantContext.getTenantId());

                if (!ScopeContext.hasAtLeast(Scope.MANAGER)) {
                        throw new AccessDeniedException("Only Manager-level users or higher can link an item to HQ's catalog");
                }

                Part part = repository.findByIdAndTenantId(partId, tenantId)
                                .orElseThrow(() -> new RuntimeException("Part not found"));

                if (part.getCatalogPart() != null || request.getCatalogPartId() == null) {
                        throw new AccessDeniedException("Only HQ can change or remove an item's link to HQ's catalog");
                }

                UUID rootId = tenantHierarchyService.getRootTenantId(tenantId);

                Part item = repository.findByIdAndTenantId(request.getCatalogPartId(), rootId)
                                .orElseThrow(() -> new RuntimeException("Catalog item not found"));

                if (!item.isSoldByHq()) {
                        throw new RuntimeException("Only items HQ sells can be linked: " + item.getName());
                }

                return link(part, item);
        }

        private PartResponse link(Part part, Part item) {

                // BE-25: a consumable counted in bulk can't be the same thing as a per-unit item
                if (part.isConsumable() != item.isConsumable()) {
                        throw new RuntimeException("These two items are counted differently");
                }

                repository.findByTenantIdAndCatalogPartId(part.getTenant().getId(), item.getId())
                                .filter(other -> !other.getId().equals(part.getId()))
                                .ifPresent(other -> {
                                        throw new RuntimeException("This store already has an item linked to "
                                                        + item.getName() + ": " + other.getName());
                                });

                part.setCatalogPart(item);

                return map(repository.save(part));
        }

        /** BE-25: items are the store's MANAGER+'s, or an ADMIN's. */
        private static void requireItemEditor() {

                if (!ScopeContext.hasAtLeast(Scope.MANAGER) && !CallerRoles.hasAny(Role.ADMIN)) {
                        throw new AccessDeniedException("Only Manager-level users or higher, or admins, can add or edit items");
                }
        }

        /** BE-25: retiring takes an item out of use, so the store's OWNER+, or an ADMIN. */
        private static void requireItemRetirer() {

                if (!ScopeContext.hasAtLeast(Scope.OWNER) && !CallerRoles.hasAny(Role.ADMIN)) {
                        throw new AccessDeniedException("Only Owner-level users or higher, or admins, can retire or restore items");
                }
        }

        @Transactional
        public PartResponse update(
                        UUID partId,
                        UpdatePartRequest request) {

                requireItemEditor();

                UUID tenantId = UUID.fromString(
                                TenantContext.getTenantId());

                Part part = repository
                                .findByIdAndTenantId(
                                                partId,
                                                tenantId)
                                .orElseThrow(() -> new RuntimeException("Part not found"));

                /*
                 * Determine final category (BE-29: from HQ's one list)
                 */

                UUID rootId = tenantHierarchyService.getRootTenantId(tenantId);

                PartCategory finalCategory = part.getCategory();

                if (request.getCategoryId() != null) {

                        finalCategory = categoryRepository
                                        .findByIdAndTenantId(
                                                        request.getCategoryId(),
                                                        rootId)
                                        .orElseThrow(() -> new RuntimeException("Category not found"));
                }

                /*
                 * Determine final part type
                 */

                PartType finalPartType = part.getPartType();

                if (request.getPartTypeId() != null) {

                        finalPartType = partTypeRepository
                                        .findByIdAndTenantId(
                                                        request.getPartTypeId(),
                                                        rootId)
                                        .orElseThrow(() -> new RuntimeException("Part Type not found"));
                }

                /*
                 * Category changed?
                 * Then PartType MUST also be supplied.
                 */

                if (request.getCategoryId() != null &&
                                request.getPartTypeId() == null) {

                        throw new RuntimeException(
                                        "Changing category requires selecting a compatible Part Type.");
                }

                /*
                 * Validate relationship
                 */

                if (!finalPartType.getCategory()
                                .getId()
                                .equals(finalCategory.getId())) {

                        throw new RuntimeException(
                                        "Selected Part Type does not belong to selected Category.");
                }

                /*
                 * Apply changes
                 */

                part.setCategory(finalCategory);
                part.setLegacyCategory(finalCategory.getName());
                part.setPartType(finalPartType);

                if (request.getName() != null && !request.getName().isBlank())

                {
                        part.setName(request.getName().trim());
                }

                if (request.getManufacturer() != null && !request.getManufacturer().isBlank()) {

                        part.setBrand(request.getManufacturer().trim());
                }

                if (request.getExpectedLifespan() != null) {
                        part.setExpectedLifespanDays(
                                        request.getExpectedLifespan());
                }

                if (request.getMinimumStock() != null) {
                        part.setMinimumStock(
                                        request.getMinimumStock());
                }

                if (request.getReorderQuantity() != null) {
                        part.setReorderQuantity(
                                        request.getReorderQuantity());
                }

                if (request.getManualDailyUsage() != null) {
                        part.setManualDailyUsage(
                                        request.getManualDailyUsage());
                }

                if (request.getManualReorderPoint() != null) {
                        part.setManualReorderPoint(
                                        request.getManualReorderPoint());
                }

                if (request.getNotes() != null) {
                        part.setNotes(request.getNotes().trim());
                }

                return

                map(repository.save(part));
        }

        @Transactional
        public PartResponse retire(
                        UUID partId,
                        RetirePartRequest request) {

                requireItemRetirer();

                UUID tenantId = UUID.fromString(
                                TenantContext.getTenantId());

                Part part = repository
                                .findByIdAndTenantId(
                                                partId,
                                                tenantId)
                                .orElseThrow(() -> new RuntimeException("Part not found"));

                if (part.getCurrentStock() > 0) {

                        throw new RuntimeException(
                                        "Cannot retire part while stock still exists.");
                }

                if (unitPartRepository.existsByPartIdAndStatus(
                                partId,
                                UnitPartStatus.INSTALLED)) {

                        throw new RuntimeException(
                                        "Cannot retire because this part is currently installed.");
                }

                part.setRetired(true);
                part.setRetiredAt(LocalDateTime.now());
                part.setRetirementReason(request.getReason());

                return map(repository.save(part));
        }

        @Transactional
        public PartResponse restore(UUID partId) {

                requireItemRetirer();

                UUID tenantId = UUID.fromString(
                                TenantContext.getTenantId());

                Part part = repository
                                .findByIdAndTenantId(
                                                partId,
                                                tenantId)
                                .orElseThrow(() -> new RuntimeException("Part not found"));

                if (!Boolean.TRUE.equals(part.getRetired())) {

                        throw new RuntimeException("Part is not retired.");
                }

                part.setActive(true);
                part.setRetired(false);
                part.setRetiredAt(null);
                part.setRetirementReason(null);

                return map(repository.save(part));
        }

}
