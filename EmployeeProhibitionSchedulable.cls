/*
    @Name: EmployeeProhibitionScheduleable
    @Author: Gunagya Sharma

    @Description: Here in this EmployeeProhibitionScheduleable Class, we will be performimg multiple types of
    operations related to Employee object mainly like use of collections (lists, set, maps) and this class 
    basically sends an Employee Prohibition Confirmation email when the prohibition period completion date is
    today. It retrieves the employee's email, supervisor, manager, and HR email addresses while the supervisor,
    manager, and HR are added to the CC field.
    
    @CreatedDate: 17/03/2025
    @LastUpdatedDate: 17/03/2025    
*/



public with sharing class EmployeeProhibitionSchedulable implements Schedulable{

    /**
    * @description: Execute method to send an email to the employee if the prohibition period completion date is today
    * @return: void
    */
    public void execute(SchedulableContext context){
    try{    
        // List to store all active employees those Prohibition period is completing today
        List<Employee__c> listOfEmployees = [SELECT Id, Name, Email_Address__c,Confirmation_Date__c,
                                             Employee_Manager__r.Email_Address__c, Supervisor__r.Email_Address__c 
                                             FROM Employee__c 
                                             WHERE Confirmation_Date__c = today 
                                             AND Employee_Manager__c != null 
                                             AND Supervisor__c!=NULL
                                             AND Active__c = true];
        
        // Log and Return if the list is empty
        if(listOfEmployees.isEmpty()){
            System.debug('No Active Employees with Prohibition date today');
            return ;
        }

        // List to store the Email Ids of employee manager and supervisor
        List<String> emailId = new List<String>();
        
        // Query to fetch the Email Address of HR by their profile
        User hR = [SELECT Id, Name, Email 
                   FROM User 
                   WHERE Profile.Name = 'HR Director' 
                   AND IsActive = true LIMIT 1];
        String hrEmail = hR.Email;
        emailId.add(hrEmail);

        // Loop to store the Email Ids of Employee's Manager and Supervisor
        for(Employee__c employeeRecord: listOfEmployees){
            emailId.add(employeeRecord.Employee_Manager__r.Email_Address__c);
            emailId.add(employeeRecord.Supervisor__r.Email_Address__c);
        }
        
        // Query to get the email Template
        EmailTemplate emailTemplate = [SELECT Id, Subject, Body 
                                       FROM EmailTemplate 
                                       WHERE DeveloperName = 'Interview_Invitation'];
        
        // List to store the SingleEmailMessage instance
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        
        // Loop to add required information to the emails list
        for(Employee__c employeeRecord : listOfEmployees){
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new List<String>{employeeRecord.Email_Address__c});                                       
            email.setTemplateId(emailTemplate.Id);                                                       
            email.setSubject(emailTemplate.Subject);
            email.setPlainTextBody(emailTemplate.Body);                            
            email.setCcAddresses(emailId);
            email.setWhatId(employeeRecord.Id);                                      
            emails.add(email);
        }
        
        // Send email if emails is not empty 
        if(!emails.isEmpty()){
            Messaging.sendEmail(emails);
        }
    }catch(Exception e){
        System.debug('Error occured while sending email' + e.getMessage());
        }
    }
}

