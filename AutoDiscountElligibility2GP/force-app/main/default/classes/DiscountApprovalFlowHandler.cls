public with sharing class DiscountApprovalFlowHandler {

    public class Input {
        @InvocableVariable(required=true)
        public String quoteName;

        @InvocableVariable(required=false)
        public Decimal desiredDiscount; // From AgentForce prompt
    }

    public class Output {
        @InvocableVariable public Boolean approved;
        @InvocableVariable public String richTextSummary;
        @InvocableVariable public String message;
    }

    @InvocableMethod(label='Approve Discount for Quote (via AgentForce)')
    public static List<Output> approveDiscount(List<Input> inputList) {
        List<Output> results = new List<Output>();

        // Fetch the max allowed discount from CMDT
        // Discount_Rule__mdt config = [
        //     SELECT Minimum_Amount__c ,Eligible_Discount__c
        //     FROM Discount_Rule__mdt
        //     WHERE Active__c = true
        //     LIMIT 1
        // ];     
        
        
                AXO_Meta_Data_Type__c config = [
            SELECT Minimum_Quote_Amount__c, Eligible_Discount__c,
                Minimum_Quote_Approval_Rate__c, Minimum_Quote_to_Order_Conversion_Rate__c,
                Minimum_Payment_Ratio__c
            FROM AXO_Meta_Data_Type__c
            WHERE Active__c = true AND Department__c = 'CPQ'
            LIMIT 1
        ];

        Decimal maxAllowedDiscount = config.Eligible_Discount__c;

        for (Input input : inputList) {
            Output result = new Output();
            result.approved = false;

            if (String.isBlank(input.quoteName)) {
                result.richTextSummary = '❌ <b>Error:</b> Quote Name is missing.';
                results.add(result);
                continue;
            }

            List<Quotes__c> matchingQuotes = [
                SELECT Id, Name, Discount_Status__c, // Discount_Approved__c,
                       Quote_Discount__c, Recommended_Discount__c,
                       Quote_Discount_Percentage__c
                FROM Quotes__c
                WHERE Name = :input.quoteName
                LIMIT 1
            ];

            if (matchingQuotes.isEmpty()) {
                result.richTextSummary = '❌ <b>Error:</b> No quote found with Name: "' + input.quoteName + '".';
                results.add(result);
                continue;
            }

            Quotes__c quote = matchingQuotes[0];

            if (quote.Discount_Status__c != 'Pending') {
                result.richTextSummary = '⚠️ <b>Warning:</b> Discount cannot be approved. Current status is "<b>' + quote.Discount_Status__c + '</b>".';
                results.add(result);
                continue;
            }

            if (quote.Quote_Discount_Percentage__c == null) {
                result.richTextSummary = '❌ <b>Error:</b> Discount percentage is not available on the quote.';
                results.add(result);
                continue;
            }

            Decimal calculatedDiscount = quote.Quote_Discount_Percentage__c.setScale(2);
            Decimal finalDiscount = calculatedDiscount;

            if (input.desiredDiscount != null) {
                finalDiscount = input.desiredDiscount.setScale(2);

                if (finalDiscount > maxAllowedDiscount) {
                    result.richTextSummary = '❌ <b>Requested Discount Exceeds Limit:</b><br/>' +
                        'Requested: <b>' + finalDiscount + '%</b><br/>' +
                        'Allowed limit: <b>' + maxAllowedDiscount + '%</b><br/>' +
                        'Discount cannot be approved.';
                    quote.Quote_Discount__c = quote.Quote_Discount_Percentage__c;
            		quote.Recommended_Discount__c = config.Eligible_Discount__c;
           		    //quote.Discount_Approved__c = false;
            		quote.Discount_Status__c = 'Rejected';
                    results.add(result);
                    continue;
                }

                if (finalDiscount < calculatedDiscount) {
                    result.richTextSummary = '❌ <b>Requested Discount is less than already calculated value.</b><br/>' +
                        'Calculated: <b>' + calculatedDiscount + '%</b>, Requested: <b>' + finalDiscount + '%</b><br/>' +
                        'Please increase discount or leave it blank to approve the default calculated discount.';
                    results.add(result);
                    continue;
                }
            }

            // Approve
            quote.Quote_Discount__c = finalDiscount;
            quote.Recommended_Discount__c = config.Eligible_Discount__c;
           // quote.Discount_Approved__c = true;
            quote.Discount_Status__c = 'Approved';
            quote.Discount_Reason__c = 'Initial discount was: ' + calculatedDiscount + '%, approved via AgentForce. Final Discount: ' + finalDiscount + '%';

            update quote;

            result.richTextSummary = '✅ <b>Discount Approved:</b><br/>' +
                                     'Quote: <b>' + quote.Name + '</b><br/>' +
                					'Calculated: <b>' + calculatedDiscount + '%</b>' +
                                     'Final Discount: <b>' + finalDiscount + '%</b>';
            result.approved = true;
            results.add(result);
        }

        return results;
    }
}