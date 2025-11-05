public with sharing class QuoteEligibilityHandler {
    
    public class Input {
        @InvocableVariable(required=true)
        public String quoteName;
    }

    public class Output {
        @InvocableVariable public String richTextSummary;
        @InvocableVariable public String quoteName;
    }

    @InvocableMethod(label='Check Quote Eligibility' description='Check if quote is eligible for discount based on criteria stored in AXO Meta Data Type')
    public static List<Output> checkQuoteEligibility(List<Input> inputs) {
        List<Output> results = new List<Output>();

        // Step 1: Load eligibility criteria from AXO_Meta_Data_Type__c for department CPQ
        List<AXO_Meta_Data_Type__c> ruleList = [
            SELECT Minimum_Quote_Amount__c
            FROM AXO_Meta_Data_Type__c
            WHERE Active__c = true AND Department__c = 'CPQ'
            LIMIT 1
        ];

        Decimal minAmount = 0;
        if (!ruleList.isEmpty()) {
            minAmount = ruleList[0].Minimum_Quote_Amount__c != null ? ruleList[0].Minimum_Quote_Amount__c : 0;
        } else {
            // Default fallback if rule not found
            minAmount = 10000;
        }

        for (Input input : inputs) {
            Output output = new Output();
            output.richTextSummary = '';

            if (String.isBlank(input.quoteName)) {
                output.richTextSummary = '❌ No Quote Name provided.';
                results.add(output);
                continue;
            }
            List<Quotes__c> matches = [
                SELECT Id, Name, Total_Due__c, Quote_Discount_Percentage__c
                FROM Quotes__c
                WHERE Name = :input.quoteName
                LIMIT 1
            ];
        
            if (matches.isEmpty()) {
                output.richTextSummary = '❌ No quote found with Name: "' + input.quoteName + '".';
                results.add(output);
                continue;
            }

            Quotes__c q = matches[0];
            output.quoteName = q.Name;

            Decimal totalDue = q.Total_Due__c != null ? q.Total_Due__c.setScale(2) : 0;
            Decimal discount = q.Quote_Discount_Percentage__c != null ? q.Quote_Discount_Percentage__c.setScale(2) : 0;

            if (q.Total_Due__c != null && q.Total_Due__c >= minAmount) {
                output.richTextSummary = '✅ <b>Quote is eligible</b> for a discount.<br/>' +
                                         '<b>Total Amount:</b> $' + totalDue + '<br/>' +
                                         '<b>Required Minimum:</b> $' + minAmount.setScale(2) + '<br/>' +
                                         '<b>Discount Percentage:</b> ' + discount + '%';
            } else {
                output.richTextSummary = '❌ <b>Quote not eligible.</b> Minimum required amount is $' +
                                         minAmount.setScale(2) + '<br/>' +
                                         '<b>Total Amount:</b> $' + totalDue + '<br/>' +
                                         '<b>Discount Percentage:</b> ' + discount + '%';
            }

            results.add(output);
        }

        return results;
    }
}