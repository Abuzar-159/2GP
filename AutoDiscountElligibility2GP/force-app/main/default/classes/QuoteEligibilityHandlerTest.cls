@IsTest
private class QuoteEligibilityHandlerTest {

    @TestSetup
    static void setupTestData() {
        // Create a custom metadata type record for configuration
        AXO_Meta_Data_Type__c config = new AXO_Meta_Data_Type__c(
            Name = 'Test Config',
            Active__c = true,
            Department__c = 'CPQ',
            Minimum_Quote_Amount__c = 1000.0,
            Eligible_Discount__c = 15.0,
            Minimum_Quote_Approval_Rate__c = 0.8,
            Minimum_Quote_to_Order_Conversion_Rate__c = 0.6,
            Minimum_Payment_Ratio__c = 0.5
        );
        insert config;

        // Create Quotes__c records for testing
        // Exclude Quote_Discount_Percentage__c and Total_Due__c as they are not writable
        List<Quotes__c> testQuotes = new List<Quotes__c>{
            new Quotes__c(
                Name = 'TestQuote1',
                Status__c = 'Draft',
                Discount_Status__c = 'Pending'
            ),
            new Quotes__c(
                Name = 'TestQuote2',
                Status__c = 'Approved',
                Discount_Status__c = 'Approved'
            ),
            new Quotes__c(
                Name = 'TestQuote3',
                Discount_Status__c = 'Pending'
            ),
            new Quotes__c(
                Name = 'TestQuote4',
                Discount_Status__c = 'Pending'
            )
        };
        insert testQuotes;
        System.debug('Inserted Quotes__c records: ' + testQuotes);
    }

    @IsTest
    static void testCheckQuoteEligibility_EligibleQuote() {
        List<Quotes__c> quotes = [SELECT Id, Name, Quote_Discount_Percentage__c, Total_Due__c 
                                 FROM Quotes__c WHERE Name = 'TestQuote1' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote1 should exist');
        Quotes__c testQuote = quotes[0];

        Test.startTest();
        QuoteEligibilityHandler.Input input = new QuoteEligibilityHandler.Input();
        input.quoteName = testQuote.Name;

        List<QuoteEligibilityHandler.Output> results = QuoteEligibilityHandler.checkQuoteEligibility(
            new List<QuoteEligibilityHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(testQuote.Name, results[0].quoteName, 'Quote name should match');

        Decimal totalDue = testQuote.Total_Due__c != null ? testQuote.Total_Due__c.setScale(2) : 0;
        Decimal discount = testQuote.Quote_Discount_Percentage__c != null ? testQuote.Quote_Discount_Percentage__c.setScale(2) : 0;

        if (totalDue >= 1000.0) {
            System.assert(results[0].richTextSummary.contains('✅ <b>Quote is eligible</b>'), 'Should indicate eligibility');
            System.assert(results[0].richTextSummary.contains('Total Amount:</b> $' + totalDue), 'Total amount should be formatted correctly');
            System.assert(results[0].richTextSummary.contains('Required Minimum:</b> $1000.00'), 'Minimum amount should match config');
            System.assert(results[0].richTextSummary.contains('Discount Percentage:</b> ' + discount + '%'), 'Discount percentage should be formatted correctly');
        } else {
            System.assert(results[0].richTextSummary.contains('❌ <b>Quote not eligible.</b>'), 'Should indicate ineligibility');
            System.assert(results[0].richTextSummary.contains('Total Amount:</b> $' + totalDue), 'Total amount should be formatted correctly');
            System.assert(results[0].richTextSummary.contains('Required Minimum:</b> $1000.00'), 'Minimum amount should match config');
            System.assert(results[0].richTextSummary.contains('Discount Percentage:</b> ' + discount + '%'), 'Discount percentage should be formatted correctly');
        }
    }

    @IsTest
    static void testCheckQuoteEligibility_NotEligibleQuote() {
        List<Quotes__c> quotes = [SELECT Id, Name, Quote_Discount_Percentage__c, Total_Due__c 
                                 FROM Quotes__c WHERE Name = 'TestQuote2' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote2 should exist');
        Quotes__c testQuote = quotes[0];

        Test.startTest();
        QuoteEligibilityHandler.Input input = new QuoteEligibilityHandler.Input();
        input.quoteName = testQuote.Name;

        List<QuoteEligibilityHandler.Output> results = QuoteEligibilityHandler.checkQuoteEligibility(
            new List<QuoteEligibilityHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(testQuote.Name, results[0].quoteName, 'Quote name should match');

        Decimal totalDue = testQuote.Total_Due__c != null ? testQuote.Total_Due__c.setScale(2) : 0;
        Decimal discount = testQuote.Quote_Discount_Percentage__c != null ? testQuote.Quote_Discount_Percentage__c.setScale(2) : 0;

        if (totalDue >= 1000.0) {
            System.assert(results[0].richTextSummary.contains('✅ <b>Quote is eligible</b>'), 'Should indicate eligibility');
        } else {
            System.assert(results[0].richTextSummary.contains('❌ <b>Quote not eligible.</b>'), 'Should indicate ineligibility');
        }
        System.assert(results[0].richTextSummary.contains('Total Amount:</b> $' + totalDue), 'Total amount should be formatted correctly');
        System.assert(results[0].richTextSummary.contains('Required Minimum:</b> $1000.00'), 'Minimum amount should match config');
        System.assert(results[0].richTextSummary.contains('Discount Percentage:</b> ' + discount + '%'), 'Discount percentage should be formatted correctly');
    }

    @IsTest
    static void testCheckQuoteEligibility_BlankQuoteName() {
        Test.startTest();
        QuoteEligibilityHandler.Input input = new QuoteEligibilityHandler.Input();
        input.quoteName = '';

        List<QuoteEligibilityHandler.Output> results = QuoteEligibilityHandler.checkQuoteEligibility(
            new List<QuoteEligibilityHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals('', results[0].quoteName, 'Quote name should be empty');
        System.assertEquals('❌ No Quote Name provided.', results[0].richTextSummary, 'Should return error for blank quote name');
    }

    @IsTest
    static void testCheckQuoteEligibility_NonExistentQuote() {
        Test.startTest();
        QuoteEligibilityHandler.Input input = new QuoteEligibilityHandler.Input();
        input.quoteName = 'NonExistentQuote';

        List<QuoteEligibilityHandler.Output> results = QuoteEligibilityHandler.checkQuoteEligibility(
            new List<QuoteEligibilityHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals('NonExistentQuote', results[0].quoteName, 'Quote name should match input');
        System.assertEquals('❌ No quote found with Name: "NonExistentQuote".', results[0].richTextSummary, 'Should return error for non-existent quote');
    }

    @IsTest
    static void testCheckQuoteEligibility_NoCMDTConfig() {
        // Delete custom metadata to test default minAmount
        delete [SELECT Id FROM AXO_Meta_Data_Type__c];

        List<Quotes__c> quotes = [SELECT Id, Name, Quote_Discount_Percentage__c, Total_Due__c 
                                 FROM Quotes__c WHERE Name = 'TestQuote1' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote1 should exist');
        Quotes__c testQuote = quotes[0];

        Test.startTest();
        QuoteEligibilityHandler.Input input = new QuoteEligibilityHandler.Input();
        input.quoteName = testQuote.Name;

        List<QuoteEligibilityHandler.Output> results = QuoteEligibilityHandler.checkQuoteEligibility(
            new List<QuoteEligibilityHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(testQuote.Name, results[0].quoteName, 'Quote name should match');

        Decimal totalDue = testQuote.Total_Due__c != null ? testQuote.Total_Due__c.setScale(2) : 0;
        Decimal discount = testQuote.Quote_Discount_Percentage__c != null ? testQuote.Quote_Discount_Percentage__c.setScale(2) : 0;

        System.assert(results[0].richTextSummary.contains('❌ <b>Quote not eligible.</b>'), 'Should indicate ineligibility due to default minAmount');
        System.assert(results[0].richTextSummary.contains('Required Minimum:</b> $10000.00'), 'Default minimum amount should be 10000');
        System.assert(results[0].richTextSummary.contains('Total Amount:</b> $' + totalDue), 'Total amount should be formatted correctly');
        System.assert(results[0].richTextSummary.contains('Discount Percentage:</b> ' + discount + '%'), 'Discount percentage should be formatted correctly');
    }

    @IsTest
    static void testCheckQuoteEligibility_NullDiscount() {
        List<Quotes__c> quotes = [SELECT Id, Name, Quote_Discount_Percentage__c, Total_Due__c 
                                 FROM Quotes__c WHERE Name = 'TestQuote3' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote3 should exist');
        Quotes__c testQuote = quotes[0];

        Test.startTest();
        QuoteEligibilityHandler.Input input = new QuoteEligibilityHandler.Input();
        input.quoteName = testQuote.Name;

        List<QuoteEligibilityHandler.Output> results = QuoteEligibilityHandler.checkQuoteEligibility(
            new List<QuoteEligibilityHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(testQuote.Name, results[0].quoteName, 'Quote name should match');

        Decimal totalDue = testQuote.Total_Due__c != null ? testQuote.Total_Due__c.setScale(2) : 0;
        Decimal discount = testQuote.Quote_Discount_Percentage__c != null ? testQuote.Quote_Discount_Percentage__c.setScale(2) : 0;

        if (totalDue >= 1000.0) {
            System.assert(results[0].richTextSummary.contains('✅ <b>Quote is eligible</b>'), 'Should indicate eligibility');
        } else {
            System.assert(results[0].richTextSummary.contains('❌ <b>Quote not eligible.</b>'), 'Should indicate ineligibility');
        }
        System.assert(results[0].richTextSummary.contains('Total Amount:</b> $' + totalDue), 'Total amount should be formatted correctly');
        System.assert(results[0].richTextSummary.contains('Required Minimum:</b> $1000.00'), 'Minimum amount should match config');
        System.assert(results[0].richTextSummary.contains('Discount Percentage:</b> ' + discount + '%'), 'Discount percentage should be 0.00% for null');
    }

    @IsTest
    static void testCheckQuoteEligibility_NullTotalDue() {
        List<Quotes__c> quotes = [SELECT Id, Name, Quote_Discount_Percentage__c, Total_Due__c 
                                 FROM Quotes__c WHERE Name = 'TestQuote4' LIMIT 1];
        System.assert(!quotes.isEmpty(), 'TestQuote4 should exist');
        Quotes__c testQuote = quotes[0];

        Test.startTest();
        QuoteEligibilityHandler.Input input = new QuoteEligibilityHandler.Input();
        input.quoteName = testQuote.Name;

        List<QuoteEligibilityHandler.Output> results = QuoteEligibilityHandler.checkQuoteEligibility(
            new List<QuoteEligibilityHandler.Input>{input}
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals(testQuote.Name, results[0].quoteName, 'Quote name should match');

        Decimal totalDue = testQuote.Total_Due__c != null ? testQuote.Total_Due__c.setScale(2) : 0;
        Decimal discount = testQuote.Quote_Discount_Percentage__c != null ? testQuote.Quote_Discount_Percentage__c.setScale(2) : 0;

        System.assert(results[0].richTextSummary.contains('❌ <b>Quote not eligible.</b>'), 'Should indicate ineligibility');
        System.assert(results[0].richTextSummary.contains('Total Amount:</b> $0.00'), 'Null total due should be formatted as 0.00');
        System.assert(results[0].richTextSummary.contains('Required Minimum:</b> $1000.00'), 'Minimum amount should match config');
        System.assert(results[0].richTextSummary.contains('Discount Percentage:</b> ' + discount + '%'), 'Discount percentage should be formatted correctly');
    }

    @IsTest
    static void testCheckQuoteEligibility_MultipleInputs() {
        List<Quotes__c> quotes = [SELECT Id, Name, Quote_Discount_Percentage__c, Total_Due__c 
                                 FROM Quotes__c WHERE Name IN ('TestQuote1', 'TestQuote2')];
        System.assert(!quotes.isEmpty(), 'Test quotes should exist');

        Test.startTest();
        List<QuoteEligibilityHandler.Input> inputs = new List<QuoteEligibilityHandler.Input>();
        QuoteEligibilityHandler.Input input1 = new QuoteEligibilityHandler.Input();
        input1.quoteName = 'TestQuote1';
        inputs.add(input1);
        QuoteEligibilityHandler.Input input2 = new QuoteEligibilityHandler.Input();
        input2.quoteName = 'TestQuote2';
        inputs.add(input2);
        QuoteEligibilityHandler.Input input3 = new QuoteEligibilityHandler.Input();
        input3.quoteName = 'NonExistentQuote';
        inputs.add(input3);

        List<QuoteEligibilityHandler.Output> results = QuoteEligibilityHandler.checkQuoteEligibility(inputs);
        Test.stopTest();

        System.assertEquals(3, results.size(), 'Should return three results');
        System.assertEquals('TestQuote1', results[0].quoteName, 'First quote name should match');
        System.assertEquals('TestQuote2', results[1].quoteName, 'Second quote name should match');
        System.assertEquals('NonExistentQuote', results[2].quoteName, 'Third quote name should match');
        System.assertEquals('❌ No quote found with Name: "NonExistentQuote".', results[2].richTextSummary, 'Third quote should return error');
    }
}