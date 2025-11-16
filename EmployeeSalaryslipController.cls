/*
    @Name: EmployeeSalaryslipController
    @Author: Gunagya Sharma

    @Description: Here in this EmployeeSalaryslipController Class, we basically make this controller class to
    be called by a VFPage to sendSalaryslip the salaryslip to the particular relatedEmployee on their employeeEmail address
    in the form of PDF.

    @CreatedDate: 20/03/2025
    @LastUpdatedDate: 20/03/2025
*/



public with sharing class EmployeeSalaryslipController {
    
    // Declaring global variables
    public Employee_Salary__c salaryDetails;
    public Id currentSalaryId {get;set;} 
    public EmployeeSalaryWrapper employeeSalaryWrapper {get;set;}
    public String employeeEmail;
    public Id salaryId;

    // Constructor to initiaize the controller 
    public EmployeeSalaryslipController(ApexPages.StandardController standardController) {
        this.salaryDetails = (Employee_Salary__c)standardController.getRecord();
        salaryId = standardController.getId();
        fetchEmployeeSalaryData();	
    }
    
    // This is the Employee Salary Wrapper class
    public class EmployeeSalaryWrapper {
        public Employee__c employeeRecord {get;set;}
        public Employee_Salary__c employeeSalaryRecord {get;set;}
        public Decimal amount {get;set;}
        public Decimal employeeTotalDeduction {get;set;}
        public Decimal employeeTotalEarnings {get;set;}
    }

    /**
    * @description: This method fetches the employee's salary details an the details of it's related 
      employee as well.
    * @return: void
    */
    public void fetchEmployeeSalaryData(){
        if (currentSalaryId == null) {
            currentSalaryId = ApexPages.currentPage().getParameters().get('id');
        }
        
        // Query to fetch the Employee_Salary__c record for a particular employee
        Employee_Salary__c employeeSalaryDetails = [SELECT Id, Employee_Name__c, Employee_EPF__c, Employer_EPF__c,
                                                    ESIC__c, HRA__c, Basic_Salary__c, Travel_Allowance__c, 
                                                    Internet_Allowance__c, Medical_Allowance__c, Special_Allowance__c, 
                                                    Professional_Tax__c, Month__r.Name
                                                    FROM Employee_Salary__c WHERE Id = :salaryDetails.Id];
       
        // Then querying the related employee details
        Employee__c relatedEmployee = [SELECT Id , Name, Email_Address__c, Address__c, Primary_Contact_No__c,
                                       Department__c, Designation__c, Pan_Card_Number__c, Bank_Account_Number__c,
                                       Bank_Name__c, Bank_Branch_Name__c, IFSC_Code__c, UAN_Number__c
                                       FROM Employee__c WHERE Id = :employeeSalaryDetails.Employee_Name__c];
        
        employeeSalaryWrapper = new EmployeeSalaryWrapper();
        employeeEmail = relatedEmployee.Email_Address__c;

        // Calculating total employee's earnings
        employeeSalaryWrapper.employeeTotalEarnings = employeeSalaryDetails.Basic_Salary__c + 
                employeeSalaryDetails.Travel_Allowance__c + employeeSalaryDetails.Internet_Allowance__c + 
                employeeSalaryDetails.Medical_Allowance__c + employeeSalaryDetails.Special_Allowance__c + 
                employeeSalaryDetails.HRA__c;

        // Calculating total salary deduction        
        employeeSalaryWrapper.employeeTotalDeduction = employeeSalaryDetails.Professional_Tax__c + 
                employeeSalaryDetails.Employee_EPF__c + employeeSalaryDetails.ESIC__c;

        // Finalizing net amount
        employeeSalaryWrapper.amount = employeeSalaryWrapper.employeeTotalEarnings - employeeSalaryWrapper.employeeTotalDeduction;
        employeeSalaryWrapper.employeeSalaryRecord = employeeSalaryDetails;
        employeeSalaryWrapper.employeeRecord = relatedEmployee;
    }
    
    /**
    * @description: Checks if employees have more than 5 unused leaves; if so, only 5 are carried forward.
    * @return: void
    */
    public void sendSalaryslip(){

        // Create PDF of the Salaryslip which is to be sent via email to that particular employee
        PageReference pdfReport = Page.PDFVIsualForcePage;
        pdfReport.getParameters().put('id', (Id)salaryId);
        Blob pdfFile = pdfReport.getContentAsPDF();
        
        // Create email to send the Salaryslip to the particular employee's email address
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[]{employeeEmail});
        mail.setSubject('Your Salaryslip');
        mail.setHtmlBody('These are the details of your Salaryslip');
        
        // Attach PDF to email and send Salaryslip to the particular employee's email address
        Messaging.EmailFileAttachment fileAttachment = new Messaging.EmailFileAttachment();
        fileAttachment.setFileName('Employee Salary Slip' + '.pdf');
        fileAttachment.setContentType('application/pdf');
        fileAttachment.setInline(false);
        fileAttachment.setBody(pdfFile);
        mail.setFileAttachments(new Messaging.EmailFileAttachment[]{fileAttachment});
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
        
        // Apex Pages standard Success information message
        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO,'Email sent successfully with a PDF file attached'));
    }

    /**
    * @description: Checks if employees have more than 5 unused leaves; if so, only 5 are carried forward.
    * @return: void
    */
    public PageReference downloadSalaryslip() {
    
        // Generate the PDF for employee Salaryslip
        PageReference employeeSalaryslip = Page.PDFVIsualForcePage;
        employeeSalaryslip.getParameters().put('id', salaryId);
       
       // Putting up the Download PDF Functionality with appropriate file name
        employeeSalaryslip.getHeaders().put('Content-Disposition', 'attachment; filename = "Employee_Salaryslip_' +
                employeeSalaryWrapper.employeeSalaryRecord.Month__r.Name + '.pdf"');
        employeeSalaryslip.getHeaders().put('Content-Type', 'application/pdf');
        
        // return employeeSalaryslip as PageReference type
        return employeeSalaryslip;       
    }
}
