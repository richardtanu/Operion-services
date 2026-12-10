package com.example.operion.module.procurement;

import static org.hamcrest.Matchers.empty;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.transaction.annotation.Transactional;

import com.example.operion.module.auth.entity.User;
import com.example.operion.module.auth.enums.Role;
import com.example.operion.module.auth.enums.Scope;
import com.example.operion.module.auth.repository.UserRepository;
import com.example.operion.module.auth.security.JwtUtil;
import com.example.operion.module.part.entity.Part;
import com.example.operion.module.part.entity.PartCategory;
import com.example.operion.module.part.repository.PartCategoryRepository;
import com.example.operion.module.part.repository.PartRepository;
import com.example.operion.module.procurement.entity.Supplier;
import com.example.operion.module.procurement.repository.SupplierRepository;
import com.example.operion.module.tenant.entity.Tenant;
import com.example.operion.module.tenant.repository.TenantRepository;
import com.jayway.jsonpath.JsonPath;

/**
 * BE-42: cancelling a spending limit (PRA) puts its requests back to
 * APPROVED, as cancelling an order to HQ already does, unless something was
 * bought against the limit (an APPROVED or PENDING_APPROVAL purchase): then
 * they stay AUTHORIZED so the same need isn't bought twice. A rejected
 * (FAILED) purchase doesn't count.
 *
 * Purchases use conversionFactor 6 (rule 2): 2 pakets are 12 cans, which is
 * the whole 12-can line.
 */
@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class LimitCancelRevertsRequestsTest {

    private static final String REVERTED = "Reverted: its spending limit was cancelled";

    @Autowired private MockMvc mvc;
    @Autowired private JwtUtil jwtUtil;
    @Autowired private TenantRepository tenantRepository;
    @Autowired private UserRepository userRepository;
    @Autowired private PartCategoryRepository categoryRepository;
    @Autowired private PartRepository partRepository;
    @Autowired private SupplierRepository supplierRepository;

    private Tenant store;
    private User sm;
    private User owner;
    private Part gas;
    private Supplier tokopedia;

    @BeforeEach
    void seedFixtures() {

        String s = UUID.randomUUID().toString().substring(0, 8);

        Tenant hq = tenantRepository.save(Tenant.builder().code("BE42_HQ_" + s).name("HQ").active(true).build());
        store = tenantRepository.save(Tenant.builder().code("BE42_ST_" + s).name("Store").active(true).parent(hq).build());

        sm = user("be42-sm-" + s, Scope.MANAGER);
        owner = user("be42-own-" + s, Scope.OWNER);

        PartCategory category = categoryRepository.save(PartCategory.builder()
                .tenant(store).name("Gas").consumable(true).build());
        gas = partRepository.save(Part.builder().tenant(store).name("Green gas " + s).category(category).build());

        supplierRepository.save(Supplier.builder().tenant(hq).name("HQ").franchiseCentre(true).build());
        tokopedia = supplierRepository.save(Supplier.builder().tenant(hq).name("Tokopedia").build());
    }

    @Test
    void cancellingALimitNothingWasBoughtAgainst_putsItsRequestsBackToApproved() throws Exception {

        String pr1 = approvedRequest();
        String pr2 = approvedRequest();
        String praId = limit(pr1, pr2);

        statusOf(pr1, "AUTHORIZED");
        statusOf(pr2, "AUTHORIZED");

        // a purchase the Owner then rejects doesn't count as bought
        String bought = buy(praId, 300000, "APPROVED");
        mvc.perform(as(owner, patch("/realisasi/" + bought + "/reject")).content("{\"reason\":\"Seller cancelled\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("FAILED"));

        mvc.perform(as(owner, patch("/purchase-authorizations/" + praId + "/cancel")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("CANCELLED"))
                .andExpect(jsonPath("$.data.purchaseRequestIds", empty()));

        statusOf(pr1, "APPROVED");
        statusOf(pr2, "APPROVED");

        String reverted = "$.data[?(@.previousStatus=='AUTHORIZED' && @.newStatus=='APPROVED')]";
        mvc.perform(as(owner, get("/purchase-requests/" + pr1 + "/history")))
                .andExpect(status().isOk())
                .andExpect(jsonPath(reverted + ".changedByName").value(owner.getFullName()))
                .andExpect(jsonPath(reverted + ".reason").value(REVERTED))
                .andExpect(jsonPath(reverted + ".actorKind").value("USER"));

        // and they can move on: one gets a new limit, the other is cancelled
        limit(pr1);
        statusOf(pr1, "AUTHORIZED");

        mvc.perform(as(owner, patch("/purchase-requests/" + pr2 + "/cancel")).content("{\"reason\":\"Not needed now\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("CANCELLED"));
    }

    @Test
    void anApprovedPurchaseAgainstTheLimit_keepsItsRequestsAuthorized() throws Exception {

        String pr = approvedRequest();
        String praId = limit(pr);

        buy(praId, 300000, "APPROVED");

        mvc.perform(as(owner, patch("/purchase-authorizations/" + praId + "/cancel")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("CANCELLED"));

        statusOf(pr, "AUTHORIZED");
        mvc.perform(as(owner, get("/purchase-requests/" + pr + "/history")))
                .andExpect(jsonPath("$.data[?(@.reason=='" + REVERTED + "')]", empty()));
    }

    @Test
    void aPurchaseWaitingForTheOwner_keepsItsRequestsAuthorized() throws Exception {

        String pr = approvedRequest();
        String praId = limit(pr);

        // 2 pakets at 400,000 = 800,000, over the 660,000 line: it waits for the Owner
        buy(praId, 400000, "PENDING_APPROVAL");

        mvc.perform(as(owner, patch("/purchase-authorizations/" + praId + "/cancel")))
                .andExpect(status().isOk());

        statusOf(pr, "AUTHORIZED");
    }

    // ---- helpers ----

    private String approvedRequest() throws Exception {

        String body = mvc.perform(as(sm, post("/purchase-requests"))
                .content("{\"requestedBy\":\"" + sm.getId() + "\",\"items\":[{\"partId\":\""
                        + gas.getId() + "\",\"quantity\":12}]}"))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        String id = JsonPath.read(body, "$.data.id");

        mvc.perform(as(owner, patch("/purchase-requests/" + id + "/approve"))).andExpect(status().isOk());

        return id;
    }

    /** 12 cans, up to Rp 660,000. */
    private String limit(String... prIds) throws Exception {

        String body = mvc.perform(as(owner, post("/purchase-authorizations"))
                .content("{\"purchaseRequestIds\":[\"" + String.join("\",\"", prIds) + "\"],\"items\":[{\"partId\":\""
                        + gas.getId() + "\",\"authorizedQty\":12,\"maxValue\":660000}]}"))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();

        return JsonPath.read(body, "$.data.id");
    }

    /** 2 pakets of 6 cans at {@code unitPrice} each, by the Store Manager. */
    private String buy(String praId, long unitPrice, String expectedStatus) throws Exception {

        String pra = mvc.perform(as(owner, get("/purchase-authorizations/" + praId)))
                .andReturn().getResponse().getContentAsString();
        String lineId = JsonPath.read(pra, "$.data.items[0].id");

        String body = mvc.perform(as(sm, post("/realisasi")).content(
                "{\"purchaseRequestAuthorizationId\":\"" + praId + "\","
                + "\"externalOrderRef\":\"BE42-" + UUID.randomUUID().toString().substring(0, 8) + "\","
                + "\"supplierId\":\"" + tokopedia.getId() + "\",\"paymentMethod\":\"COMPANY_ACCOUNT\","
                + "\"subtotal\":" + (unitPrice * 2) + ","
                + "\"items\":[{\"purchaseRequestAuthorizationItemId\":\"" + lineId + "\",\"partId\":\"" + gas.getId()
                + "\",\"purchaseUom\":\"paket\",\"conversionFactor\":6,\"purchasedQty\":2"
                + ",\"actualUnitPrice\":" + unitPrice + "}]}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value(expectedStatus))
                .andReturn().getResponse().getContentAsString();

        return JsonPath.read(body, "$.data.id");
    }

    private void statusOf(String prId, String expected) throws Exception {

        mvc.perform(as(owner, get("/purchase-requests/" + prId)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value(expected));
    }

    private User user(String prefix, Scope scope) {

        User u = new User();
        u.setEmail(prefix + "@test.com");
        u.setPasswordHash("not-a-real-hash");
        u.setFullName(prefix);
        u.setRole(Role.OPERATOR);
        u.setScope(scope);
        u.setTenant(store);
        return userRepository.save(u);
    }

    private MockHttpServletRequestBuilder as(User u, MockHttpServletRequestBuilder req) {

        String token = jwtUtil.generateToken(
                u.getId().toString(), u.getRole().name(), u.getTenant().getId().toString(),
                u.getScope() != null ? u.getScope().name() : null);

        return req.header("Authorization", "Bearer " + token).contentType(MediaType.APPLICATION_JSON);
    }
}
