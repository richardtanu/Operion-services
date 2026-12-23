package com.example.operion.module.part.controller;

import java.util.List;
import java.util.UUID;

import org.springframework.web.bind.annotation.*;

import com.example.operion.common.response.ApiResponse;
import com.example.operion.module.inventory.dto.StockMovementResponse;
import com.example.operion.module.inventory.services.PartStockService;
import com.example.operion.module.part.dto.CreatePartRequest;
import com.example.operion.module.part.dto.LinkCatalogPartRequest;
import com.example.operion.module.part.dto.PartResponse;
import com.example.operion.module.part.dto.PartsByCategoryResponse;
import com.example.operion.module.part.dto.RetirePartRequest;
import com.example.operion.module.part.dto.SetPartPhotoRequest;
import com.example.operion.module.part.dto.UpdateHqFlagsRequest;
import com.example.operion.module.part.dto.UpdatePartRequest;
import com.example.operion.module.part.service.PartService;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/parts")
@RequiredArgsConstructor
public class PartController {

        private final PartService service;

        private final PartStockService stockService;

        @PostMapping
        public ApiResponse<PartResponse> create(
                        @Valid @RequestBody CreatePartRequest request) {

                return ApiResponse
                                .<PartResponse>builder()
                                .success(true)
                                .message("Part created")
                                .data(service.create(request))
                                .build();
        }

        /** BE-26: {@code ?tenantId=} narrows HQ's list to one store. */
        @GetMapping
        public ApiResponse<List<PartResponse>> getAll(@RequestParam(required = false) UUID tenantId) {

                return ApiResponse
                                .<List<PartResponse>>builder()
                                .success(true)
                                .message("Parts fetched")
                                .data(service.getAll(tenantId))
                                .build();
        }

        /** BE-26: one item's stock history, newest first, with who moved it. */
        @GetMapping("/{partId}/movements")
        public ApiResponse<List<StockMovementResponse>> movements(
                        @PathVariable UUID partId,
                        @RequestParam(required = false) Integer limit) {

                return ApiResponse
                                .<List<StockMovementResponse>>builder()
                                .success(true)
                                .message("Stock movements fetched")
                                .data(stockService.movements(partId, limit))
                                .build();
        }

        @GetMapping("/grouped-by-category")
        public ApiResponse<List<PartsByCategoryResponse>> getAllGroupByCategory() {

                return ApiResponse
                                .<List<PartsByCategoryResponse>>builder()
                                .success(true)
                                .message("Parts fetched")
                                .data(service.getAllGroupByCategory())
                                .build();
        }

        @PutMapping("/{partId}")
        public ApiResponse<PartResponse> update(
                        @PathVariable UUID partId,
                        @RequestBody UpdatePartRequest request) {

                return ApiResponse
                                .<PartResponse>builder()
                                .success(true)
                                .message("Part updated")
                                .data(
                                                service.update(
                                                                partId,
                                                                request))
                                .build();
        }

        @PatchMapping("/{partId}/retire")
        public ApiResponse<PartResponse> retire(
                        @PathVariable UUID partId,
                        @Valid @RequestBody RetirePartRequest request) {

                return ApiResponse
                                .<PartResponse>builder()
                                .success(true)
                                .message("Part retired")
                                .data(service.retire(partId, request))
                                .build();
        }

        @PatchMapping("/{partId}/restore")
        public ApiResponse<PartResponse> restore(
                        @PathVariable UUID partId) {

                return ApiResponse
                                .<PartResponse>builder()
                                .success(true)
                                .message("Part restored")
                                .data(service.restore(partId))
                                .build();
        }

        /** BE-21: HQ admins mark an HQ item sold to stores and/or mandatory. */
        @PatchMapping("/{partId}/hq-flags")
        public ApiResponse<PartResponse> updateHqFlags(
                        @PathVariable UUID partId,
                        @RequestBody UpdateHqFlagsRequest request) {

                return ApiResponse
                                .<PartResponse>builder()
                                .success(true)
                                .message("HQ flags updated")
                                .data(service.updateHqFlags(partId, request))
                                .build();
        }

        /** BE-21: HQ admins link a store's part to the HQ catalog item it is (null unlinks). */
        @PatchMapping("/{partId}/catalog-link")
        public ApiResponse<PartResponse> linkToCatalog(
                        @PathVariable UUID partId,
                        @RequestBody LinkCatalogPartRequest request) {

                return ApiResponse
                                .<PartResponse>builder()
                                .success(true)
                                .message("Catalog link updated")
                                .data(service.linkToCatalog(partId, request))
                                .build();
        }

        /** BE-44: set an item's photo from an upload made with purpose PART_PHOTO (Manager+ or an ADMIN). */
        @PutMapping("/{partId}/photo")
        public ApiResponse<PartResponse> setPhoto(
                        @PathVariable UUID partId,
                        @RequestBody SetPartPhotoRequest request) {

                return ApiResponse
                                .<PartResponse>builder()
                                .success(true)
                                .message("Photo set")
                                .data(service.setPhoto(partId, request.getUploadId()))
                                .build();
        }

}
