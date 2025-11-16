/*
    @Name: EmployeeSalarySchedulable
    @Author: Gunagya Sharma

    @Description: Here in this EmployeeSalarySchedulable Class, we will be performimg multiple types of
    operations related to Employee object mainly like use of collections (lists, set, maps) and this class 
    basically runs on the 5th of every month and emails users the previous month's salary data for every employee. 
    The salary data is attached as an Excel sheet, providing a report of employee salaries for the previous month.
    
    @CreatedDate: 17/03/2025
    @LastUpdatedDate: 17/03/2025
*/



public with sharing class EmployeeSalarySchedulable implements Schedulable {
    /**
    * @description: Execute method to send an email to the employee if the prohibition period completion date 
      is today, then send an email to the employee and keep the Employee Supervisor, Manager, and HR Email 
      Address in CC Address.
    * @return: void
    */
    public void execute(SchedulableContext context){
    try{    
        // Query to get all employee salary records which are created in this month
        List<Employee_Salary__c> listOfEmployeeSalaries = [SELECT Id, Employee_Name__c, HRA__c, Travel_Allowance__c,  
                                                           Medical_Allowance__c, Internet_Allowance__c, 
                                                           Professional_Tax__c, Employee_EPF__c, Employer_EPF__c  
                                                           FROM Employee_Salary__c 
                                                           WHERE CreatedDate = This_Month];
        
        // Crete a CSV file from employee Salary Records
        String excelRecords = 'Employee Name, HRA, Travel Allowance, Medical Allowance, Internet Allowance, Professional Tax, Employee EPF, Employer EPF\n';
        
        // Loop to create a csv file from employee Salary Records
        for (Employee_Salary__c salaryRecord : listOfEmployeeSalaries) {
            excelRecords += salaryRecord.Employee_Name__c + ',' +
                            salaryRecord.HRA__c + ',' +
                            salaryRecord.Travel_Allowance__c + ',' +
                            salaryRecord.Medical_Allowance__c + ',' +
                            salaryRecord.Internet_Allowance__c + ',' +
                            salaryRecord.Professional_Tax__c + ',' +
                            salaryRecord.Employee_EPF__c + ',' +
                            salaryRecord.Employer_EPF__c + '\n';
            }
        
        // Create an instance of Email Messaging File Attachment
        Messaging.EmailFileAttachment emailExcelFile = new Messaging.EmailFileAttachment();
        
        emailExcelFile.setFileName('Employee\'s Salary.xls');                                                  
        emailExcelFile.setBody(Blob.valueOf(excelRecords));                                                      
        emailExcelFile.setContentType('application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'); 
        
        // Create an instance of Single Email Message
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();  
        
        email.setToAddresses(new List<String>{UserInfo.getUserEmail()});   
        email.setSubject('Info Regarding Employee');                             
        email.setPlainTextBody('Creating an email for testing purposes');                                                                                        
        email.setFileAttachments(new List<Messaging.EmailFileAttachment>{emailExcelFile});                   
        
       // If email is not null, then send an email to the employee
        if(email!=NULL){
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
        }     
    }catch(Exception e){
        System.debug('An Error Occured while sending an Email Notification - ' + e.getMessage());
        }
    }
}

