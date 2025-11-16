public with sharing class SOSLPractice {


        
/* Searching for Accounts using a specific name
   SOSL query to search for accounts that contain the word "United" in the Account Name. */

    public static void searchAccountByName() {
        // SOSL query to search for accounts containing the word 'United'
        List<List<SObject>> searchResults = [FIND 'United*' 
                                             IN NAME FIELDS 
                                             RETURNING Account(Id, Name)];

        // Displaying results:
        List<Account> accounts = (List<Account>) searchResults[0];
        for (Account accountRecord : accounts) {
            System.debug('Account Id: ' + accountRecord.Id + ', Account Name: ' + accountRecord.Name);
        }
    }



/* Searching for Contacts with a specific email domain
   SOSL query to search for Contacts whose email contains the domain "example.com". */

    public static void searchContactByEmailDomain() {
        // SOSL query to search for contacts with email domain 'example.com'
        List<List<SObject>> searchResults1 = [FIND '@example.com' 
                                              IN EMAIL FIELDS 
                                              RETURNING Contact(Id, Email)];

        // Displaying results:
        List<Contact> contacts = (List<Contact>) searchResults1[0];
        for (Contact contactRecord : contacts) {
            System.debug('Contact Id: ' + contactRecord.Id + ', Contact Email: ' + contactRecord.Email);
        }
    }



/* Searching for Opportunities with a specific stage
   SOSL query to search for Opportunities where the Stage Name is 'Closed Won'. */

    public static void searchOpportunityByStage() {
        // SOSL query to search for opportunities with Stage Name 'Closed Won'
        List<List<SObject>> searchResults2 = [FIND 'Closed Won' 
                                              IN ALL FIELDS 
                                              RETURNING Opportunity(Id, StageName)];

        // Displaying results:
        List<Opportunity> opportunities = (List<Opportunity>) searchResults2[0];
        for (Opportunity opportunityRecord : opportunities) {
            System.debug('Opportunity Id: ' + opportunityRecord.Id + ', Stage Name: ' + opportunityRecord.StageName);
        }
    }



/* Searching for Leads with a specific phone number pattern
   SOSL query to search for Leads whose phone number starts with '123'. */

    public static void searchLeadByPhone() {
        // SOSL query to search for leads with phone number starting with '123'
        List<List<SObject>> searchResults3 = [FIND '123*' 
                                              IN PHONE FIELDS 
                                              RETURNING Lead(Id, Name, Phone)];

        // Displaying results:
        List<Lead> leads = (List<Lead>) searchResults3[0];
        for (Lead leadRecord : leads) {
            System.debug('Lead Id: ' + leadRecord.Id + ', Lead Name: ' + leadRecord.Name + ', Phone: ' + leadRecord.Phone);
        }
    }



 /* Searching for multiple objects (Account, Contact, Opportunity) using a keyword
    SOSL query to search for the keyword 'Market' across multiple objects: Account, Contact, and Opportunity. */

    public static void searchAcrossMultipleObjects() {
        // SOSL query to search the keyword 'Market' across multiple objects
        List<List<SObject>> searchResults4 = [FIND 'Market*' 
                                              IN ALL FIELDS 
                                              RETURNING Account(Id, Name), Contact(Id, Name), Opportunity(Id, Name)];

        // Displaying results related to Account:
        List<Account> relatedAccounts = (List<Account>) searchResults4[0];
        for (Account relatedAccountRecord : relatedAccounts) {
            System.debug('Account Id: ' + relatedAccountRecord.Id + ', Account Name: ' + relatedAccountRecord.Name);
        }

        // Displaying results related to Contact:
        List<Contact> relatedContacts = (List<Contact>) searchResults4[1];
        for (Contact relatedContactRecord : relatedContacts) {
            System.debug('Contact Id: ' + relatedContactRecord.Id + ', Contact Name: ' + relatedContactRecord.Name);
        }

        // Displaying results related to Opportunity:
        List<Opportunity> relatedOpportunities = (List<Opportunity>) searchResults4[2];
        for (Opportunity relatedOpportunityRecord : relatedOpportunities) {
            System.debug('Opportunity Id: ' + relatedOpportunityRecord.Id + ', Opportunity Name: ' + relatedOpportunityRecord.Name);
        }
     }
}