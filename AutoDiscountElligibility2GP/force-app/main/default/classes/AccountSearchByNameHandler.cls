public with sharing class AccountSearchByNameHandler {

    public class Input {
        @InvocableVariable(required=true)
        public String accountName;
    }

    public class Output {
        @InvocableVariable public List<Account> matches;
        @InvocableVariable public String richTextSummary; // ✅ Rich Text output
    }

    @InvocableMethod(label='Search Accounts by Name' description='Find accounts by name and return list for agent to choose')
    public static List<Output> searchAccounts(List<Input> inputs) {
        List<Output> responses = new List<Output>();

        for (Input input : inputs) {
            Output response = new Output();
            response.matches = new List<Account>();
            String richSummary = '';

            if (String.isBlank(input.accountName)) {
                response.richTextSummary = '<b>❌ No account name provided.</b>';
                responses.add(response);
                continue;
            }

            List<Account> accounts = [
                SELECT Id, Name, Phone, BillingCity
                FROM Account
                WHERE Name LIKE :('%' + input.accountName + '%')
                LIMIT 20
            ];

            if (accounts.isEmpty()) {
                response.richTextSummary = '<b>❌ No accounts found with name: "' + input.accountName + '".</b>';
                responses.add(response);
                continue;
            }

            richSummary += '<b>🔎 Accounts matching "' + input.accountName + '":</b><br/><ul>';

            for (Account acc : accounts) {
                
                

                // Append formatted HTML for each account
                richSummary += '<li><b>Name:</b> ' + acc.Name +
                               ' | <b>Phone:</b> ' + (acc.Phone != null ? acc.Phone : 'N/A') +
                               ' | <b>City:</b> ' + (acc.BillingCity != null ? acc.BillingCity : 'N/A') +
                               ' | <b>ID:</b> ' + acc.Id + '</li>';
            }

            richSummary += '</ul>';
            response.richTextSummary = richSummary;
            response.matches = accounts;
            responses.add(response);
        }

        return responses;
    }
}