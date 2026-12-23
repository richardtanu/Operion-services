package com.example.operion.module.maintenance.enums;

/**
 * BE-42: where a fitted part stands against its expected lifespan, by age
 * alone. See {@link com.example.operion.module.maintenance.service.PartLifeRule}.
 * The condition a person records (WORN, FAILED…) is a separate field; the app
 * shows the worse of the two.
 */
public enum PartLifeStatus {

    /** The item has no expected lifespan, so age says nothing. Never shown as good. */
    NO_LIFESPAN,

    /** More days left than the store's warning days. */
    GOOD,

    /** Days left at or below the store's warning days, but some left. */
    DUE_SOON,

    /** At or past its expected lifespan. */
    REPLACE
}
