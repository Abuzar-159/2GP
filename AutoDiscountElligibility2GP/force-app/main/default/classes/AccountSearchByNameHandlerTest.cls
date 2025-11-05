@IsTest
public class AccountSearchByNameHandlerTest {

    @IsTest
    static void testSearchAccounts_Found() {
        // Setup: Create test accounts
        List<Account> testAccounts = new List<Account>();
        testAccounts.add(new Account(Name = 'Test Account Alpha', Phone = '111-222-3333', BillingCity = 'Springfield'));
        testAccounts.add(new Account(Name = 'Test Account Beta', Phone = '444-555-6666', BillingCity = 'Capital City'));
        insert testAccounts;

        // Prepare input for the invocable method
        AccountSearchByNameHandler.Input input = new AccountSearchByNameHandler.Input();
        input.accountName = 'Test Account'; // Search for a common part of the name
        List<AccountSearchByNameHandler.Input> inputs = new List<AccountSearchByNameHandler.Input>();
        inputs.add(input);

        // Call the invocable method
        List<AccountSearchByNameHandler.Output> results = AccountSearchByNameHandler.searchAccounts(inputs);

        // Assertions
        System.assertEquals(1, results.size(), 'Expected one output response.');

        AccountSearchByNameHandler.Output output = results[0];
        System.assertEquals(2, output.matches.size(), 'Expected two matching accounts.');
        System.assert(output.richTextSummary.contains('Test Account Alpha'), 'Rich text summary should contain Test Account Alpha.');
        System.assert(output.richTextSummary.contains('Test Account Beta'), 'Rich text summary should contain Test Account Beta.');
        System.assert(output.richTextSummary.contains('<b>🔎 Accounts matching "Test Account":</b>'), 'Rich text summary should contain the search heading.');
    }

    @IsTest
    static void testSearchAccounts_NoMatch() {
        // Setup: No accounts inserted to ensure no match
        // Prepare input for the invocable method
        AccountSearchByNameHandler.Input input = new AccountSearchByNameHandler.Input();
        input.accountName = 'NonExistentAccount';
        List<AccountSearchByNameHandler.Input> inputs = new List<AccountSearchByNameHandler.Input>();
        inputs.add(input);

        // Call the invocable method
        List<AccountSearchByNameHandler.Output> results = AccountSearchByNameHandler.searchAccounts(inputs);

        // Assertions
        System.assertEquals(1, results.size(), 'Expected one output response.');

        AccountSearchByNameHandler.Output output = results[0];
        System.assert(output.matches.isEmpty(), 'Matching accounts list should be empty.');
        System.assertEquals('<b>❌ No accounts found with name: "NonExistentAccount".</b>', output.richTextSummary, 'Rich text summary should indicate no accounts found.');
    }

    @IsTest
    static void testSearchAccounts_BlankInput() {
        // Prepare input with a blank account name
        AccountSearchByNameHandler.Input input = new AccountSearchByNameHandler.Input();
        input.accountName = ''; // Blank input
        List<AccountSearchByNameHandler.Input> inputs = new List<AccountSearchByNameHandler.Input>();
        inputs.add(input);

        // Call the invocable method
        List<AccountSearchByNameHandler.Output> results = AccountSearchByNameHandler.searchAccounts(inputs);

        // Assertions
        System.assertEquals(1, results.size(), 'Expected one output response.');

        AccountSearchByNameHandler.Output output = results[0];
        System.assert(output.matches.isEmpty(), 'Matching accounts list should be empty for blank input.');
        System.assertEquals('<b>❌ No account name provided.</b>', output.richTextSummary, 'Rich text summary should indicate no name provided.');
    }

    @IsTest
    static void testSearchAccounts_MultipleInputs() {
        // Setup: Create test accounts
        List<Account> testAccounts = new List<Account>();
        testAccounts.add(new Account(Name = 'Multi Test Account One', Phone = '777-888-9999', BillingCity = 'City A'));
        testAccounts.add(new Account(Name = 'Multi Test Account Two', Phone = '123-456-7890', BillingCity = 'City B'));
        insert testAccounts;

        // Prepare multiple inputs
        List<AccountSearchByNameHandler.Input> inputs = new List<AccountSearchByNameHandler.Input>();

        AccountSearchByNameHandler.Input input1 = new AccountSearchByNameHandler.Input();
        input1.accountName = 'Multi Test'; // Should find both
        inputs.add(input1);

        AccountSearchByNameHandler.Input input2 = new AccountSearchByNameHandler.Input();
        input2.accountName = 'NonExistent'; // Should find none
        inputs.add(input2);

        // Call the invocable method
        List<AccountSearchByNameHandler.Output> results = AccountSearchByNameHandler.searchAccounts(inputs);

        // Assertions
        System.assertEquals(2, results.size(), 'Expected two output responses for two inputs.');

        // Assertions for the first input
        AccountSearchByNameHandler.Output output1 = results[0];
        System.assertEquals(2, output1.matches.size(), 'Expected two matching accounts for first input.');
        System.assert(output1.richTextSummary.contains('Multi Test Account One'), 'Rich text summary for input 1 should contain Multi Test Account One.');

        // Assertions for the second input
        AccountSearchByNameHandler.Output output2 = results[1];
        System.assert(output2.matches.isEmpty(), 'Matching accounts list for input 2 should be empty.');
        System.assertEquals('<b>❌ No accounts found with name: "NonExistent".</b>', output2.richTextSummary, 'Rich text summary for input 2 should indicate no accounts found.');
    }
}