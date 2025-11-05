public with sharing class DiscountEligibilityOrchestrator {

    public class Input {
        @InvocableVariable(required=true)
        public String quoteName;
                @InvocableVariable
        public String quoteId;
    }

    public class Output {
        @InvocableVariable public Decimal discount;
        @InvocableVariable public String richTextSummary;
    }

    @InvocableMethod(label='Evaluate Overall Discount Eligibility')
    public static List<Output> evaluate(List<Input> inputs) {
        List<Output> results = new List<Output>();

        // Step 1: Load minimum quote amount and eligible discount from AXO_Meta_Data_Type__c
        Decimal minQuoteAmount = 100; // fallback default
        Decimal eligibleDiscount = 5; // fallback default

        List<AXO_Meta_Data_Type__c> ruleList = [
            SELECT Minimum_Quote_Amount__c, Eligible_Discount__c
            FROM AXO_Meta_Data_Type__c
            WHERE Active__c = true AND Department__c = 'CPQ'
            LIMIT 1
        ];

        if (!ruleList.isEmpty()) {
            AXO_Meta_Data_Type__c rule = ruleList[0];
            if (rule.Minimum_Quote_Amount__c != null) {
                minQuoteAmount = rule.Minimum_Quote_Amount__c;
            }
            if (rule.Eligible_Discount__c != null) {
                eligibleDiscount = rule.Eligible_Discount__c;
            }
        }


            Output out = new Output();
            out.discount = 0;
            out.richTextSummary = '';
            
            List<Quotes__c> quoteList;
            if(inputs[0].quoteName == null || inputs[0].quoteName == ''){
                quoteList = [
                SELECT Id, Name, Customer__c, Total_Due__c, Quote_Discount_Percentage__c
                FROM Quotes__c
                WHERE id = :inputs[0].quoteId
                LIMIT 1
            ];
            }else{
                 quoteList = [
                SELECT Id, Name, Customer__c, Total_Due__c, Quote_Discount_Percentage__c
                FROM Quotes__c
                WHERE Name = :inputs[0].quoteName
                LIMIT 1
            ];
            }



            if (quoteList.isEmpty()) {
                out.richTextSummary = '❌ Quote not found with Name "' + inputs[0].quoteName + '".'; results.add(out); return results;
            }

            Quotes__c quote = quoteList[0]; Decimal totalDue = quote.Total_Due__c != null ? quote.Total_Due__c.setScale(2) : 0; Decimal discountPercent = quote.Quote_Discount_Percentage__c != null ? quote.Quote_Discount_Percentage__c.setScale(2) : 0;

            // Step 3: Check Quote Eligibility using AXO threshold
            Boolean isQuoteEligible = quote.Total_Due__c != null && quote.Total_Due__c >= minQuoteAmount;
            if (!isQuoteEligible) {
                out.richTextSummary = '❌ Quote not eligible. <br/>' +
                    '<b>Required Minimum:</b> $' + minQuoteAmount.setScale(2) + 
                    '<br/><b>Current Total Due:</b> $' + totalDue +
                    '<br/><b>Discount Percentage:</b> ' + discountPercent + '%';

                update new Quotes__c(
                    Id = quote.Id,
                    Discount_Status__c = 'Rejected',
                    Discount_Reason__c = 'Quote total below minimum required ($' + minQuoteAmount.setScale(2) + ')'
                );

                results.add(out);

        		return results;
            }

            // this below code in not coverd in test classes, write a test methord for this 
            out.richTextSummary += '✅ Quote eligible.<br/>' +
                                   '<b>Total Due:</b> $' + totalDue + '<br/>' +
                                   '<b>Minimum Required:</b> $' + minQuoteAmount.setScale(2) + '<br/>' +
                                   '<b>Discount Percentage:</b> ' + discountPercent + '%<hr/>';

            // Step 4: Check Account Eligibility
            DiscountEligibilityHandler.Result accountResult = DiscountEligibilityHandler.checkEligibility(quote.Customer__c);
            if (accountResult != null && accountResult.summary != null) {
                out.richTextSummary += '<b>Account Eligibility:</b><br/>';
                for (String line : accountResult.summary) {
                    out.richTextSummary += line + '<br/>';
                }

                Boolean allCriteriaMet = accountResult.summary.contains('✅ Meets approval threshold') && accountResult.summary.contains('✅ Meets conversion rate threshold') && accountResult.summary.contains('✅ Payment ratio is healthy');

                if (allCriteriaMet) {
                    out.richTextSummary += '<br/>✅ Account is eligible.';
                    out.discount = eligibleDiscount;

                    quote.Recommended_Discount__c = eligibleDiscount;
                    quote.Discount_Status__c = 'Pending';
                    quote.Discount_Reason__c = 'Quote and account are eligible. Pending admin approval.';
                    update quote;

                    out.richTextSummary += '<br/>🎯 Discount eligibility complete. Awaiting admin approval.';
                } else {
                    out.richTextSummary += '<br/>❌ Account is not eligible.';
                    quote.Discount_Status__c = 'Rejected';
                    quote.Recommended_Discount__c = 0;
                    quote.Quote_Discount__c = quote.Quote_Discount_Percentage__c;
                    //quote.Discount_Approved__c = false;
                    quote.Discount_Reason__c = 'Account did not meet all eligibility criteria.';
                    update quote;
                }
            } else {
                out.richTextSummary += '❌ Failed to evaluate account eligibility.'; quote.Discount_Status__c = 'Rejected'; quote.Recommended_Discount__c = 0;   quote.Discount_Reason__c = 'Account eligibility check failed.';  update quote;
            }

            results.add(out);
        

        return results;
    }
}