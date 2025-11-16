public with sharing class OpportunityCaseReimbursementHandler {
    
    // Method to sum Opportunity amounts associated with particular Accounts
    public static void calculateTotalOpportunityAmount() {
        List<AggregateResult> listOfOpportunity = [
            SELECT AccountId, SUM(Amount) totalAmount 
            FROM Opportunity 
            GROUP BY AccountId
        ];
        // Looping through each account's result and debugging the summed amount
        for (AggregateResult eachAccount : listOfOpportunity) {
            System.debug('Account Id: ' + eachAccount.get('AccountId') + ' Total Amount: ' + eachAccount.get('totalAmount'));
        }
    }

    // Method to fetch the last two Cases, ordered by CreatedDate
    public static void fetchLastTwoCases() {
        List<Case> listOfCase = [
            SELECT Id, CreatedDate 
            FROM Case 
            ORDER BY CreatedDate DESC 
            LIMIT 2
        ];
        // Looping through the cases and debugging now
        for (Case eachCase : listOfCase) {
            System.debug(eachCase);
        }
    }

    // Method to fetch all Reimbursement records from the last month, ordered by CreatedDate
    public static void fetchLastMonthReimbursements() {
        List<Reimbursement__c> listOfReimbursement = [
            SELECT Id 
            FROM Reimbursement__c 
            WHERE CreatedDate = LAST_N_MONTHS:1 
            ORDER BY CreatedDate DESC
        ];
        // Looping through and debugging the reimbursement records now
        for (Reimbursement__c eachReimbursement : listOfReimbursement) {
            System.debug(eachReimbursement);
        }
    }
}
