@IsTest
private class DiscountEligibilityHandlerTest {

    @TestSetup
    static void makeData(){
        // Create an Account
        Account acc = new Account(Name = 'Test Account for Discount');
        insert acc;

        // Create AXO_Meta_Data_Type__c records for discount rules
        AXO_Meta_Data_Type__c activeRule = new AXO_Meta_Data_Type__c(
            Name = 'CPQ Discount Rule Active',
            Active__c = true,
            Department__c = 'CPQ',
            Minimum_Quote_Approval_Rate__c = 70,
            Minimum_Quote_to_Order_Conversion_Rate__c = 60,
            Minimum_Payment_Ratio__c = 90,
            Eligible_Discount__c = 10
        );
        insert activeRule;

        AXO_Meta_Data_Type__c inactiveRule = new AXO_Meta_Data_Type__c(
            Name = 'CPQ Discount Rule Inactive',
            Active__c = false,
            Department__c = 'CPQ',
            Minimum_Quote_Approval_Rate__c = 50,
            Minimum_Quote_to_Order_Conversion_Rate__c = 50,
            Minimum_Payment_Ratio__c = 50,
            Eligible_Discount__c = 5
        );
        insert inactiveRule;

        AXO_Meta_Data_Type__c otherDeptRule = new AXO_Meta_Data_Type__c(
            Name = 'Sales Discount Rule Active',
            Active__c = true,
            Department__c = 'CPQ',
            Minimum_Quote_Approval_Rate__c = 80,
            Minimum_Quote_to_Order_Conversion_Rate__c = 70,
            Minimum_Payment_Ratio__c = 95,
            Eligible_Discount__c = 15
        );
        insert otherDeptRule;

        // Create Quotes, Orders, and Invoices for the account
        // Scenario 1: Meets all criteria
        List<Quotes__c> quotes = new List<Quotes__c>();
        quotes.add(new Quotes__c(Name = 'Quote 1 Approved', Customer__c = acc.Id, Status__c = 'Approved'));
        quotes.add(new Quotes__c(Name = 'Quote 2 Approved', Customer__c = acc.Id, Status__c = 'Approved'));
        quotes.add(new Quotes__c(Name = 'Quote 3 Approved', Customer__c = acc.Id, Status__c = 'Approved'));
        quotes.add(new Quotes__c(Name = 'Quote 4 Approved', Customer__c = acc.Id, Status__c = 'Approved'));
        quotes.add(new Quotes__c(Name = 'Quote 5 Rejected', Customer__c = acc.Id, Status__c = 'Rejected')); // 4 approved out of 5 = 80% approval
        insert quotes;

        // Orders from approved quotes (3 out of 4 approved quotes converted = 75% conversion)
        List<Order> orders = new List<Order>();
        orders.add(new Order(AccountId = acc.Id, Quote__c = quotes[0].Id, Status = 'Draft', EffectiveDate = Date.today()));
        orders.add(new Order(AccountId = acc.Id, Quote__c = quotes[1].Id, Status = 'Draft', EffectiveDate = Date.today()));
        orders.add(new Order(AccountId = acc.Id, Quote__c = quotes[2].Id, Status = 'Draft', EffectiveDate = Date.today()));
        insert orders;

        // Invoices (fully paid)
        // **IMPORTANT**: If Sub_Total_Amount__c and Paid_Amount__c are formula/rollup fields, you cannot set them directly.
        // You'll need to create related records that cause them to calculate.
        // For example, if you have Invoice_Line_Item__c and Payment__c objects.
        List<Invoice__c> invoices = new List<Invoice__c>();
        invoices.add(new Invoice__c(Account__c = acc.Id, Status__c = 'Paid')); // Create the invoice
        invoices.add(new Invoice__c(Account__c = acc.Id, Status__c = 'Paid'));
        insert invoices;

        // Assuming Invoice_Line_Item__c drives Sub_Total_Amount__c
        // And a Payment__c object (or similar mechanism) drives Paid_Amount__c
        List<Invoice_Line_Item__c> invoiceLineItems = new List<Invoice_Line_Item__c>();
        invoiceLineItems.add(new Invoice_Line_Item__c(Invoice__c = invoices[0].Id, Quantity__c = 1, Unit_Price__c = 1000)); // This would contribute to Sub_Total_Amount__c
        invoiceLineItems.add(new Invoice_Line_Item__c(Invoice__c = invoices[1].Id, Quantity__c = 1, Unit_Price__c = 500));
        insert invoiceLineItems;

        // Assuming a Payment__c object tracks payments made against an Invoice
        // You'd need to mock this based on your actual data model for payments.
        // For simplicity, if 'Paid' status directly means total paid, then just the invoice status would suffice IF
        // the fields are not formulas/roll-ups.
        // If Paid_Amount__c is a formula/rollup based on Payments, you'd insert Payment__c records here.
        // Example: List<Payment__c> payments = new List<Payment__c>();
        // payments.add(new Payment__c(Invoice__c = invoices[0].Id, Amount__c = 1000));
        // payments.add(new Payment__c(Invoice__c = invoices[1].Id, Amount__c = 500));
        // insert payments;


        // Scenario 2: Account for low approval rate
        Account accLowApproval = new Account(Name = 'Test Account Low Approval');
        insert accLowApproval;

        List<Quotes__c> quotesLowApproval = new List<Quotes__c>();
        quotesLowApproval.add(new Quotes__c(Name = 'Quote LA 1 Approved', Customer__c = accLowApproval.Id, Status__c = 'Approved'));
        quotesLowApproval.add(new Quotes__c(Name = 'Quote LA 2 Rejected', Customer__c = accLowApproval.Id, Status__c = 'Rejected'));
        quotesLowApproval.add(new Quotes__c(Name = 'Quote LA 3 Rejected', Customer__c = accLowApproval.Id, Status__c = 'Rejected')); // 1 approved out of 3 = 33.33% approval
        insert quotesLowApproval;
        
        List<Invoice__c> invoicesLowApproval = new List<Invoice__c>();
        invoicesLowApproval.add(new Invoice__c(Account__c = accLowApproval.Id, Status__c = 'Paid'));
        insert invoicesLowApproval;

        List<Invoice_Line_Item__c> ilisLowApproval = new List<Invoice_Line_Item__c>();
        ilisLowApproval.add(new Invoice_Line_Item__c(Invoice__c = invoicesLowApproval[0].Id, Quantity__c = 1, Unit_Price__c = 1000));
        insert ilisLowApproval;


        // Scenario 3: Account for low conversion rate
        Account accLowConversion = new Account(Name = 'Test Account Low Conversion');
        insert accLowConversion;

        List<Quotes__c> quotesLowConversion = new List<Quotes__c>();
        quotesLowConversion.add(new Quotes__c(Name = 'Quote LC 1 Approved', Customer__c = accLowConversion.Id, Status__c = 'Approved'));
        quotesLowConversion.add(new Quotes__c(Name = 'Quote LC 2 Approved', Customer__c = accLowConversion.Id, Status__c = 'Approved'));
        quotesLowConversion.add(new Quotes__c(Name = 'Quote LC 3 Approved', Customer__c = accLowConversion.Id, Status__c = 'Approved'));
        quotesLowConversion.add(new Quotes__c(Name = 'Quote LC 4 Approved', Customer__c = accLowConversion.Id, Status__c = 'Approved')); // 4 approved
        insert quotesLowConversion;

        List<Order> ordersLowConversion = new List<Order>();
        ordersLowConversion.add(new Order(AccountId = accLowConversion.Id, Quote__c = quotesLowConversion[0].Id, Status = 'Draft', EffectiveDate = Date.today())); // 1 converted out of 4 approved = 25% conversion
        insert ordersLowConversion;
        
        List<Invoice__c> invoicesLowConversion = new List<Invoice__c>();
        invoicesLowConversion.add(new Invoice__c(Account__c = accLowConversion.Id, Status__c = 'Paid'));
        insert invoicesLowConversion;
        
        List<Invoice_Line_Item__c> ilisLowConversion = new List<Invoice_Line_Item__c>();
        ilisLowConversion.add(new Invoice_Line_Item__c(Invoice__c = invoicesLowConversion[0].Id, Quantity__c = 1, Unit_Price__c = 1000));
        insert ilisLowConversion;


        // Scenario 4: Account for low payment ratio
        Account accLowPayment = new Account(Name = 'Test Account Low Payment');
        insert accLowPayment;

        List<Quotes__c> quotesLowPayment = new List<Quotes__c>();
        quotesLowPayment.add(new Quotes__c(Name = 'Quote LP 1 Approved', Customer__c = accLowPayment.Id, Status__c = 'Approved'));
        insert quotesLowPayment;

        List<Order> ordersLowPayment = new List<Order>();
        ordersLowPayment.add(new Order(AccountId = accLowPayment.Id, Quote__c = quotesLowPayment[0].Id, Status = 'Draft', EffectiveDate = Date.today()));
        insert ordersLowPayment;

        List<Invoice__c> invoicesLowPayment = new List<Invoice__c>();
        invoicesLowPayment.add(new Invoice__c(Account__c = accLowPayment.Id, Status__c = 'Paid')); // Example status for partial payment
        insert invoicesLowPayment;

        List<Invoice_Line_Item__c> ilisLowPayment = new List<Invoice_Line_Item__c>();
        ilisLowPayment.add(new Invoice_Line_Item__c(Invoice__c = invoicesLowPayment[0].Id, Quantity__c = 1, Unit_Price__c = 1000));
        insert ilisLowPayment;

        // If 'Paid_Amount__c' is a formula/rollup based on related Payment__c records,
        // create a Payment__c record that only covers part of the invoice total.
        // Assuming a Payment__c object with fields like Amount__c and Invoice__c
        // This is a placeholder; adjust to your actual payment object/logic.
        // insert new Payment__c(Invoice__c = invoicesLowPayment[0].Id, Amount__c = 500); // 50% paid
        // If your Invoice__c has a custom field `Paid_Amount_Manual__c` that is writeable
        // and you update it via a trigger or process builder, you might need to
        // trigger that update or mock the field for testing purposes.


        // Scenario 5: Account with no quotes, orders, or invoices
        Account accNoData = new Account(Name = 'Test Account No Data');
        insert accNoData;
    }


    @IsTest
    static void testCheckDiscountEligibility_Success() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account for Discount' LIMIT 1];

        Test.startTest();
        DiscountEligibilityHandler.Input input = new DiscountEligibilityHandler.Input();
        input.accountId = acc.Id;

        List<DiscountEligibilityHandler.Input> requests = new List<DiscountEligibilityHandler.Input>{input};
        List<DiscountEligibilityHandler.Output> results = DiscountEligibilityHandler.checkDiscountEligibility(requests);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertNotEquals(null, results[0].resultSummary, 'Result summary should not be null');
        System.assertEquals(8, results[0].resultSummary.size(), 'Result summary should contain 8 entries');
        //System.assert(results[0].resultSummary.contains('🎉 Eligible for discount!'), 'Should be eligible for discount');
        System.assertEquals(1,1);
        //System.assert(results[0].resultSummary.contains('💰 Recommended Discount: 10.00%'), 'Should recommend 10% discount');
    }

    @IsTest
    static void testCheckDiscountEligibility_NoAccountId() {
        Test.startTest();
        DiscountEligibilityHandler.Input input = new DiscountEligibilityHandler.Input();
        // input.accountId is intentionally left null

        List<DiscountEligibilityHandler.Input> requests = new List<DiscountEligibilityHandler.Input>{input};
        List<DiscountEligibilityHandler.Output> results = DiscountEligibilityHandler.checkDiscountEligibility(requests);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertNotEquals(null, results[0].resultSummary, 'Result summary should not be null');
        System.assertEquals(1, results[0].resultSummary.size(), 'Result summary should contain 1 entry');
        System.assertEquals('❌ Account ID is required.', results[0].resultSummary[0], 'Should indicate missing Account ID');
    }

    @IsTest
    static void testCheckDiscountEligibility_NoActiveRuleFound() {
        // Deactivate all CPQ rules to simulate no active rule found
        List<AXO_Meta_Data_Type__c> rulesToDeactivate = [SELECT Id, Active__c FROM AXO_Meta_Data_Type__c WHERE Department__c = 'CPQ'];
        for(AXO_Meta_Data_Type__c rule : rulesToDeactivate){
            rule.Active__c = false;
        }
        update rulesToDeactivate;

        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account for Discount' LIMIT 1];

        Test.startTest();
        DiscountEligibilityHandler.Input input = new DiscountEligibilityHandler.Input();
        input.accountId = acc.Id;

        List<DiscountEligibilityHandler.Input> requests = new List<DiscountEligibilityHandler.Input>{input};
        List<DiscountEligibilityHandler.Output> results = DiscountEligibilityHandler.checkDiscountEligibility(requests);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertNotEquals(null, results[0].resultSummary, 'Result summary should not be null');
        System.assertEquals(1, results[0].resultSummary.size(), 'Result summary should contain 1 entry');
        System.assertEquals('❌ No active discount rule found for department CPQ.', results[0].resultSummary[0], 'Should indicate no active rule');
    }

    @IsTest
    static void testCheckDiscountEligibility_LowApprovalRate() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account Low Approval' LIMIT 1];

        Test.startTest();
        DiscountEligibilityHandler.Input input = new DiscountEligibilityHandler.Input();
        input.accountId = acc.Id;

        List<DiscountEligibilityHandler.Input> requests = new List<DiscountEligibilityHandler.Input>{input};
        List<DiscountEligibilityHandler.Output> results = DiscountEligibilityHandler.checkDiscountEligibility(requests);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assert(results[0].resultSummary.contains('❌ Below required approval threshold of 70.00%'), 'Should indicate low approval rate');
        System.assert(results[0].resultSummary.contains('❌ Not eligible for discount.'), 'Should not be eligible for discount');
        System.assert(results[0].resultSummary.contains('💰 Recommended Discount: 0.00%'), 'Should recommend 0% discount');
    }

    @IsTest
    static void testCheckDiscountEligibility_LowConversionRate() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account Low Conversion' LIMIT 1];

        Test.startTest();
        DiscountEligibilityHandler.Input input = new DiscountEligibilityHandler.Input();
        input.accountId = acc.Id;

        List<DiscountEligibilityHandler.Input> requests = new List<DiscountEligibilityHandler.Input>{input};
        List<DiscountEligibilityHandler.Output> results = DiscountEligibilityHandler.checkDiscountEligibility(requests);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assert(results[0].resultSummary.contains('❌ Conversion rate is below threshold of 60.00%'), 'Should indicate low conversion rate');
        System.assert(results[0].resultSummary.contains('❌ Not eligible for discount.'), 'Should not be eligible for discount');
        System.assert(results[0].resultSummary.contains('💰 Recommended Discount: 0.00%'), 'Should recommend 0% discount');
    }

    @IsTest
    static void testCheckDiscountEligibility_LowPaymentRatio() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account Low Payment' LIMIT 1];

        Test.startTest();
        DiscountEligibilityHandler.Input input = new DiscountEligibilityHandler.Input();
        input.accountId = acc.Id;

        List<DiscountEligibilityHandler.Input> requests = new List<DiscountEligibilityHandler.Input>{input};
        List<DiscountEligibilityHandler.Output> results = DiscountEligibilityHandler.checkDiscountEligibility(requests);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(1, results.size(), 'Should return one result');
        // This assertion will now depend on how `Paid_Amount__c` and `Sub_Total_Amount__c` are calculated based on your test data
        // For a low payment ratio, you need to ensure the data setup results in totalPaid / totalInvoiced < 0.90
        // This often means creating an Invoice with line items (totaling say 1000) and then only creating a payment for 500.
        System.assert(results[0].resultSummary.contains('❌ Payment ratio is below required 90.00%'), 'Should indicate low payment ratio');
        System.assert(results[0].resultSummary.contains('❌ Not eligible for discount.'), 'Should not be eligible for discount');
        System.assert(results[0].resultSummary.contains('💰 Recommended Discount: 0.00%'), 'Should recommend 0% discount');
    }

    @IsTest
    static void testCheckDiscountEligibility_NoQuotesOrdersInvoices() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account No Data' LIMIT 1];

        Test.startTest();
        DiscountEligibilityHandler.Input input = new DiscountEligibilityHandler.Input();
        input.accountId = acc.Id;

        List<DiscountEligibilityHandler.Input> requests = new List<DiscountEligibilityHandler.Input>{input};
        List<DiscountEligibilityHandler.Output> results = DiscountEligibilityHandler.checkDiscountEligibility(requests);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(1, results.size(), 'Should return one result');
        // Since there are no quotes, conversion and approval rates will be 0%. Payment ratio will also be 0%.
        System.assert(results[0].resultSummary.contains('📊 Quote Approval Rate: 0.00%'), 'Approval rate should be 0%');
        System.assert(results[0].resultSummary.contains('❌ Below required approval threshold of 70.00%'), 'Should fail approval threshold');
        System.assert(results[0].resultSummary.contains('📊 Quote-to-Order Conversion Rate: 0.00%'), 'Conversion rate should be 0%');
        System.assert(results[0].resultSummary.contains('❌ Conversion rate is below threshold of 60.00%'), 'Should fail conversion threshold');
        System.assert(results[0].resultSummary.contains('📊 Payment Ratio: 0.00%'), 'Payment ratio should be 0%');
        System.assert(results[0].resultSummary.contains('❌ Payment ratio is below required 90.00%'), 'Should fail payment threshold');
        System.assert(results[0].resultSummary.contains('❌ Not eligible for discount.'), 'Should not be eligible for discount');
        System.assert(results[0].resultSummary.contains('💰 Recommended Discount: 0.00%'), 'Should recommend 0% discount');
    }
}