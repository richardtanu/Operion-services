package com.example.operion.module.unitpart.dto;

import java.time.LocalDate;
import java.util.UUID;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Builder
public class AirsoftUnitPartResponse {

  private UUID airsoftUnitPartId;

  private String unitName;

  private String partName;

  private UUID partTypeId;

  private String partTypeName;

  private String brand;

  private String category;

  private UUID categoryId;

  private String categoryName;

  private String status;

  private LocalDate installedDate;

  private String notes;

  private Long usageDays;

  private LocalDate removedDate;

  private String condition;

  private String technicianAssessment;

  // ---- BE-43: the unit parts map ----

  /** The item (stock row) fitted; airsoftUnitPartId is the fitting. */
  private UUID partId;

  /** The item's expected lifespan in days; null when none is set. */
  private Integer expectedLifespanDays;

  /** Install date to today (fitted) or to the removal date (taken off). */
  private Long daysOnUnit;

  /** Expected lifespan minus days on the unit; negative when past it. Fitted parts with a lifespan only. */
  private Long daysLeft;

  /**
   * PartLifeRule, with the unit's own store's partEndOfLifeWarningDays:
   * NO_LIFESPAN, GOOD, DUE_SOON or REPLACE. By age alone; {@code condition}
   * is what a person recorded. Fitted parts only, else null.
   */
  private String lifeStatus;

  /** The barcode of the scanned piece fitted here, when one was linked. */
  private String barcode;

  /** BE-44: the fitted item's photo (an upload; open it with GET /uploads/{id}). Null when none is set. */
  private UUID photoUploadId;
}