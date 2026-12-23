package com.example.operion.module.maintenance;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.time.LocalDate;

import org.junit.jupiter.api.Test;

import com.example.operion.module.maintenance.enums.PartLifeStatus;
import com.example.operion.module.maintenance.service.PartLifeRule;

/**
 * BE-42. Warning days 45, not the default 30, and a lifespan that isn't a round
 * number (CLAUDE.md rule 6): with the default, a rule reading the wrong
 * setting would pass too.
 */
class PartLifeRuleTest {

    private static final LocalDate TODAY = LocalDate.of(2026, 12, 23);
    private static final int WARNING = 45;
    private static final int LIFESPAN = 365;

    private static PartLifeRule.Result daysLeft(long left) {
        LocalDate installed = TODAY.minusDays(LIFESPAN - left);
        return PartLifeRule.evaluate(installed, TODAY, LIFESPAN, WARNING);
    }

    @Test
    void moreDaysLeftThanTheWarningIsGood() {
        PartLifeRule.Result r = daysLeft(46);
        assertEquals(PartLifeStatus.GOOD, r.status());
        assertEquals(46L, r.daysLeft());
        assertEquals(319L, r.daysOnUnit());
        assertFalse(r.dueSoonOrWorse());
    }

    @Test
    void theWarningDayItselfIsDueSoon() {
        assertEquals(PartLifeStatus.DUE_SOON, daysLeft(45).status());
        assertEquals(PartLifeStatus.DUE_SOON, daysLeft(1).status());
        assertTrue(daysLeft(1).dueSoonOrWorse());
    }

    @Test
    void atOrPastTheLifespanIsReplace() {
        assertEquals(PartLifeStatus.REPLACE, daysLeft(0).status());
        PartLifeRule.Result past = daysLeft(-12);
        assertEquals(PartLifeStatus.REPLACE, past.status());
        assertEquals(-12L, past.daysLeft());
        assertTrue(past.dueSoonOrWorse());
    }

    @Test
    void noLifespanIsNeverGood() {
        PartLifeRule.Result r = PartLifeRule.evaluate(TODAY.minusDays(200), TODAY, null, WARNING);
        assertEquals(PartLifeStatus.NO_LIFESPAN, r.status());
        assertEquals(200L, r.daysOnUnit());
        assertNull(r.daysLeft());
        assertFalse(r.dueSoonOrWorse());
    }

    @Test
    void noInstallDateSaysNothing() {
        PartLifeRule.Result r = PartLifeRule.evaluate(null, TODAY, LIFESPAN, WARNING);
        assertNull(r.status());
        assertNull(r.daysOnUnit());
        assertNull(r.daysLeft());
    }

    @Test
    void zeroWarningDaysMeansGoodUntilTheLastDay() {
        LocalDate installed = TODAY.minusDays(LIFESPAN - 1);
        assertEquals(PartLifeStatus.GOOD, PartLifeRule.evaluate(installed, TODAY, LIFESPAN, 0).status());
    }
}
