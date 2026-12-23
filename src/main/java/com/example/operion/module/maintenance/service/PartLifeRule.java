package com.example.operion.module.maintenance.service;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

import com.example.operion.module.maintenance.enums.PartLifeStatus;

/**
 * BE-42 (23 Dec 2026): the one definition of how worn a fitted part is by age,
 * like {@code LowStockRule} is for "low". Before, the rule lived only inside
 * {@link PreventiveMaintenanceService}'s recommendations; the unit parts map
 * needs the same answer, so both read it from here.
 *
 * <ul>
 * <li>Days on the unit: install date to {@code asOf} (today for a fitted part,
 *     the removal date for one taken off).</li>
 * <li>No expected lifespan: {@code NO_LIFESPAN}, never good.</li>
 * <li>Days left {@code <= 0}: {@code REPLACE}.</li>
 * <li>Days left {@code <=} the store's {@code partEndOfLifeWarningDays}
 *     (default 30): {@code DUE_SOON}.</li>
 * <li>Otherwise {@code GOOD}.</li>
 * </ul>
 * The mockup's "over 85% of its life" was a placeholder for this rule.
 */
public final class PartLifeRule {

    private PartLifeRule() {
    }

    /** {@code daysOnUnit} and {@code status} are null without an install date; {@code daysLeft} is null without a lifespan. */
    public record Result(Long daysOnUnit, Long daysLeft, PartLifeStatus status) {

        public boolean dueSoonOrWorse() {
            return status == PartLifeStatus.DUE_SOON || status == PartLifeStatus.REPLACE;
        }
    }

    public static Result evaluate(LocalDate installedDate, LocalDate asOf, Integer expectedLifespanDays, int warningDays) {

        if (installedDate == null || asOf == null) {
            return new Result(null, null, null);
        }

        long daysOnUnit = ChronoUnit.DAYS.between(installedDate, asOf);

        if (expectedLifespanDays == null) {
            return new Result(daysOnUnit, null, PartLifeStatus.NO_LIFESPAN);
        }

        long daysLeft = expectedLifespanDays - daysOnUnit;

        PartLifeStatus status = daysLeft <= 0
                ? PartLifeStatus.REPLACE
                : daysLeft <= warningDays ? PartLifeStatus.DUE_SOON : PartLifeStatus.GOOD;

        return new Result(daysOnUnit, daysLeft, status);
    }
}
