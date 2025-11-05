@IsTest
public class DiscountApprovalFlowHandlerTest {

    @TestSetup
    static void setupTestData() {
        // Create configuration first
        List<AXO_Meta_Data_Type__c> configs = new List<AXO_Meta_Data_Type__c>{
            new AXO_Meta_Data_Type__c(
                Name = 'Test Config',
                Active__c = true,
                Department__c = 'CPQ',
                Eligible_Discount__c = 15.0,
                Minimum_Quote_Amount__c = 100.0,
                Minimum_Quote_Approval_Rate__c = 0.8,
                Minimum_Quote_to_Order_Conversion_Rate__c = 0.6,
                Minimum_Payment_Ratio__c = 0.5
            )
        };
        insert configs;
    
        // Create test quotes with all required fields
        List<Quotes__c> testQuotes = new List<Quotes__c>();
        
        // Use separate statements for each quote to ensure clarity
        Quotes__c quote1 = new Quotes__c(
            Name = 'TestQuote1',
            // Status__c = 'Draft',
            Discount_Status__c = 'Pending',
            Quote_Discount__c = 10.0
            // Include any other required fields
            // Opportunity__c = createTestOpportunity().Id
        );
        testQuotes.add(quote1);
        
        Quotes__c quote2 = new Quotes__c(
            Name = 'TestQuote2',
            Status__c = 'Approved',
            Discount_Status__c = 'Approved',
            Quote_Discount__c = 5.0
            // Opportunity__c = createTestOpportunity().Id
        );
        testQuotes.add(quote2);

        Quotes__c quote3 = new Quotes__c(
            Name = 'TestQuote3',
            Status__c = 'Approved',
            Discount_Status__c = 'Approved',
            Quote_Discount__c = 5.0
            // Opportunity__c = createTestOpportunity().Id
        );
        testQuotes.add(quote3);

        Quotes__c quote4 = new Quotes__c(
            Name = 'TestQuote4',
            Status__c = 'Approved',
            Discount_Status__c = 'Approved',
            Quote_Discount__c = 5.0
            // Opportunity__c = createTestOpportunity().Id
        );
        testQuotes.add(quote4);

        Quotes__c quote5 = new Quotes__c(
            Name = 'TestQuote5',
            Status__c = 'Approved',
            Discount_Status__c = 'Approved',
            Quote_Discount__c = 5.0
            // Opportunity__c = createTestOpportunity().Id
        );
        testQuotes.add(quote5);

        Quotes__c quote6 = new Quotes__c(
            Name = 'TestQuote6',
            Status__c = 'Approved',
            Discount_Status__c = 'Approved',
            Quote_Discount__c = 5.0
            // Opportunity__c = createTestOpportunity().Id
        );
        testQuotes.add(quote6);
        
        // Add remaining quotes similarly
        
        // Insert all quotes in one DML with error handling
        Database.SaveResult[] srList = Database.insert(testQuotes, false);
        
        // Verify all records were inserted successfully
        for (Database.SaveResult sr : srList) {
            if (!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    System.debug('Error inserting test quote: ' + err.getMessage());
                }
            }
        }
        
        // Query back the inserted records to verify
        List<Quotes__c> insertedQuotes = [
            SELECT Id, Name 
            FROM Quotes__c 
            WHERE Name LIKE 'TestQuote%'
        ];
        System.debug('Successfully inserted ' + insertedQuotes.size() + ' test quotes');
    }
    
    // Helper method to create required related records
    private static Opportunity createTestOpportunity() {
        Opportunity opp = new Opportunity(
            Name = 'Test Opp',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opp;
        return opp;
    }

    @IsTest
    static void testApproveDiscount_SuccessfulApproval_NoDesiredDiscount() {
        List<Quotes__c> quotes = [SELECT Id, Name FROM Quotes__c WHERE Name = 'TestQuote1' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote1 should exist');
        Quotes__c testQuote = quotes[0];
        
        Test.startTest();
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = testQuote.Name;
        
        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(
            new List<DiscountApprovalFlowHandler.Input>{input}
        );
        Test.stopTest();
    
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(true, results[0].approved, 'Discount should be approved');
        
        Quotes__c updatedQuote = [SELECT Discount_Status__c FROM Quotes__c WHERE Id = :testQuote.Id LIMIT 1];
        System.assertEquals('Approved', updatedQuote.Discount_Status__c, 'Status should be Approved');
    }

    @IsTest
    static void testApproveDiscount_SuccessfulApproval_WithDesiredDiscount() {
        List<Quotes__c> quotes = [SELECT Id, Name, Discount_Status__c FROM Quotes__c WHERE Name = 'TestQuote1' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote1 should exist');
        Quotes__c testQuote1 = quotes[0];
        
        Test.startTest();
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = testQuote1.Name;
        input.desiredDiscount = 12.0;

        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(
            new List<DiscountApprovalFlowHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(true, results[0].approved, 'Discount should be approved');
        
        Quotes__c updatedQuote = [SELECT Discount_Status__c, Quote_Discount__c FROM Quotes__c WHERE Id = :testQuote1.Id LIMIT 1];
        System.assertEquals('Approved', updatedQuote.Discount_Status__c, 'Status should be Approved');
        System.assertEquals(12.0, updatedQuote.Quote_Discount__c, 'Quote discount should be updated to desired discount');
    }

    @IsTest
    static void testApproveDiscount_DesiredDiscountEqualsMaxAllowed() {
        List<Quotes__c> quotes = [SELECT Id, Name, Discount_Status__c FROM Quotes__c WHERE Name = 'TestQuote6' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote6 should exist');
        Quotes__c testQuote6 = quotes[0];
        
        Test.startTest();
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = testQuote6.Name;
        input.desiredDiscount = 15.0;

        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(
            new List<DiscountApprovalFlowHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(true, results[0].approved, 'Discount should be approved');
        
        Quotes__c updatedQuote = [SELECT Discount_Status__c FROM Quotes__c WHERE Id = :testQuote6.Id LIMIT 1];
        System.assertEquals('Approved', updatedQuote.Discount_Status__c, 'Status should be Approved');
    }

    @IsTest
    static void testApproveDiscount_QuoteNameMissing() {
        Test.startTest();
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = '';

        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(
            new List<DiscountApprovalFlowHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(false, results[0].approved, 'Discount should not be approved');
        System.assertEquals('Quote Name is required.', results[0].message != null ? results[0].message : 'Expected error message', 'Expected error message for missing quote name');
    }

    @IsTest
    static void testApproveDiscount_NoQuoteFound() {
        Test.startTest();
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = 'NonExistentQuote';
        
        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(
            new List<DiscountApprovalFlowHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(false, results[0].approved, 'Discount should not be approved');
        System.assertEquals('Quote not found.', results[0].message != null ? results[0].message : 'Expected error message', 'Expected error message for non-existent quote');
    }

    @IsTest
    static void testApproveDiscount_DiscountStatusNotPending() {
        List<Quotes__c> quotes = [SELECT Id, Name, Discount_Status__c FROM Quotes__c WHERE Name = 'TestQuote2' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote2 should exist');
        Quotes__c testQuote2 = quotes[0];

        test.startTest();
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = testQuote2.Name;

        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(
            new List<DiscountApprovalFlowHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(false, results[0].approved, 'Discount should not be approved');
        System.assertEquals('Discount Status is not Pending.', results[0].message != null ? results[0].message : 'Expected error message', 'Expected error message for non-pending status');
    }

    @IsTest
    static void testApproveDiscount_DiscountPercentageNotAvailable() {
        List<Quotes__c> quotes = [SELECT Id, Name, Quote_Discount__c, Discount_Status__c FROM Quotes__c WHERE Name = 'TestQuote3' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote3 should exist');
        Quotes__c testQuote3 = quotes[0];
        
        testQuote3.Quote_Discount__c = null;
        update testQuote3;
        
        Test.startTest();
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = testQuote3.Name;

        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(
            new List<DiscountApprovalFlowHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(false, results[0].approved, 'Discount should not be approved');
        System.assertEquals('Quote Discount percentage is not available.', results[0].message != null ? results[0].message : 'Expected error message', 'Expected error message for missing discount');
    }

    @IsTest
    static void testApproveDiscount_RequestedDiscountExceedsLimit() {
        List<Quotes__c> quotes = [SELECT Id, Name, Discount_Status__c FROM Quotes__c WHERE Name = 'TestQuote4' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote4 should exist');
        Quotes__c testQuote4 = quotes[0];
        
        Test.startTest();
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = testQuote4.Name;
        input.desiredDiscount = 20.0;

        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(
            new List<DiscountApprovalFlowHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(false, results[0].approved, 'Discount should not be approved');
        
        Quotes__c updatedQuote = [SELECT Discount_Status__c FROM Quotes__c WHERE Id = :testQuote4.Id LIMIT 1];
        System.assertEquals('Rejected', updatedQuote.Discount_Status__c, 'Status should be Rejected');
        System.assertEquals('Requested discount exceeds the eligible limit.', results[0].message != null ? results[0].message : 'Expected error message', 'Expected error message for exceeding limit');
    }

    @IsTest
    static void testApproveDiscount_RequestedDiscountLessThanCalculated() {
        List<Quotes__c> quotes = [SELECT Id, Name, Discount_Status__c, Quote_Discount__c FROM Quotes__c WHERE Name = 'TestQuote5' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote5 should exist');
        Quotes__c testQuote5 = quotes[0];
        
        Test.startTest();
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = testQuote5.Name;
        input.desiredDiscount = 8.0;

        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(
            new List<DiscountApprovalFlowHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(false, results[0].approved, 'Discount should not be approved');
        System.assertEquals('Desired discount cannot be less than existing quote discount unless it is for zero.', results[0].message != null ? results[0].message : 'Expected error message', 'Expected error message for discount less than calculated');
    }

    @IsTest
    static void testApproveDiscount_MultipleInputs() {
        List<Quotes__c> quotesForTest = [SELECT Id, Name, Discount_Status__c, Quote_Discount__c FROM Quotes__c WHERE Name IN ('TestQuote1', 'TestQuote4')];
        System.debug('Quotes found for MultipleInputs: ' + quotesForTest);
        System.assert(!quotesForTest.isEmpty(), 'Test quotes should exist');
        Map<String, Quotes__c> quoteMap = new Map<String, Quotes__c>();
        for (Quotes__c q : quotesForTest) {
            quoteMap.put(q.Name, q);
        }
        
        Test.startTest();
        List<DiscountApprovalFlowHandler.Input> inputs = new List<DiscountApprovalFlowHandler.Input>();
        
        DiscountApprovalFlowHandler.Input input1 = new DiscountApprovalFlowHandler.Input();
        input1.quoteName = quoteMap.get('TestQuote1')?.Name;
        inputs.add(input1);
        
        DiscountApprovalFlowHandler.Input input2 = new DiscountApprovalFlowHandler.Input();
        input2.quoteName = 'NonExistentQuote';
        inputs.add(input2);
        
        DiscountApprovalFlowHandler.Input input3 = new DiscountApprovalFlowHandler.Input();
        input3.quoteName = quoteMap.get('TestQuote4')?.Name;
        input3.desiredDiscount = 16.0;
        inputs.add(input3);

        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(inputs);
        Test.stopTest();

        System.assertEquals(3, results.size(), 'Should return three results');
        
        System.assertEquals(true, results[0].approved, 'TestQuote1 should be approved');
        System.assertEquals(false, results[1].approved, 'NonExistentQuote should not be approved');
        System.assertEquals('Quote not found.', results[1].message != null ? results[1].message : 'Expected error message', 'Expected error message for non-existent quote');
        System.assertEquals(false, results[2].approved, 'TestQuote4 should not be approved due to exceeding limit');
        System.assertEquals('Requested discount exceeds the eligible limit.', results[2].message != null ? results[2].message : 'Expected error message', 'Expected error message for exceeding limit');

        Quotes__c updatedQuote1 = [SELECT Discount_Status__c FROM Quotes__c WHERE Id = :quoteMap.get('TestQuote1').Id LIMIT 1];
        System.assertEquals('Approved', updatedQuote1.Discount_Status__c, 'TestQuote1 status should be Approved');

        Quotes__c updatedQuote4 = [SELECT Discount_Status__c FROM Quotes__c WHERE Id = :quoteMap.get('TestQuote4').Id LIMIT 1];
        System.assertEquals('Rejected', updatedQuote4.Discount_Status__c, 'TestQuote4 status should be Rejected');
    }

    @IsTest
    static void testApproveDiscount_NoCMDTConfig() {
        delete [SELECT Id FROM AXO_Meta_Data_Type__c];
        
        Test.startTest();
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = 'TestQuote1';

        List<DiscountApprovalFlowHandler.Output> results;
        Boolean exceptionThrown = false;
        String caughtMessage = '';

        try {
            results = DiscountApprovalFlowHandler.approveDiscount(new List<DiscountApprovalFlowHandler.Input>{input});
        } catch (Exception e) { 
            exceptionThrown = true;
            caughtMessage = e.getMessage();
        }
        Test.stopTest();

        System.assertEquals(true, exceptionThrown, 'Should throw an exception when no CMDT config found');
        System.assert(caughtMessage.contains('No AXO_Meta_Data_Type__c configuration') || caughtMessage.contains('configuration not found'), 
            'Error message should indicate missing configuration: ' + caughtMessage);
    }

    @IsTest
    static void testApproveDiscount_ZeroDesiredDiscount() {
        List<Quotes__c> quotes = [SELECT Id, Name, Discount_Status__c, Quote_Discount__c FROM Quotes__c WHERE Name = 'TestQuote5' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote5 should exist');
        Quotes__c testQuote5 = quotes[0];

        testQuote5.Quote_Discount__c = 20.0;
        update testQuote5;
        
        Test.startTest();
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = testQuote5.Name;
        input.desiredDiscount = 0.0;

        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(
            new List<DiscountApprovalFlowHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(true, results[0].approved, 'Discount should be approved for 0%');
        
        Quotes__c updatedQuote = [SELECT Discount_Status__c, Quote_Discount__c FROM Quotes__c WHERE Id = :testQuote5.Id LIMIT 1];
        System.assertEquals('Approved', updatedQuote.Discount_Status__c, 'Status should be Approved');
        System.assertEquals(0.0, updatedQuote.Quote_Discount__c, 'Quote discount should be 0.0');
    }
}