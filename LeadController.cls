/*
    @Name: LeadController
    @Author: Gunagya Sharma

    @Description: Here in this LeadController Class, we will be performimg multiple types of operations 
    related to Lead object like use of collections (lists, set, maps).

    @CreatedDate: 27/02/2025
    @LastUpdatedDate: 28/02/2025
*/



public with sharing class LeadController {

    // This method checks duplicate Leads based on Email and update their status or delete them
    public static void leadHandler(){
    
        // Store email addresses from Contacts in set
        Set<String> contactEmailsSet = new Set<String>();

        // List to store the Leads that need to be deleted
        List<Lead> listOfDeletedLeads = new List<Lead>();
        
        // List to store the Leads that need to be updated
        List<Lead> listOfUpdatedLeads = new List<Lead>();
        
        // List to store all Leads with Status 'Open Not Contacted'
        List<Lead> leadEmailsList = [SELECT Id, Email 
                                     FROM Lead 
                                     WHERE Status != null
                                     AND Status = 'Open Not Contacted'];
        
        // List to retrieve all the Contact records
        List<Contact> contactEmailsList = [SELECT Id, Email 
                                           FROM Contact 
                                           WHERE Email != null];
        
        // Iterate over the emails of all the contacts
        for(Contact contactRecord : contactEmailsList) {
            contactEmailsSet.add(contactRecord.Email);
        }
    
        // Iterate over the list of Leads
        for(Lead leadRecord : leadEmailsList) {
            // Check if Lead email exists in the set of contact emails
            if(contactEmailsSet.contains(leadRecord.Email)) {
                listOfDeletedLeads.add(leadRecord);
            } 
            else {
                // update the Lead status to 'Qualified'
                leadRecord.Status = 'Qualified';
                listOfUpdatedLeads.add(leadRecord);
            }
        }
        
        // Delete the duplicate Leads
        if(!listOfDeletedLeads.isEmpty()) {
            delete listOfDeletedLeads;
        }
        
        // Update the Leads status
        if(!listOfUpdatedLeads.isEmpty()) {
            update listOfUpdatedLeads;
        }
    }
}