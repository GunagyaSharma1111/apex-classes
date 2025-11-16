public with sharing class ActiveContactsOpportunitiesAndCases{
    public static void fetchRecords(){        
        // Query to fetch Contacts related to Active Accounts in the List
        List<Contact> contactsList = [SELECT Id, FirstName, LastName, AccountId 
                                      FROM Contact 
                                      WHERE Account.Active__c = 'Active'];        
        // Query to fetch Opportunities where Stage is 'Closed Won' in the List
        List<Opportunity> opportunitiesList = [SELECT Id, Name, StageName, AccountId 
                                               FROM Opportunity 
                                               WHERE StageName = 'Closed Won'];        
        // Query to fetch Cases where Priority is 'High' and Status is 'Open' in the List
        List<Case> casesList = [SELECT Id, CaseNumber, Priority, Status, AccountId 
                                FROM Case 
                                WHERE Priority = 'High' AND Status = 'Open'];         
        // Debugging each individual record in these lists now
        for(Contact contact : contactsList) {
            System.debug(contact);
        }
        for(Opportunity opportunity : opportunitiesList) {
            System.debug(opportunity);
        }
        for(Case caseRecord : casesList) {
            System.debug(caseRecord);
        }
    }
}
