package com.example.operion.module.unitpart.service;

import com.example.operion.common.security.MaintenanceAccess;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

import org.springframework.stereotype.Service;

import com.example.operion.common.security.TenantContext;
import com.example.operion.module.airsoft.entity.AirsoftUnit;
import com.example.operion.module.airsoft.repository.AirsoftUnitRepository;
import com.example.operion.module.airsoft.service.UnitOperationalRuleService;
import com.example.operion.module.analytics.service.UnitHealthService;
import com.example.operion.module.inventory.dto.StockAdjustmentRequest;
import com.example.operion.module.inventory.enums.StockMovementType;
import com.example.operion.module.inventory.enums.StockReferenceType;
import com.example.operion.module.inventory.services.PartStockService;
import com.example.operion.module.maintenance.service.MaintenancePolicyService;
import com.example.operion.module.maintenance.service.PartLifeRule;
import com.example.operion.module.part.entity.Part;
import com.example.operion.module.part.repository.PartRepository;
import com.example.operion.module.part.service.PartService;
import com.example.operion.module.upload.service.UploadService;
import com.example.operion.module.parthistory.entity.PartConditionHistory;
import com.example.operion.module.parthistory.repository.PartConditionHistoryRepository;
import com.example.operion.module.partinstance.entity.PartInstance;
import com.example.operion.module.partinstance.repository.PartInstanceRepository;
import com.example.operion.module.partinstance.service.PartInstanceService;
import com.example.operion.module.serviceevent.entity.ServiceEvent;
import com.example.operion.module.serviceevent.enums.ServiceEventType;
import com.example.operion.module.serviceevent.repository.ServiceEventRepository;
import com.example.operion.module.tenant.entity.Tenant;
import com.example.operion.module.tenant.repository.TenantRepository;
import com.example.operion.module.tenant.service.TenantHierarchyService;
import com.example.operion.module.unitpart.dto.AirsoftUnitPartResponse;
import com.example.operion.module.unitpart.dto.InstallPartRequest;
import com.example.operion.module.unitpart.dto.ReplacePartRequest;
import com.example.operion.module.unitpart.dto.UpdatePartConditionRequest;
import com.example.operion.module.unitpart.entity.AirsoftUnitPart;
import com.example.operion.module.unitpart.enums.UnitPartStatus;
import com.example.operion.module.unitpart.repository.AirsoftUnitPartRepository;
import com.example.operion.module.workorder.dto.CreateWorkOrderRequest;
import com.example.operion.module.workorder.entity.WorkOrder;
import com.example.operion.module.workorder.enums.WorkOrderPriority;
import com.example.operion.module.workorder.enums.WorkOrderStatus;
import com.example.operion.module.workorder.repository.WorkOrderRepository;
import com.example.operion.module.workorder.service.WorkOrderService;

import jakarta.transaction.Transactional;

import com.example.operion.module.unitpart.enums.PartCondition;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class AirsoftUnitPartService {

        private final UnitOperationalRuleService operationalRuleService;

        private final UnitHealthService unitHealthService;

        private final AirsoftUnitPartRepository repository;

        private final TenantRepository tenantRepository;

        private final AirsoftUnitRepository airsoftUnitRepository;

        private final PartRepository partRepository;

        private final PartConditionHistoryRepository historyRepository;

        private final WorkOrderService workOrderService;

        private final WorkOrderRepository workOrderRepository;

        private final ServiceEventRepository serviceEventRepository;

        private final PartStockService stockAdjustmentRequest;

        private final PartInstanceService partInstanceService;

        private final PartInstanceRepository partInstanceRepository;

        private final TenantHierarchyService tenantHierarchyService;

        private final MaintenancePolicyService maintenancePolicyService;

        private final UploadService uploadService;

        @Transactional
        public AirsoftUnitPartResponse installPart(
                        InstallPartRequest request) {

                MaintenanceAccess.require();

                UUID tenantId = UUID.fromString(
                                TenantContext.getTenantId());

                Tenant tenant = tenantRepository
                                .findById(tenantId)
                                .orElseThrow();

                AirsoftUnit unit = airsoftUnitRepository
                                .findByIdAndTenantId(request.getAirsoftUnitId(), tenantId)
                                .orElseThrow();

                Part part = partRepository
                                .findByIdAndTenantId(
                                                request.getPartId(),
                                                tenantId)
                                .orElseThrow(() -> new RuntimeException("Replacement part not found"));

                UUID partTypeId = part.getPartType().getId();

                boolean installedSomewhere = repository.existsByPartIdAndStatus(
                                part.getId(),
                                UnitPartStatus.INSTALLED);

                if (installedSomewhere) {
                        throw new RuntimeException(
                                        "This physical part is already installed on another unit.");
                }

                boolean alreadyInstalled = repository
                                .existsByAirsoftUnitIdAndPart_PartType_IdAndStatus(
                                                unit.getId(),
                                                partTypeId,
                                                UnitPartStatus.INSTALLED);

                if (alreadyInstalled) {
                        throw new RuntimeException(
                                        "Unit already has this part type installed: " + part.getPartType().getName());
                }

                PartInstance instance = null;

                if (request.getBarcode() != null && !request.getBarcode().isBlank()) {

                        instance = partInstanceService.findByBarcodeForInstall(
                                        request.getBarcode(),
                                        part.getId());
                }

                AirsoftUnitPart installedPart = AirsoftUnitPart.builder()
                                .tenant(tenant)
                                .airsoftUnit(unit)
                                .part(part)
                                .status(UnitPartStatus.INSTALLED)
                                .installedDate(
                                                request.getInstalledDate())
                                .notes(request.getNotes())
                                .build();

                AirsoftUnitPart saved = repository.save(installedPart);

                if (instance != null) {
                        partInstanceService.markInstalled(instance, saved);
                }

                stockAdjustmentRequest.adjustStock(
                                part,
                                -1,
                                StockMovementType.MAINTENANCE_USAGE,
                                StockReferenceType.UNIT_INSTALL,
                                saved.getId(),
                                "Installed on " + unit.getName());

                return map(saved);
        }

        @Transactional
        public AirsoftUnitPartResponse replacePart(
                        UUID installedPartId,
                        ReplacePartRequest request) {

                MaintenanceAccess.require();

                UUID tenantId = UUID.fromString(
                                TenantContext.getTenantId());

                /*
                 * FIND INSTALLED PART
                 */
                AirsoftUnitPart oldInstalledPart = repository
                                .findByIdAndTenantId(
                                                installedPartId,
                                                tenantId)
                                .orElseThrow(() -> new RuntimeException(
                                                "Installed part not found"));

                /*
                 * VALIDATE INSTALLED STATUS
                 */
                if (oldInstalledPart.getStatus() != UnitPartStatus.INSTALLED) {

                        throw new RuntimeException(
                                        "Part is not currently installed");
                }

                /*
                 * STORE PREVIOUS CONDITION
                 */
                PartCondition previousCondition = oldInstalledPart.getCondition();

                /*
                 * FIND REPLACEMENT PART
                 */
                Part newPart = partRepository
                                .findById(request.getNewPartId())
                                .orElseThrow(() -> new RuntimeException(
                                                "Replacement part not found"));

                /*
                 * VALIDATE SAME PART TYPE
                 */
                if (!oldInstalledPart.getPart()
                                .getPartType()
                                .getId()
                                .equals(newPart.getPartType().getId())) {

                        throw new RuntimeException(
                                        "Replacement part must have the same Part Type.");
                }

                /*
                 * PREVENT REPLACING WITH SAME PART
                 */
                if (oldInstalledPart.getPart()
                                .getId()
                                .equals(newPart.getId())) {

                        throw new RuntimeException(
                                        "Cannot replace a part with itself.");
                }

                /*
                 * ENSURE REPLACEMENT PART IS NOT ALREADY INSTALLED
                 */
                boolean alreadyInstalled = repository.existsByPartIdAndStatus(
                                newPart.getId(),
                                UnitPartStatus.INSTALLED);

                AirsoftUnitPart installed = repository
                                .findByPartIdAndTenantIdAndStatus(
                                                newPart.getId(),
                                                tenantId,
                                                UnitPartStatus.INSTALLED)
                                .orElse(null);

                if (installed != null) {

                        throw new RuntimeException(
                                        "Replacement part is already installed on unit: "
                                                        + installed.getAirsoftUnit().getName());
                }

                /*
                 * REMOVE OLD PART
                 */
                oldInstalledPart.setStatus(
                                UnitPartStatus.REMOVED);

                oldInstalledPart.setRemovedDate(
                                request.getRemovedDate());

                oldInstalledPart.setCondition(
                                request.getRemovedPartCondition());

                oldInstalledPart.setTechnicianAssessment(
                                request.getTechnicianAssessment());

                repository.save(oldInstalledPart);

                /*
                 * SAVE CONDITION HISTORY
                 */
                PartConditionHistory history = PartConditionHistory.builder()
                                .airsoftUnitPart(oldInstalledPart)
                                .previousCondition(previousCondition)
                                .newCondition(request.getRemovedPartCondition())
                                .reason(request.getReason())
                                .technicianAssessment(request.getTechnicianAssessment())
                                .build();

                historyRepository.save(history);

                /*
                 * RESOLVE OPTIONAL BARCODE INSTANCE
                 */
                PartInstance instance = null;

                if (request.getBarcode() != null && !request.getBarcode().isBlank()) {

                        instance = partInstanceService.findByBarcodeForInstall(
                                        request.getBarcode(),
                                        newPart.getId());
                }

                /*
                 * INSTALL NEW PART
                 */
                AirsoftUnitPart replacement = AirsoftUnitPart.builder()
                                .tenant(oldInstalledPart.getTenant())
                                .airsoftUnit(oldInstalledPart.getAirsoftUnit())
                                .part(newPart)
                                .status(UnitPartStatus.INSTALLED)
                                .condition(PartCondition.GOOD)
                                .installedDate(request.getInstalledDate())
                                .notes(request.getNotes())
                                .build();

                AirsoftUnitPart saved = repository.save(replacement);

                if (instance != null) {
                        partInstanceService.markInstalled(instance, saved);
                }

                /*
                 * RESOLVE OPTIONAL WORK ORDER
                 */
                WorkOrder linkedWorkOrder = null;

                if (request.getWorkOrderId() != null) {

                        linkedWorkOrder = workOrderRepository
                                        .findByIdAndTenantId(
                                                        request.getWorkOrderId(),
                                                        oldInstalledPart.getTenant().getId())
                                        .orElseThrow(() -> new RuntimeException("Work order not found"));
                }

                /*
                 * CREATE SERVICE EVENT
                 */
                ServiceEvent serviceEvent = ServiceEvent.builder()
                                .tenant(oldInstalledPart.getTenant())
                                .airsoftUnit(oldInstalledPart.getAirsoftUnit())
                                .workOrder(linkedWorkOrder)
                                .eventType(ServiceEventType.REPAIR)
                                .issue("Part replacement")
                                .actionTaken(
                                                "Replaced "
                                                                + oldInstalledPart.getPart().getName()
                                                                + " with "
                                                                + newPart.getName())
                                .serviceDate(LocalDate.now())
                                .build();

                serviceEventRepository.save(serviceEvent);

                /*
                 * RECALCULATE UNIT HEALTH
                 */
                unitHealthService.recalculateHealth(
                                saved.getAirsoftUnit());

                /*
                 * RE-EVALUATE OPERATIONAL STATUS
                 */
                operationalRuleService.evaluate(
                                saved.getAirsoftUnit());

                /*
                 * AUTO COMPLETE WORK ORDER
                 */
                workOrderService.autoCompleteForPart(
                                oldInstalledPart.getId());

                /*
                 * CONSUME INVENTORY
                 */
                stockAdjustmentRequest.consumeStock(
                                newPart,
                                request.getWorkOrderId(),
                                "Replacement during maintenance");

                return map(saved);
        }

        /**
         * BE-43: the unit must be in the caller's tree (own store and the stores
         * below it), like every other read since BE-26; before, any signed-in
         * user with a unit's id could read its parts from any store.
         */
        public List<AirsoftUnitPartResponse> getInstalledParts(UUID unitId) {

                AirsoftUnit unit = findUnitInCallerTree(unitId);

                return mapAll(
                                repository.findByAirsoftUnitIdAndStatus(
                                                unit.getId(),
                                                UnitPartStatus.INSTALLED),
                                unit);
        }

        /** Outside the caller's tree, or no such unit: 400 "Unit not found" either way, so ids can't be probed. */
        private AirsoftUnit findUnitInCallerTree(UUID unitId) {

                UUID callerTenantId = UUID.fromString(TenantContext.getTenantId());

                return airsoftUnitRepository.findById(unitId)
                                .filter(unit -> tenantHierarchyService
                                                .getEffectiveTenantIds(callerTenantId)
                                                .contains(unit.getTenant().getId()))
                                .orElseThrow(() -> new RuntimeException("Unit not found"));
        }

        /** One unit's rows: its store's warning days read once, barcodes in one query. */
        private List<AirsoftUnitPartResponse> mapAll(List<AirsoftUnitPart> rows, AirsoftUnit unit) {

                int warningDays = maintenancePolicyService
                                .getPolicyFor(unit.getTenant().getId())
                                .getPartEndOfLifeWarningDays();

                Map<UUID, String> barcodes = barcodesOf(rows.stream().map(AirsoftUnitPart::getId).toList());

                // BE-44: each fitted item's photo, in one query
                Map<UUID, UUID> photos = uploadService.latestAttachedIds(
                                PartService.PHOTO_ATTACHED_TYPE,
                                rows.stream().map(row -> row.getPart().getId()).distinct().toList());

                return rows.stream()
                                .map(row -> map(row, warningDays, barcodes.get(row.getId()), photos.get(row.getPart().getId())))
                                .toList();
        }

        private Map<UUID, String> barcodesOf(Collection<UUID> unitPartIds) {

                if (unitPartIds.isEmpty()) {
                        return Map.of();
                }

                return partInstanceRepository.findByInstalledUnitPart_IdIn(unitPartIds)
                                .stream()
                                .collect(Collectors.toMap(
                                                instance -> instance.getInstalledUnitPart().getId(),
                                                PartInstance::getBarcode,
                                                (first, second) -> first));
        }

        /** A single row, after a write: its own store's warning days and barcode. */
        private AirsoftUnitPartResponse map(AirsoftUnitPart item) {

                int warningDays = maintenancePolicyService
                                .getPolicyFor(item.getTenant().getId())
                                .getPartEndOfLifeWarningDays();

                String barcode = item.getId() == null ? null : barcodesOf(List.of(item.getId())).get(item.getId());

                UUID photo = uploadService.latestAttachedIds(
                                PartService.PHOTO_ATTACHED_TYPE,
                                List.of(item.getPart().getId())).get(item.getPart().getId());

                return map(item, warningDays, barcode, photo);
        }

        private AirsoftUnitPartResponse map(
                        AirsoftUnitPart item,
                        int warningDays,
                        String barcode,
                        UUID photoUploadId) {

                Long usageDays = null;
                String categoryName = null;
                UUID categoryId = null;

                String partTypeName = null;
                UUID partTypeId = null;

                if (item.getPart().getCategory() != null) {
                        categoryName = item.getPart().getCategory().getName();
                        categoryId = item.getPart().getCategory().getId();
                }

                if (item.getPart().getPartType() != null) {

                        partTypeName = item.getPart().getPartType().getName();
                        partTypeId = item.getPart().getPartType().getId();
                }

                if (item.getInstalledDate() != null &&
                                item.getRemovedDate() != null) {

                        usageDays = ChronoUnit.DAYS.between(
                                        item.getInstalledDate(),
                                        item.getRemovedDate());
                }

                // BE-43: age against the expected lifespan. A fitted part is
                // measured to today; one taken off only gets its days on the
                // unit (its status then would say nothing about the unit).
                boolean fitted = item.getStatus() == UnitPartStatus.INSTALLED;

                PartLifeRule.Result life = PartLifeRule.evaluate(
                                item.getInstalledDate(),
                                fitted ? LocalDate.now() : item.getRemovedDate(),
                                item.getPart().getExpectedLifespanDays(),
                                warningDays);

                return AirsoftUnitPartResponse.builder()
                                .airsoftUnitPartId(item.getId())
                                .unitName(item.getAirsoftUnit().getName())
                                .partId(item.getPart().getId())
                                .partName(item.getPart().getName())
                                .expectedLifespanDays(item.getPart().getExpectedLifespanDays())
                                .daysOnUnit(life.daysOnUnit())
                                .daysLeft(fitted ? life.daysLeft() : null)
                                .lifeStatus(fitted && life.status() != null ? life.status().name() : null)
                                .barcode(barcode)
                                .photoUploadId(photoUploadId)
                                .partTypeId(partTypeId)
                                .partTypeName(partTypeName)
                                .brand(
                                                item.getPart().getBrand())
                                .category(categoryName)
                                .categoryId(categoryId)
                                .categoryName(categoryName)
                                .status(item.getStatus().name())
                                .installedDate(
                                                item.getInstalledDate())
                                .removedDate(item.getRemovedDate())

                                .condition(
                                                item.getCondition() != null
                                                                ? item.getCondition().name()
                                                                : null)

                                .technicianAssessment(
                                                item.getTechnicianAssessment())
                                .notes(item.getNotes())
                                .usageDays(usageDays)

                                .build();
        }

        /** BE-43: inside the caller's tree, like {@link #getInstalledParts}. */
        public List<AirsoftUnitPartResponse> getHistory(UUID unitId) {

                AirsoftUnit unit = findUnitInCallerTree(unitId);

                return mapAll(
                                repository.findByAirsoftUnitIdOrderByInstalledDateDesc(
                                                unit.getId()),
                                unit);
        }

        public AirsoftUnitPartResponse updateCondition(
                        UUID unitPartId,
                        UpdatePartConditionRequest request) {

                MaintenanceAccess.require();

                // AirsoftUnitPart item = repository.findById(unitPartId)
                // .orElseThrow();

                UUID tenantId = UUID.fromString(
                                TenantContext.getTenantId());

                AirsoftUnitPart item = repository
                                .findByIdAndTenantId(
                                                unitPartId,
                                                tenantId)
                                .orElseThrow(() -> new RuntimeException(
                                                "Installed part not found"));

                PartCondition previousCondition = item.getCondition();

                item.setCondition(
                                request.getCondition());

                item.setTechnicianAssessment(
                                request.getTechnicianAssessment());

                AirsoftUnitPart saved = repository.save(item);

                /*
                 * SAVE HISTORY
                 */

                PartConditionHistory history = PartConditionHistory.builder()
                                .airsoftUnitPart(saved)
                                .previousCondition(
                                                previousCondition)
                                .newCondition(
                                                request.getCondition())
                                .reason(request.getReason())
                                .technicianAssessment(
                                                request.getTechnicianAssessment())
                                .build();

                historyRepository.save(history);

                /*
                 * RECALCULATE HEALTH
                 */

                unitHealthService.recalculateHealth(
                                saved.getAirsoftUnit());

                /*
                 * RE-EVALUATE OPERATIONAL STATUS
                 */

                operationalRuleService.evaluate(
                                saved.getAirsoftUnit());

                if (request.getCondition() == PartCondition.FAILED) {

                        UUID unitId = saved.getAirsoftUnit().getId();

                        boolean alreadyOpen = workOrderService.hasOpenWorkOrder(
                                        unitId);

                        if (!alreadyOpen) {

                                CreateWorkOrderRequest wo = new CreateWorkOrderRequest();

                                wo.setAirsoftUnitId(unitId);

                                wo.setPriority(WorkOrderPriority.CRITICAL);

                                wo.setTitle("Replace Failed Part");

                                wo.setDescription(saved.getPart().getName()
                                                + " marked as FAILED and requires replacement");

                                workOrderService.create(wo);
                        }
                }

                return map(saved);
        }
}