/*
    @Name: EmployeeSchedulable
    @Author: Gunagya Sharma

    @Description: Here in this EmployeeSchedulable Class, we will be performimg multiple types of operations 
    related to Employee object mainly like use of collections (lists, set, maps) and basically it sends birthday 
    and work anniversary email wishes to employees. It retrieves CC email addresses from a Custom Metadata 
    type, splits them if stored as a comma-separated list, and uses an Organization-Wide Email Address for the 
    "FROM" field to send the emailRecords.
    
    @CreatedDate: 17/03/2025
    @LastUpdatedDate: 17/03/2025
*/



public with sharing class EmployeeSchedulable implements Schedulable {
    
    /**
    * @description: Execute method to send an email to the employee if today is their Birthday or Work Anniversary
    * @return: void
    */
    public void execute(SchedulableContext context){
    try{        
        // List to store all active Employees whose date of birth or joining date is of today
        List<Employee__c> listOfEmployees = [SELECT Id, Name, Email_Address__c, Date_of_Birth__c, Joining_Date__c 
                                             FROM Employee__c WHERE Active__c = TRUE 
                                             AND ((CALENDAR_MONTH(Date_of_Birth__c) = :Date.today().MONTH() 
                                             AND DAY_IN_MONTH(Date_of_Birth__c) = :Date.today().DAY()) 
                                             OR (CALENDAR_MONTH(Joining_Date__c) = :Date.today().MONTH() 
                                             AND DAY_IN_MONTH(Joining_Date__c) = :Date.today().DAY()))                                                
                                             ];
            
        // List to store email messaging instance
        List<Messaging.SingleEmailMessage> emailRecords = new List<Messaging.SingleEmailMessage>();
            
        // Query to get the Email Address from OrgWideEmailAddress
        OrgWideEmailAddress orgWideEmail = [SELECT Id, Address 
                                            FROM OrgWideEmailAddress 
                                            WHERE DisplayName = 'Gunagya'];

        // Query to get CC_Address from our Custom Metadata
        Email_Template_Settings__mdt cC_Address = [SELECT Email__c 
                                                   FROM Email_Template_Settings__mdt];
            
        // Query to get the Birthday Email template
        EmailTemplate birthdayEmailTemplate = [SELECT Id, Subject, Body 
                                               FROM EmailTemplate 
                                               WHERE DeveloperName = 'Birthday_Email_Template'];
            
        // Query to get the Work Anniversary Email template
        EmailTemplate workAnniversaryEmailTemplate = [SELECT Id, Subject, Body 
                                                      FROM EmailTemplate 
                                                      WHERE DeveloperName = 'Work_Anniversary_Email_Template'];
            
        // Loop to iterate over Employees and add the necessary data to the emailRecords list
        for(Employee__c employeeRecord: listOfEmployees){
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            EmailTemplate emailTemplateID;

            if (employeeRecord.Date_of_Birth__c.month() == Date.today().month() && employeeRecord.Date_of_Birth__c.day() == Date.today().day()) {
                emailTemplateID = birthdayEmailTemplate;
               } else if (employeeRecord.Joining_Date__c.month() == Date.today().month() && employeeRecord.Joining_Date__c.day() == Date.today().day()) {
                emailTemplateID = workAnniversaryEmailTemplate;
            }
                
            email.setToAddresses(new List<String>{employeeRecord.Email_Address__c});                                          
            email.setOrgWideEmailAddressId(orgWideEmail.Id);
            email.setWhatId(employeeRecord.Id);  
            // Using renderStoredEmailTemplate with templateId, WhoId and WhatId to render the email template
            Messaging.SingleEmailMessage renderResult =  Messaging.renderStoredEmailTemplate(emailTemplateID.Id, UserInfo.getUserId(), employeeRecord.Id);
            email.setSubject(emailTemplateID.Subject); 
            email.setPlainTextBody(renderResult.getPlainTextBody());                                                                       
            email.setCcAddresses(cC_Address.Email__c.split(','));                      
            emailRecords.add(email);                                                               
        }
            
        // Sending Email message if it is not empty 
        if(!emailRecords.isEmpty()){
            Messaging.sendEmail(emailRecords);
        }        
    }catch(Exception e){
        System.debug('Error occured while sending Birthday and Work Anniversary email alerts - ' + e.getMessage());
        }
    }
}