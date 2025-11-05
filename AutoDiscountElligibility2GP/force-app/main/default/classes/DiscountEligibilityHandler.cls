public with sharing class DiscountEligibilityHandler {

    public class Result {
        public List<String> summary = new List<String>();
    }

    public class Input {
        @InvocableVariable(required=true)
        public Id accountId;
    }

    public class Output {
        @InvocableVariable
        public List<String> resultSummary;
    }

    @InvocableMethod(label='Check Discount Eligibility' description='Check if customer is eligible for a discount using Account ID')
    public static List<Output> checkDiscountEligibility(List<Input> requests) {
        List<Output> responses = new List<Output>();

        for (Input input : requests) {
            Output out = new Output();
            out.resultSummary = new List<String>();

            if (input.accountId == null) {
                out.resultSummary.add('❌ Account ID is required.');
                responses.add(out);
                continue;
            }

            Result res = checkEligibility(input.accountId);
            out.resultSummary = res.summary;
            responses.add(out);
        }

        return responses;
    }

    public static Result checkEligibility(Id accountId) {
        // Fetch rule from AXO_Meta_Data_Type__c for department CPQ
        List<AXO_Meta_Data_Type__c> rules = [
            SELECT Minimum_Quote_Approval_Rate__c,
                   Minimum_Quote_to_Order_Conversion_Rate__c,
                   Minimum_Payment_Ratio__c,
                   Eligible_Discount__c
            FROM AXO_Meta_Data_Type__c
            WHERE Active__c = true AND Department__c = 'CPQ'
            LIMIT 1
        ];

        if (rules.isEmpty()) {
            Result errorResult = new Result();
            errorResult.summary.add('❌ No active discount rule found for department CPQ.');
            return errorResult;
        }

        AXO_Meta_Data_Type__c rule = rules[0];

        Integer totalQuotes = 0;
        Integer approvedQuotes = 0;
        Integer convertedOrders = 0;

        Decimal totalInvoiced = 0;
        Decimal totalPaid = 0;

        List<Quotes__c> quotes = [SELECT Id, Status__c FROM Quotes__c WHERE Customer__c = :accountId];
        totalQuotes = quotes.size();

        Set<Id> approvedQuoteIds = new Set<Id>();
        for (Quotes__c q : quotes) {
            if (q.Status__c == 'Approved') {
                approvedQuoteIds.add(q.Id);
            }
        }
        approvedQuotes = approvedQuoteIds.size();

        // Count only orders that were created from APPROVED quotes
        Set<Id> convertedApprovedQuotes = new Set<Id>();
        for (Order o : [SELECT Quote__c FROM Order WHERE AccountId = :accountId AND Quote__c != null]) {
            if (approvedQuoteIds.contains(o.Quote__c)) {
                convertedApprovedQuotes.add(o.Quote__c);
            }
        }
        convertedOrders = convertedApprovedQuotes.size();

        List<Invoice__c> invoices = [
            SELECT Id, Sub_Total_Amount__c, Paid_Amount__c 
            FROM Invoice__c 
            WHERE Account__c = :accountId AND Status__c = 'Paid'
        ];
        for (Invoice__c inv : invoices) {
            totalInvoiced += inv.Sub_Total_Amount__c;
            totalPaid += inv.Paid_Amount__c;
        }

        Decimal quoteApprovalRate = (totalQuotes > 0) ? (Decimal.valueOf(approvedQuotes) / totalQuotes) * 100 : 0;
        Decimal conversionRate = (approvedQuotes > 0) ? (Decimal.valueOf(convertedOrders) / approvedQuotes) * 100 : 0;
        Decimal paymentRatio = (totalInvoiced > 0) ? (totalPaid / totalInvoiced) * 100 : 0;

        Boolean eligible = true;
        List<String> summary = new List<String>();

        summary.add('📊 Quote Approval Rate: ' + quoteApprovalRate.setScale(2) + '%');
        if (quoteApprovalRate < rule.Minimum_Quote_Approval_Rate__c) {
            eligible = false;
            summary.add('❌ Below required approval threshold of ' + rule.Minimum_Quote_Approval_Rate__c + '%');
        } else {
            summary.add('✅ Meets approval threshold');
        }

        summary.add('📊 Quote-to-Order Conversion Rate: ' + conversionRate.setScale(2) + '%');
        if (conversionRate < rule.Minimum_Quote_to_Order_Conversion_Rate__c) {
            eligible = false;
            summary.add('❌ Conversion rate is below threshold of ' + rule.Minimum_Quote_to_Order_Conversion_Rate__c + '%');
        } else {
            summary.add('✅ Meets conversion rate threshold');
        }

        summary.add('📊 Payment Ratio: ' + paymentRatio.setScale(2) + '%');
        if (paymentRatio < rule.Minimum_Payment_Ratio__c) {
            eligible = false;
            summary.add('❌ Payment ratio is below required ' + rule.Minimum_Payment_Ratio__c + '%');
        } else {
            summary.add('✅ Payment ratio is healthy');
        }

        Decimal discount = eligible ? rule.Eligible_Discount__c : 0;

        summary.add((eligible ? '🎉 Eligible for discount!' : '❌ Not eligible for discount.'));
        summary.add('💰 Recommended Discount: ' + discount.setScale(2) + '%');

        Result res = new Result();
        res.summary = summary;
        return res;
    }
}