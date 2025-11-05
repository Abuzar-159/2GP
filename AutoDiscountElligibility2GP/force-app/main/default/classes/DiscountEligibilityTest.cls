@IsTest
public class DiscountEligibilityTest {

    // Test data setup for DiscountApprovalFlowHandler and AccountSearchByNameHandler
    @TestSetup
    static void setupTestData() {
        // Create an AXO_Meta_Data_Type__c record for configuration
        AXO_Meta_Data_Type__c config = new AXO_Meta_Data_Type__c(
            Active__c = true,
            Department__c = 'CPQ',
            Eligible_Discount__c = 15.00,
            Minimum_Quote_Amount__c = 999.00, // Ensure this value is within the valid range for your org's field definition
            Minimum_Quote_Approval_Rate__c = 0.8,
            Minimum_Quote_to_Order_Conversion_Rate__c = 0.7,
            Minimum_Payment_Ratio__c = 0.5
        );
        insert config;

        // Create test accounts for AccountSearchByNameHandler
        List<Account> testAccounts = new List<Account>();
        testAccounts.add(new Account(Name = 'Test Account Alpha', Phone = '111-222-3333', BillingCity = 'Springfield'));
        testAccounts.add(new Account(Name = 'Test Account Beta', Phone = '444-555-6666', BillingCity = 'Capital City'));
        insert testAccounts;
    }

    // --- Tests for AccountSearchByNameHandler ---

    @IsTest
    static void testSearchAccounts_Found() {
        AccountSearchByNameHandler.Input input = new AccountSearchByNameHandler.Input();
        input.accountName = 'Test Account';
        List<AccountSearchByNameHandler.Input> inputs = new List<AccountSearchByNameHandler.Input>{ input };

        Test.startTest();
        List<AccountSearchByNameHandler.Output> results = AccountSearchByNameHandler.searchAccounts(inputs);
        Test.stopTest();

        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(1, results.size(), 'Expected one output response.');
        AccountSearchByNameHandler.Output output = results[0];
        System.assert(output.matches != null, 'Matching accounts list should not be null.');
        System.assertEquals(2, output.matches.size(), 'Expected two matching accounts.');
        System.assert(output.richTextSummary.contains('Test Account Alpha'), 'Rich text summary should contain Test Account Alpha.');
        System.assert(output.richTextSummary.contains('Test Account Beta'), 'Rich text summary should contain Test Account Beta.');
        System.assert(output.richTextSummary.contains('<b>🔎 Accounts matching "Test Account":</b>'), 'Rich text summary should contain the search heading.');
    }

    @IsTest
    static void testSearchAccounts_NoMatch() {
        AccountSearchByNameHandler.Input input = new AccountSearchByNameHandler.Input();
        input.accountName = 'NonExistentAccount';
        List<AccountSearchByNameHandler.Input> inputs = new List<AccountSearchByNameHandler.Input>{ input };

        Test.startTest();
        List<AccountSearchByNameHandler.Output> results = AccountSearchByNameHandler.searchAccounts(inputs);
        Test.stopTest();

        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(1, results.size(), 'Expected one output response.');
        AccountSearchByNameHandler.Output output = results[0];
        System.assert(output.richTextSummary != null, 'Rich text summary should not be null.');
        System.assert(output.matches.isEmpty(), 'Matching accounts list should be empty.');
        System.assertEquals('<b>❌ No accounts found with name: "NonExistentAccount".</b>', output.richTextSummary, 'Rich text summary should indicate no accounts found.');
    }

    @IsTest
    static void testSearchAccounts_BlankInput() {
        AccountSearchByNameHandler.Input input = new AccountSearchByNameHandler.Input();
        input.accountName = '';
        List<AccountSearchByNameHandler.Input> inputs = new List<AccountSearchByNameHandler.Input>{ input };

        Test.startTest();
        List<AccountSearchByNameHandler.Output> results = AccountSearchByNameHandler.searchAccounts(inputs);
        Test.stopTest();

        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(1, results.size(), 'Expected one output response.');
        AccountSearchByNameHandler.Output output = results[0];
        System.assert(output.richTextSummary != null, 'Rich text summary should not be null.');
        System.assert(output.matches.isEmpty(), 'Matching accounts list should be empty for blank input.');
        System.assertEquals('<b>❌ No account name provided.</b>', output.richTextSummary, 'Rich text summary should indicate no name provided.');
    }

    @IsTest
    static void testSearchAccounts_MultipleInputs() {
        List<Account> multiTestAccounts = new List<Account>();
        multiTestAccounts.add(new Account(Name = 'Multi Test Account One', Phone = '777-888-9999', BillingCity = 'City A'));
        multiTestAccounts.add(new Account(Name = 'Multi Test Account Two', Phone = '123-456-7890', BillingCity = 'City B'));
        insert multiTestAccounts;

        List<AccountSearchByNameHandler.Input> inputs = new List<AccountSearchByNameHandler.Input>();
        AccountSearchByNameHandler.Input input1 = new AccountSearchByNameHandler.Input();
        input1.accountName = 'Multi Test';
        inputs.add(input1);
        AccountSearchByNameHandler.Input input2 = new AccountSearchByNameHandler.Input();
        input2.accountName = 'NonExistent';
        inputs.add(input2);

        Test.startTest();
        List<AccountSearchByNameHandler.Output> results = AccountSearchByNameHandler.searchAccounts(inputs);
        Test.stopTest();

        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(2, results.size(), 'Expected two output responses for two inputs.');
        AccountSearchByNameHandler.Output output1 = results[0];
        System.assert(output1.matches != null, 'Matching accounts list for input 1 should not be null.');
        System.assertEquals(2, output1.matches.size(), 'Expected two matching accounts for first input.');
        System.assert(output1.richTextSummary.contains('Multi Test Account One'), 'Rich text summary should contain Multi Test Account One.');
        AccountSearchByNameHandler.Output output2 = results[1];
        System.assert(output2.richTextSummary != null, 'Rich text summary should not be null.');
        System.assert(output2.matches.isEmpty(), 'Matching accounts list for input 2 should be empty.');
        System.assertEquals('<b>❌ No accounts found with name: "NonExistent".</b>', output2.richTextSummary, 'Rich text summary for input 2 should indicate no accounts found.');
    }

    // --- Tests for DiscountApprovalFlowHandler (Requires field name replacement) ---

    @IsTest
    static void testApproveDiscount_Success() {
        // Arrange
        AXO_Meta_Data_Type__c config = [SELECT Eligible_Discount__c FROM AXO_Meta_Data_Type__c WHERE Department__c = 'CPQ' LIMIT 1];

        Quotes__c testQuote = new Quotes__c(
            Name = 'Test Quote 001',
            Discount_Status__c = 'Pending',
            // =========================================================================
            // *** IMPORTANT: REPLACE THESE PLACEHOLDERS WITH YOUR ACTUAL FIELD API NAMES ***
            // Example: If Quote_Discount_Percentage__c is calculated as (Discount_Amount__c / Total_Amount__c) * 100,
            // Then replace 'Your_Total_Amount_Field__c' with 'Total_Amount__c' and 'Your_Discount_Amount_Field__c' with 'Discount_Amount__c'.
            // Set values such that Quote_Discount_Percentage__c calculates to 10.00.
            Your_Total_Amount_Field__c = 1000.00, // <--- REPLACE THIS PLACEHOLDER (e.g., 'Total_Quote_Value__c')
            Your_Discount_Amount_Field__c = 100.00 // <--- REPLACE THIS PLACEHOLDER (e.g., 'Discount_Override_Amount__c')
            // =========================================================================
        );
        insert testQuote;

        // Re-query to get the formula field value after insert. This is crucial for formula fields.
        testQuote = [SELECT Id, Name, Discount_Status__c, Quote_Discount_Percentage__c FROM Quotes__c WHERE Id = :testQuote.Id];


        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = 'Test Quote 001';
        input.desiredDiscount = 12.00; // Within the allowed limit (15.00)

        List<DiscountApprovalFlowHandler.Input> inputs = new List<DiscountApprovalFlowHandler.Input>{ input };

        Test.startTest();
        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(inputs);
        Test.stopTest();

        // Assert
        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(1, results.size(), 'Expected one output result.');

        DiscountApprovalFlowHandler.Output output = results[0];
        System.assertEquals(true, output.approved, 'Discount should be approved.');
        System.assert(output.richTextSummary.contains('✅ <b>Discount Approved:</b>'), 'Summary should indicate approval.');
        System.assert(output.richTextSummary.contains('Final Discount: <b>12.00%</b>'), 'Summary should show final discount.');

        Quotes__c updatedQuote = [SELECT Quote_Discount__c, Recommended_Discount__c, Discount_Status__c, Discount_Reason__c FROM Quotes__c WHERE Id = :testQuote.Id];
        System.assertEquals(12.00, updatedQuote.Quote_Discount__c, 'Quote_Discount__c should be updated to desired discount.');
        System.assertEquals(config.Eligible_Discount__c, updatedQuote.Recommended_Discount__c, 'Recommended_Discount__c should be updated.');
        System.assertEquals('Approved', updatedQuote.Discount_Status__c, 'Discount_Status__c should be Approved.');
        System.assert(updatedQuote.Discount_Reason__c.contains('Initial discount was: ' + testQuote.Quote_Discount_Percentage__c + '%, approved via AgentForce. Final Discount: 12.00%'), 'Discount_Reason__c should be set correctly.');
    }

    @IsTest
    static void testApproveDiscount_ExactLimit() {
        // Arrange
        AXO_Meta_Data_Type__c config = [SELECT Eligible_Discount__c FROM AXO_Meta_Data_Type__c WHERE Department__c = 'CPQ' LIMIT 1];

        Quotes__c testQuote = new Quotes__c(
            Name = 'Test Quote 002',
            Discount_Status__c = 'Pending',
            // =========================================================================
            // *** IMPORTANT: REPLACE THESE PLACEHOLDERS WITH YOUR ACTUAL FIELD API NAMES ***
            Your_Total_Amount_Field__c = 1000.00,
            Your_Discount_Amount_Field__c = 100.00 // Example for 10%
            // =========================================================================
        );
        insert testQuote;
        testQuote = [SELECT Id, Name, Discount_Status__c, Quote_Discount_Percentage__c FROM Quotes__c WHERE Id = :testQuote.Id]; // Re-query

        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = 'Test Quote 002';
        input.desiredDiscount = config.Eligible_Discount__c; // Exactly at the limit (15.00)

        List<DiscountApprovalFlowHandler.Input> inputs = new List<DiscountApprovalFlowHandler.Input>{ input };

        Test.startTest();
        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(inputs);
        Test.stopTest();

        // Assert
        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(1, results.size(), 'Expected one output result.');

        DiscountApprovalFlowHandler.Output output = results[0];
        System.assertEquals(true, output.approved, 'Discount should be approved.');
        System.assert(output.richTextSummary.contains('✅ <b>Discount Approved:</b>'), 'Summary should indicate approval.');
        System.assert(output.richTextSummary.contains('Final Discount: <b>15.00%</b>'), 'Summary should show final discount at limit.');

        Quotes__c updatedQuote = [SELECT Quote_Discount__c, Discount_Status__c FROM Quotes__c WHERE Id = :testQuote.Id];
        System.assertEquals(config.Eligible_Discount__c, updatedQuote.Quote_Discount__c, 'Quote_Discount__c should be updated to the exact limit.');
        System.assertEquals('Approved', updatedQuote.Discount_Status__c, 'Discount_Status__c should be Approved.');
    }

    @IsTest
    static void testApproveDiscount_ExceedsLimit() {
        // Arrange
        AXO_Meta_Data_Type__c config = [SELECT Eligible_Discount__c FROM AXO_Meta_Data_Type__c WHERE Department__c = 'CPQ' LIMIT 1];

        Quotes__c testQuote = new Quotes__c(
            Name = 'Test Quote 003',
            Discount_Status__c = 'Pending',
            // =========================================================================
            // *** IMPORTANT: REPLACE THESE PLACEHOLDERS WITH YOUR ACTUAL FIELD API NAMES ***
            Your_Total_Amount_Field__c = 1000.00,
            Your_Discount_Amount_Field__c = 100.00 // Example for 10%
            // =========================================================================
        );
        insert testQuote;
        testQuote = [SELECT Id, Name, Discount_Status__c, Quote_Discount_Percentage__c FROM Quotes__c WHERE Id = :testQuote.Id]; // Re-query


        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = 'Test Quote 003';
        input.desiredDiscount = 20.00; // Exceeds the allowed limit (15.00)

        List<DiscountApprovalFlowHandler.Input> inputs = new List<DiscountApprovalFlowHandler.Input>{ input };

        Test.startTest();
        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(inputs);
        Test.stopTest();

        // Assert
        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(1, results.size(), 'Expected one output result.');

        DiscountApprovalFlowHandler.Output output = results[0];
        System.assertEquals(false, output.approved, 'Discount should NOT be approved.');
        System.assert(output.richTextSummary.contains('❌ <b>Requested Discount Exceeds Limit:</b>'), 'Summary should indicate exceeding limit.');
        System.assert(output.richTextSummary.contains('Requested: <b>20.00%</b>'), 'Summary should show requested discount.');
        System.assert(output.richTextSummary.contains('Allowed limit: <b>15.00%</b>'), 'Summary should show allowed limit.');

        Quotes__c updatedQuote = [SELECT Quote_Discount__c, Discount_Status__c FROM Quotes__c WHERE Id = :testQuote.Id];
        System.assertEquals(testQuote.Quote_Discount_Percentage__c, updatedQuote.Quote_Discount__c, 'Quote_Discount__c should revert to original calculated discount (10.00).');
        System.assertEquals('Rejected', updatedQuote.Discount_Status__c, 'Discount_Status__c should be Rejected.');
    }

    @IsTest
    static void testApproveDiscount_RequestedLessThanCalculated() {
        // Arrange
        Quotes__c testQuote = new Quotes__c(
            Name = 'Test Quote 004',
            Discount_Status__c = 'Pending',
            // =========================================================================
            // *** IMPORTANT: REPLACE THESE PLACEHOLDERS WITH YOUR ACTUAL FIELD API NAMES ***
            Your_Total_Amount_Field__c = 1000.00,
            Your_Discount_Amount_Field__c = 120.00 // Example for 12%
            // =========================================================================
        );
        insert testQuote;
        testQuote = [SELECT Id, Name, Discount_Status__c, Quote_Discount_Percentage__c FROM Quotes__c WHERE Id = :testQuote.Id]; // Re-query


        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = 'Test Quote 004';
        input.desiredDiscount = 10.00; // Less than calculated discount (12.00)

        List<DiscountApprovalFlowHandler.Input> inputs = new List<DiscountApprovalFlowHandler.Input>{ input };

        Test.startTest();
        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(inputs);
        Test.stopTest();

        // Assert
        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(1, results.size(), 'Expected one output result.');

        DiscountApprovalFlowHandler.Output output = results[0];
        System.assertEquals(false, output.approved, 'Discount should NOT be approved.');
        System.assert(output.richTextSummary.contains('❌ <b>Requested Discount is less than already calculated value.</b>'), 'Summary should indicate requested is less.');

        Quotes__c updatedQuote = [SELECT Quote_Discount__c, Discount_Status__c FROM Quotes__c WHERE Id = :testQuote.Id];
        // In this path, Quote_Discount__c is not updated. It should retain its pre-existing value or null.
        System.assertEquals(null, updatedQuote.Quote_Discount__c, 'Quote_Discount__c should remain null or unchanged in this path.');
        System.assertEquals('Pending', updatedQuote.Discount_Status__c, 'Discount_Status__c should remain Pending.');
    }

    @IsTest
    static void testApproveDiscount_BlankQuoteName() {
        // Arrange
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = ''; // Blank quote name
        input.desiredDiscount = 5.00;

        List<DiscountApprovalFlowHandler.Input> inputs = new List<DiscountApprovalFlowHandler.Input>{ input };

        Test.startTest();
        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(inputs);
        Test.stopTest();

        // Assert
        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(1, results.size(), 'Expected one output result.');

        DiscountApprovalFlowHandler.Output output = results[0];
        System.assertEquals(false, output.approved, 'Discount should NOT be approved.');
        System.assertEquals('❌ <b>Error:</b> Quote Name is missing.', output.richTextSummary, 'Summary should indicate missing quote name.');
    }

    @IsTest
    static void testApproveDiscount_NoQuoteFound() {
        // Arrange
        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = 'NonExistentQuote'; // Quote name that won't match
        input.desiredDiscount = 5.00;

        List<DiscountApprovalFlowHandler.Input> inputs = new List<DiscountApprovalFlowHandler.Input>{ input };

        Test.startTest();
        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(inputs);
        Test.stopTest();

        // Assert
        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(1, results.size(), 'Expected one output result.');

        DiscountApprovalFlowHandler.Output output = results[0];
        System.assertEquals(false, output.approved, 'Discount should NOT be approved.');
        System.assertEquals('❌ <b>Error:</b> No quote found with Name: "NonExistentQuote".', output.richTextSummary, 'Summary should indicate no quote found.');
    }

    @IsTest
    static void testApproveDiscount_NotPendingStatus() {
        // Arrange
        Quotes__c testQuote = new Quotes__c(
            Name = 'Test Quote 005',
            Discount_Status__c = 'Approved', // Not 'Pending'
            // =========================================================================
            // *** IMPORTANT: REPLACE THESE PLACEHOLDERS WITH YOUR ACTUAL FIELD API NAMES ***
            Your_Total_Amount_Field__c = 1000.00,
            Your_Discount_Amount_Field__c = 100.00 // Example for 10%
            // =========================================================================
        );
        insert testQuote;
        testQuote = [SELECT Id, Name, Discount_Status__c, Quote_Discount_Percentage__c FROM Quotes__c WHERE Id = :testQuote.Id]; // Re-query

        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = 'Test Quote 005';
        input.desiredDiscount = 5.00;

        List<DiscountApprovalFlowHandler.Input> inputs = new List<DiscountApprovalFlowHandler.Input>{ input };

        Test.startTest();
        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(inputs);
        Test.stopTest();

        // Assert
        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(1, results.size(), 'Expected one output result.');

        DiscountApprovalFlowHandler.Output output = results[0];
        System.assertEquals(false, output.approved, 'Discount should NOT be approved.');
        System.assert(output.richTextSummary.contains('⚠️ <b>Warning:</b> Discount cannot be approved. Current status is "<b>Approved</b>".'), 'Summary should indicate incorrect status.');

        Quotes__c unchangedQuote = [SELECT Quote_Discount__c, Discount_Status__c FROM Quotes__c WHERE Id = :testQuote.Id];
        System.assertEquals('Approved', unchangedQuote.Discount_Status__c, 'Discount_Status__c should remain Approved.');
    }

    @IsTest
    static void testApproveDiscount_NullDiscountPercentage() {
        // Arrange
        Quotes__c testQuote = new Quotes__c(
            Name = 'Test Quote 006',
            Discount_Status__c = 'Pending'
            // Intentionally DO NOT set source fields for Quote_Discount_Percentage__c here
            // to ensure it remains null for this test case.
        );
        insert testQuote;
        // No re-query needed if we want Quote_Discount_Percentage__c to be null


        DiscountApprovalFlowHandler.Input input = new DiscountApprovalFlowHandler.Input();
        input.quoteName = 'Test Quote 006';
        input.desiredDiscount = 5.00;

        List<DiscountApprovalFlowHandler.Input> inputs = new List<DiscountApprovalFlowHandler.Input>{ input };

        Test.startTest();
        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(inputs);
        Test.stopTest();

        // Assert
        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(1, results.size(), 'Expected one output result.');

        DiscountApprovalFlowHandler.Output output = results[0];
        System.assertEquals(false, output.approved, 'Discount should NOT be approved.');
        System.assertEquals('❌ <b>Error:</b> Discount percentage is not available on the quote.', output.richTextSummary, 'Summary should indicate missing discount percentage.');

        Quotes__c unchangedQuote = [SELECT Quote_Discount_Percentage__c FROM Quotes__c WHERE Id = :testQuote.Id];
        System.assertEquals(null, unchangedQuote.Quote_Discount_Percentage__c, 'Quote_Discount_Percentage__c should remain null.');
    }

    @IsTest
    static void testApproveDiscount_MultipleInputsMixedResults() {
        // Arrange
        AXO_Meta_Data_Type__c config = [SELECT Eligible_Discount__c FROM AXO_Meta_Data_Type__c WHERE Department__c = 'CPQ' LIMIT 1];

        // =========================================================================
        // *** IMPORTANT: YOU MUST REPLACE THESE PLACEHOLDERS WITH YOUR ACTUAL FIELD API NAMES ***
        // Set values such that Quote_Discount_Percentage__c calculates as expected for each quote.
        Quotes__c quote1 = new Quotes__c(Name = 'Multi Quote 1', Discount_Status__c = 'Pending', Your_Total_Amount_Field__c = 1000.00, Your_Discount_Amount_Field__c = 80.00); // Example for 8%
        Quotes__c quote2 = new Quotes__c(Name = 'Multi Quote 2', Discount_Status__c = 'Approved', Your_Total_Amount_Field__c = 1000.00, Your_Discount_Amount_Field__c = 50.00); // Example for 5%
        Quotes__c quote3 = new Quotes__c(Name = 'Multi Quote 3', Discount_Status__c = 'Pending', Your_Total_Amount_Field__c = 1000.00, Your_Discount_Amount_Field__c = 120.00); // Example for 12%
        Quotes__c quote4 = new Quotes__c(Name = 'Multi Quote 4', Discount_Status__c = 'Pending', Your_Total_Amount_Field__c = 1000.00, Your_Discount_Amount_Field__c = 100.00); // Example for 10%
        Quotes__c quote5 = new Quotes__c(Name = 'Multi Quote 5', Discount_Status__c = 'Pending'); // Intentionally null percentage for a specific failure path
        // =========================================================================

        List<Quotes__c> quotesToInsert = new List<Quotes__c>{quote1, quote2, quote3, quote4, quote5};
        insert quotesToInsert;

        // Re-query to populate formula fields after insert
        quotesToInsert = [SELECT Id, Name, Discount_Status__c, Quote_Discount_Percentage__c, Quote_Discount__c, Recommended_Discount__c, Discount_Reason__c FROM Quotes__c WHERE Id IN :new Set<Id>{quote1.Id, quote2.Id, quote3.Id, quote4.Id, quote5.Id}];

        // Assign back to original variables to ensure proper ID mapping and updated fields
        Map<Id, Quotes__c> queriedQuotesMap = new Map<Id, Quotes__c>(quotesToInsert);
        quote1 = queriedQuotesMap.get(quote1.Id);
        quote2 = queriedQuotesMap.get(quote2.Id);
        quote3 = queriedQuotesMap.get(quote3.Id);
        quote4 = queriedQuotesMap.get(quote4.Id);
        quote5 = queriedQuotesMap.get(quote5.Id);


        List<DiscountApprovalFlowHandler.Input> inputs = new List<DiscountApprovalFlowHandler.Input>();

        // Input 1: Should succeed (8% -> 10% desired, within 15% limit)
        DiscountApprovalFlowHandler.Input input1 = new DiscountApprovalFlowHandler.Input();
        input1.quoteName = 'Multi Quote 1';
        input1.desiredDiscount = 10.00;
        inputs.add(input1);

        // Input 2: Should fail due to status ('Approved')
        DiscountApprovalFlowHandler.Input input2 = new DiscountApprovalFlowHandler.Input();
        input2.quoteName = 'Multi Quote 2';
        input2.desiredDiscount = 5.00;
        inputs.add(input2);

        // Input 3: Should fail due to exceeding limit (12% -> 20% desired, limit 15%)
        DiscountApprovalFlowHandler.Input input3 = new DiscountApprovalFlowHandler.Input();
        input3.quoteName = 'Multi Quote 3';
        input3.desiredDiscount = 20.00;
        inputs.add(input3);

        // Input 4: Should succeed with default calculated discount (no desiredDiscount, uses 10%)
        DiscountApprovalFlowHandler.Input input4 = new DiscountApprovalFlowHandler.Input();
        input4.quoteName = 'Multi Quote 4';
        input4.desiredDiscount = null;
        inputs.add(input4);
        
        // Input 5: Should fail due to null Quote_Discount_Percentage__c
        DiscountApprovalFlowHandler.Input input5 = new DiscountApprovalFlowHandler.Input();
        input5.quoteName = 'Multi Quote 5';
        input5.desiredDiscount = 5.00;
        inputs.add(input5);


        Test.startTest();
        List<DiscountApprovalFlowHandler.Output> results = DiscountApprovalFlowHandler.approveDiscount(inputs);
        Test.stopTest();

        // Assertions
        System.assert(results != null, 'Results should not be null.');
        System.assertEquals(5, results.size(), 'Expected five output results.');

        // Assert for Input 1 (Success)
        System.assertEquals(true, results[0].approved, 'Result 1 should be approved.');
        System.assert(results[0].richTextSummary.contains('Final Discount: <b>10.00%</b>'), 'Result 1 summary should show final discount.');

        // Assert for Input 2 (Fail - Status)
        System.assertEquals(false, results[1].approved, 'Result 2 should not be approved.');
        System.assert(results[1].richTextSummary.contains('Current status is "<b>Approved</b>"'), 'Result 2 summary should indicate wrong status.');

        // Assert for Input 3 (Fail - Exceeds Limit)
        System.assertEquals(false, results[2].approved, 'Result 3 should not be approved.');
        System.assert(results[2].richTextSummary.contains('Requested Discount Exceeds Limit'), 'Result 3 summary should indicate exceeding limit.');

        // Assert for Input 4 (Success with default calculated)
        System.assertEquals(true, results[3].approved, 'Result 4 should be approved.');
        System.assert(results[3].richTextSummary.contains('Final Discount: <b>10.00%</b>'), 'Result 4 summary should show calculated discount.');
        
        // Assert for Input 5 (Fail - Null Discount Percentage)
        System.assertEquals(false, results[4].approved, 'Result 5 should not be approved.');
        System.assertEquals('❌ <b>Error:</b> Discount percentage is not available on the quote.', results[4].richTextSummary, 'Result 5 summary should indicate missing discount percentage.');


        // Verify database state for updated quotes
        List<Quotes__c> finalQuotes = [SELECT Name, Quote_Discount__c, Discount_Status__c, Discount_Reason__c, Quote_Discount_Percentage__c FROM Quotes__c WHERE Id IN :new Set<Id>{quote1.Id, quote2.Id, quote3.Id, quote4.Id, quote5.Id}];
        Map<Id, Quotes__c> finalQuotesMap = new Map<Id, Quotes__c>(finalQuotes);

        for(Quotes__c q : finalQuotes) {
            if (q.Name == 'Multi Quote 1') {
                System.assertEquals(10.00, q.Quote_Discount__c, 'Multi Quote 1 discount should be updated.');
                System.assertEquals('Approved', q.Discount_Status__c, 'Multi Quote 1 status should be Approved.');
            } else if (q.Name == 'Multi Quote 2') {
                // Assert based on initial value if it wasn't supposed to change.
                // Assuming it was set to 5% by formula for the handler to read.
                System.assertEquals(5.00, q.Quote_Discount__c, 'Multi Quote 2 discount should remain unchanged.');
                System.assertEquals('Approved', q.Discount_Status__c, 'Multi Quote 2 status should remain Approved.');
            } else if (q.Name == 'Multi Quote 3') {
                 // If Quote_Discount_Percentage__c was 12%, it should revert to that.
                 System.assertEquals(12.00, q.Quote_Discount__c, 'Multi Quote 3 discount should revert to original.');
                System.assertEquals('Rejected', q.Discount_Status__c, 'Multi Quote 3 status should be Rejected.');
            } else if (q.Name == 'Multi Quote 4') {
                // If Quote_Discount_Percentage__c was 10%, it should be updated to that.
                System.assertEquals(10.00, q.Quote_Discount__c, 'Multi Quote 4 discount should be updated to calculated.');
                System.assertEquals('Approved', q.Discount_Status__c, 'Multi Quote 4 status should be Approved.');
            } else if (q.Name == 'Multi Quote 5') {
                System.assertEquals(null, q.Quote_Discount__c, 'Multi Quote 5 discount should remain null or unchanged.');
                System.assertEquals('Pending', q.Discount_Status__c, 'Multi Quote 5 status should remain Pending (not rejected by handler).');
            }
        }
    }
}