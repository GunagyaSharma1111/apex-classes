/*
    @Name: ContactsController
    @Author: Gunagya Sharma

    @Description: Here in this ContactsController Class, we will be performimg multiple types of operations 
    related to Contact object like using collections (lists, sets, maps) and exception handlings.

    @CreatedDate: 28/02/2025
    @LastUpdatedDate: 28/02/2025
*/



public with sharing class ContactsController {

    // This method takes a list of Contact records as input and checks for existing contacts based on Email.
    // If an email already exists, it skips creating a new record.
    // Otherwise, it inserts new Contact records with the given email addresses.
    public static void contactHandler(List<Contact> contactsList) {

        // Map to store existing Contact records with Email as the key
        Map<String, Contact> exisingContactsWithEmailMap = new Map<String, Contact>();

        // Map to store new Contact records with Email as the key
        Map<String, Contact> newContactsWithEmailMap = new Map<String, Contact>();

        // Set to store unique email addresses from the input contact list
        Set<String> setOfContactsWithEmail = new Set<String>();

        // List to store new Contact records to be inserted
        List<Contact> contactRecordsToBeUpdated = new List<Contact>();

        // Loop through the provided Contact list and collect emails in a Set to avoid duplicates
        for (Contact allContacts : contactsList) {
            if (allContacts.Email != null) {
                setOfContactsWithEmail.add(allContacts.Email);
            }
        }   
        
        // Query existing Contact records with emails found in the provided list
        for (Contact contactsWithEmail : [SELECT Id, Email 
                                          FROM Contact 
                                          WHERE Email IN :setOfContactsWithEmail]) {                                              
            exisingContactsWithEmailMap.put(contactsWithEmail.Email, contactsWithEmail);
        }
   
        // Loop through the provided Contact list again to check for new records
        for (Contact contactRecord : contactsList) {            
            // If the email does not exist in the existing contacts map, it's a new Contact
            if(!exisingContactsWithEmailMap.containsKey(contactRecord.Email)){
                newContactsWithEmailMap.put(contactRecord.Email, contactRecord);
                
                // Create a new Contact record with the given email
                Contact contact = new Contact(Email = contactRecord.Email);
                contactRecordsToBeUpdated.add(contact);
            }
        }        
        
        // If there are new Contact records to be inserted, perform DML operation
        if(!contactRecordsToBeUpdated.isEmpty()){
            insert contactRecordsToBeUpdated;
        }
    }  
    
    

    
    public static void updatePhones() {
        // Map to store existing Account records with AccountId as the key
        Map<Id, Contact> existingAccountsWithNameMap = new Map<Id, Contact>();
    
        // List to store existing Contact records to be updated
        List<Contact> existingContactsToBeUpdated = new List<Contact>();
    
        // List for fetching contact records based on account name
        List<Contact> contactsWithAccountName = [SELECT Id, Phone, AccountId
                                                 FROM Contact 
                                                 WHERE Account.Name != null
                                                 AND Phone != null];
    
        // Populate map of existing Account records with AccountId as the key
        for(Contact relatedContactRecord : contactsWithAccountName) {
            existingAccountsWithNameMap.put(relatedContactRecord.AccountId, relatedContactRecord);
        }
    
        try {
            for(Contact contactRecord2 : contactsWithAccountName) {
                // If Account Id is found, update contact phone
                if(existingAccountsWithNameMap.containsKey(contactRecord2.AccountId)) {
                    contactRecord2.Phone = '9876556476';
                    existingContactsToBeUpdated.add(contactRecord2);
                }
            }
    
            if(!existingContactsToBeUpdated.isEmpty()) {
                update existingContactsToBeUpdated;
            }
        } catch(Exception e) {
            System.debug('Exception occurred: ' + e.getMessage());
        }
    }
    
}
