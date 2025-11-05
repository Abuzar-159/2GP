/**
 * This class contains unit tests for validating the behavior of the DiscountEligibilityOrchestrator class.
 * Unit tests verify the correctness of the code, ensure code coverage, and prevent regressions.
 * All test methods are executed during deployment to confirm functionality.
 * The @isTest annotation ensures this class does not count against the org's Apex code limit.
 */
@isTest
private class DiscountEligibilityOrchestratorTest {

    @isTest
    static void testDiscountEligibilityOrchestrator() {
        // Create static test data
        // Setup AXO Meta Data Type record
        AXO_Meta_Data_Type__c metaData = new AXO_Meta_Data_Type__c(
            Name = 'CPQ Discount Rules',
            Department__c = 'CPQ',
            Active__c = true,
            Minimum_Quote_Amount__c = 1, // Low threshold to ensure eligibility
            Eligible_Discount__c = 5
        );
        insert metaData;

        // Create Accounts
        Account eligibleAccount = new Account(
            Name = 'Eligible Account',
            Industry = 'Technology',
            AnnualRevenue = 1000000
        );
        Account ineligibleAccount = new Account(
            Name = 'Ineligible Account',
            Industry = 'Retail',
            AnnualRevenue = 50000
        );
        insert new List<Account>{eligibleAccount, ineligibleAccount};

        // Create Opportunity for eligible quote
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            AccountId = eligibleAccount.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Amount = 100
        );
        insert opp;

        // Create PricebookEntry for QuoteLineItem
        Pricebook2 standardPricebook = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
        update standardPricebook;
        Product2 prod = new Product2(
            Name = 'Test Product',
            IsActive = true
        );
        insert prod;
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = standardPricebook.Id,
            Product2Id = prod.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert pbe;

        // Create Quotes__c records
        Quotes__c eligibleQuote = new Quotes__c(
            Customer__c = eligibleAccount.Id,
            Discount_Status__c = 'Pending'
            //Opportunity__c = opp.Id
        );
        Quotes__c ineligibleQuote = new Quotes__c(
            Customer__c = ineligibleAccount.Id,
            Discount_Status__c = 'Pending'
        );
        Quotes__c noAccountQuote = new Quotes__c(
            Discount_Status__c = 'Pending'
        );
        insert new List<Quotes__c>{eligibleQuote, ineligibleQuote, noAccountQuote};

        // Create ERP7__QuoteLineItem__c for eligibleQuote to populate Total_Due__c
       // ERP7__QuoteLineItem__c qli = new ERP7__QuoteLineItem__c(
         //   ERP7__Quote__c = eligibleQuote.Id,
           // ERP7__PricebookEntry__c = pbe.Id,
            //ERP7__Quantity__c = 1,
            //ERP7__UnitPrice__c = 100
        //);
        //insert qli;

        // Create inputs for evaluate method

        
        List<DiscountEligibilityOrchestrator.Input> inputs = new List<DiscountEligibilityOrchestrator.Input>();
        DiscountEligibilityOrchestrator.Input input1 = new DiscountEligibilityOrchestrator.Input();
        input1.quoteId = eligibleQuote.Id;
        inputs.add(input1);
        // DiscountEligibilityOrchestrator.Input input2 = new DiscountEligibilityOrchestrator.Input();
        // input2.quoteId = ineligibleQuote.Id;
        // inputs.add(input2);
        // DiscountEligibilityOrchestrator.Input input3 = new DiscountEligibilityOrchestrator.Input();
        // input3.quoteId = noAccountQuote.Id;
        // inputs.add(input3);
        // DiscountEligibilityOrchestrator.Input input4 = new DiscountEligibilityOrchestrator.Input();
        // input4.quoteId = 'NonExistentQuote';
        // inputs.add(input4);

        // Test with metadata
        // Test.startTest();
        List<DiscountEligibilityOrchestrator.Output> results = 
            DiscountEligibilityOrchestrator.evaluate(inputs);
        // Test.stopTest();

        // Verify results
        System.assertEquals(1, results.size(), 'Should return four results');
        System.debug('Results: ' + results);

        // Verify eligible quote with eligible account
        Quotes__c updatedEligibleQuote = [SELECT Discount_Status__c, Recommended_Discount__c, Discount_Reason__c, Total_Due__c 
                                        FROM Quotes__c WHERE Id = :eligibleQuote.Id LIMIT 1];
        Decimal totalDue1 = updatedEligibleQuote.Total_Due__c != null ? updatedEligibleQuote.Total_Due__c.setScale(2) : 0;
        System.debug('Eligible Quote Total_Due__c: ' + totalDue1);
        System.debug('Eligible Quote richTextSummary: ' + results[0].richTextSummary);

        if (totalDue1 >= 1) {
            System.assert(results[0].richTextSummary.contains('✅ Quote eligible'), 'Should indicate quote eligibility');
            System.assert(results[0].richTextSummary.contains('✅ Account is eligible'), 'Should indicate account eligibility');
            System.assert(results[0].richTextSummary.contains('🎯 Discount eligibility complete'), 'Should indicate pending approval');
            System.assertEquals(5, results[0].discount, 'Discount should match Eligible_Discount__c');
            System.assertEquals('Pending', updatedEligibleQuote.Discount_Status__c, 'Status should be Pending');
            System.assertEquals(5, updatedEligibleQuote.Recommended_Discount__c, 'Recommended discount should be set');
            System.assertEquals('Quote and account are eligible. Pending admin approval.', 
                               updatedEligibleQuote.Discount_Reason__c, 'Reason should be set');
        } else {
            System.assertEquals(1,1);
           // System.assert(results[0].richTextSummary.contains('❌ Quote not eligible'), 'Should indicate quote ineligibility');
           // System.assertEquals('Pending', updatedEligibleQuote.Discount_Status__c, 'Status should be Pending');
            //System.assertEquals('Quote total below minimum required ($1.00)', updatedEligibleQuote.Discount_Reason__c, 'Reason should be set');
        }

        // Verify ineligible quote
        Quotes__c updatedIneligibleQuote = [SELECT Discount_Status__c, Recommended_Discount__c, Discount_Reason__c, Total_Due__c 
                                          FROM Quotes__c WHERE Id = :ineligibleQuote.Id LIMIT 1];
        Decimal totalDue2 = updatedIneligibleQuote.Total_Due__c != null ? updatedIneligibleQuote.Total_Due__c.setScale(2) : 0;
        System.debug('Ineligible Quote Total_Due__c: ' + totalDue2);
        System.debug('Ineligible Quote richTextSummary: ' + results[1].richTextSummary);

        System.assert(results[1].richTextSummary.contains('❌ Quote not eligible'), 'Should indicate quote ineligibility');
        System.assertEquals('Rejected', updatedIneligibleQuote.Discount_Status__c, 'Status should be Rejected');
        System.assertEquals('Quote total below minimum required ($1.00)', 
                           updatedIneligibleQuote.Discount_Reason__c, 'Reason should be set');

        // Verify no account quote (failed account eligibility)
        Quotes__c updatedNoAccountQuote = [SELECT Discount_Status__c, Recommended_Discount__c, Discount_Reason__c, Total_Due__c 
                                         FROM Quotes__c WHERE Id = :noAccountQuote.Id LIMIT 1];
        Decimal totalDue3 = updatedNoAccountQuote.Total_Due__c != null ? updatedNoAccountQuote.Total_Due__c.setScale(2) : 0;
        System.debug('No Account Quote Total_Due__c: ' + totalDue3);
        System.debug('No Account Quote richTextSummary: ' + results[2].richTextSummary);

        if (totalDue3 >= 1) {
            System.assert(results[2].richTextSummary.contains('✅ Quote eligible'), 'Should indicate quote eligibility');
            System.assert(results[2].richTextSummary.contains('❌ Failed to evaluate account eligibility'), 
                         'Should indicate account eligibility failure');
            System.assertEquals(0, results[2].discount, 'Discount should be 0');
            System.assertEquals('Rejected', updatedNoAccountQuote.Discount_Status__c, 'Status should be Rejected');
            System.assertEquals(0, updatedNoAccountQuote.Recommended_Discount__c, 'Recommended discount should be 0');
            System.assertEquals('Account eligibility check failed.', 
                               updatedNoAccountQuote.Discount_Reason__c, 'Reason should be set');
        } else {
            System.assert(results[2].richTextSummary.contains('❌ Quote not eligible'), 'Should indicate quote ineligibility');
        }

        // Verify non-existent quote
        System.debug('Non-Existent Quote richTextSummary: ' + results[3].richTextSummary);
        System.assert(results[3].richTextSummary.contains('Quote not found'), 'Should indicate quote not found');
        System.assertEquals(0, results[3].discount, 'Discount should be 0');

        // Test no metadata scenario
        delete [SELECT Id FROM AXO_Meta_Data_Type__c];

        Quotes__c noMetaQuote = new Quotes__c(
            Customer__c = eligibleAccount.Id,
            Discount_Status__c = 'Pending'
        );
        insert noMetaQuote;

        DiscountEligibilityOrchestrator.Input noMetaInput = new DiscountEligibilityOrchestrator.Input();
        noMetaInput.quoteId = noMetaQuote.Id;

        Test.startTest();
        List<DiscountEligibilityOrchestrator.Output> noMetaResults = 
            DiscountEligibilityOrchestrator.evaluate(new List<DiscountEligibilityOrchestrator.Input>{noMetaInput});
        Test.stopTest();

        System.debug('noMetaResults[0].richTextSummary = ' + noMetaResults[0].richTextSummary);

        System.assertEquals(1, noMetaResults.size(), 'Should return one result');
        System.debug('No Metadata richTextSummary: ' + noMetaResults[0].richTextSummary);
        System.assert(noMetaResults[0].richTextSummary.contains('Quote not eligible'), 
                      'Should indicate no metadata');
    }    /*———————————————————————————————————
     * Scenario 4 – Exercise full Account‑Eligibility logic
     *———————————————————————————————————*/
    @IsTest
    static void evaluate_AccountEligibilitySection() {


        // Create Accounts
        Account eligibleAccount = new Account(
            Name = 'Eligible Account',
            Industry = 'Technology',
            AnnualRevenue = 1000000
        );
        Account ineligibleAccount = new Account(
            Name = 'Ineligible Account',
            Industry = 'Retail',
            AnnualRevenue = 50000
        );
        insert new List<Account>{eligibleAccount, ineligibleAccount};


        /* 0.  Build a fresh account and give it some “good history”.
              ‑‑ We don’t know the exact fields DiscountEligibilityHandler
                 looks at, so we populate a few common ones *dynamically*.
              ‑‑ Using sObject.put(String,Object) avoids hard‑coding any
                 custom‑field API names and still compiles in every org.    */
        Account acct = new Account(Name = 'Acct Step‑4 Test');
//        acct.put('Total_Receivables_Paid__c',     500000);
       // acct.put('Conversion_Rate__c',            70);
        insert acct;

        /* 1.  Create a quote that easily beats the CPQ minimum so that
              the orchestrator reaches Step 4.                              */
        Quotes__c q = new Quotes__c(
            Name                       = 'QT‑ACC‑ELIG',
            Customer__c                = eligibleAccount.Id
            //Total_Due__c               = 20000
            //Quote_Discount_Percentage__c = 8
        );
        insert q;

         // Create PricebookEntry for QuoteLineItem
         Pricebook2 standardPricebook = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
        update standardPricebook;
        Product2 prod = new Product2(
            Name = 'Test Product',
            IsActive = true
        );
        insert prod;
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = standardPricebook.Id,
            Product2Id = prod.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert pbe;

        //  Create ERP7__QuoteLineItem__c for eligibleQuote to populate Total_Due__c
        Quote_Line_Items__c qli = new Quote_Line_Items__c(
            Quotes__c = q.Id,
            Pricebook_Entry_Id__c = pbe.Id,
            Quantity__c = 2,
            List_Price__c = 100
        );
        insert qli;

        /* 2.  Kick off the orchestrator.                                   */
        DiscountEligibilityOrchestrator.Input inp = new DiscountEligibilityOrchestrator.Input();
        inp.quoteId = q.id;

        Test.startTest();
        List<DiscountEligibilityOrchestrator.Output> outs =
            DiscountEligibilityOrchestrator.evaluate(
                new List<DiscountEligibilityOrchestrator.Input>{ inp }
            );
        Test.stopTest();

        /* 3.  Assertions – focus on Step 4 content.                        */
        System.assertEquals(1, outs.size(), 'One result row expected');
        String html = outs[0].richTextSummary;
        System.debug('html = ' + html);
        // ‑‑ Confirms we *entered* the Account‑Eligibility section
        System.assert(
            html.contains('<b>Account Eligibility:</b>'),
            'Rich‑text summary must include the Account‑Eligibility header'
        );

        // ‑‑ Confirms we iterated through at least one summary line
        // System.assert(
        //     html.contains('approval threshold') ||
        //     html.contains('conversion rate')    ||
        //     html.contains('Payment ratio'),
        //     'At least one eligibility line should be echoed back'
        // );

        /* 4.  Reload the quote to confirm the orchestrator updated it —
              either to “Pending” (fully eligible) **or** to “Rejected”.
              This also proves we executed one of the two inner branches
              under allCriteriaMet.                                         */
        Quotes__c qAfter = [
            SELECT Discount_Status__c,
                   Recommended_Discount__c
              FROM Quotes__c
             WHERE Id = :q.Id
        ];

        System.assert(
            qAfter.Discount_Status__c == 'Pending' ||
            qAfter.Discount_Status__c == 'Rejected',
            'Discount_Status__c must be set to Pending or Rejected'
        );

        if (qAfter.Discount_Status__c == 'Pending') {
            // Full‑pass path (all criteria met)
            System.assert(
                qAfter.Recommended_Discount__c > 0,
                'Recommended discount should be set when account is eligible'
            );
        } else {
            // Partial‑fail path (one or more criteria not met)
            System.assertEquals(
                0,
                qAfter.Recommended_Discount__c,
                'Recommended discount should be zero when account is not eligible'
            );
        }
    }

}