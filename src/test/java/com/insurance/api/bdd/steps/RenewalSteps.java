package com.insurance.api.bdd.steps;

import com.insurance.api.bdd.support.ScenarioContext;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

import java.util.List;

import static org.testng.Assert.assertEquals;

/** Renewal offers and named drivers of a policy. */
public class RenewalSteps {
    private final ScenarioContext ctx;

    public RenewalSteps(ScenarioContext ctx) {
        this.ctx = ctx;
    }

    @When("I fetch the renewal offer for policy {string}")
    public void iFetchTheRenewalOfferForPolicy(String policyNumber) {
        ctx.lastResponse(ctx.api().renewalOffer(policyNumber));
    }

    @When("I accept the renewal offer for policy {string}")
    public void iAcceptTheRenewalOfferForPolicy(String policyNumber) {
        ctx.lastResponse(ctx.api().acceptRenewal(policyNumber));
    }

    @When("I add a named driver {string} aged {int} to policy {string}")
    public void iAddANamedDriverToPolicy(String name, int age, String policyNumber) {
        ctx.lastResponse(ctx.api().addDriver(policyNumber, name, age));
    }

    @When("I list the named drivers of policy {string}")
    public void iListTheNamedDriversOfPolicy(String policyNumber) {
        ctx.lastResponse(ctx.api().drivers(policyNumber));
    }

    @Then("the list has {int} named drivers")
    public void theListHasNamedDrivers(int count) {
        List<Object> drivers = ctx.lastResponse().path("drivers");
        assertEquals(drivers.size(), count, "drivers in " + ctx.lastResponse().asString());
        assertEquals((int) ctx.lastResponse().path("total"), count, "total");
    }
}
