public with sharing class EmployeeCTCController {

    // Declaring global variables
    public Id employeeRecord {get;set;}   // The Id of Employee record being passed
    public String basicSalary {get;set;}
    public String travelAllowance {get;set;}
    public String internetAllowance {get;set;}
    public String medicalAllowance {get;set;}
    public String specialAllowance {get;set;}
    public String hra {get;set;}
    public String professionalTax {get;set;}
    public Boolean epf {get;set;}
    public Boolean active {get;set;}
    
    // Constructor to initiaize the controller 
    public EmployeeCTCController(ApexPages.StandardController standardController) {
        this.employeeRecord = (Id)standardController.getId();
    }


    /**
    * @description: This is the method to map and save the Employee to it's Employee CTC record
    * @return: PageReference type or null
    */
    public PageReference saveEmployeeCTC() {
        try {
            // Create the Employee CTC record
            Employee_CTC__c employeeCTCRecord = new Employee_CTC__c();

            // Map the values from the Visualforce page to the Employee CTC record fields
            employeeCTCRecord.Employee_Name__c = employeeRecord; // Automatically link Employee
            employeeCTCRecord.Basic_Salary__c = Decimal.valueOf(basicSalary);
            employeeCTCRecord.Travel_Allowance__c = Decimal.valueOf(travelAllowance);
            employeeCTCRecord.Internet_Allowance__c = Decimal.valueOf(internetAllowance);
            employeeCTCRecord.Medical_Allowance__c = Decimal.valueOf(medicalAllowance);
            employeeCTCRecord.Special_Allowance__c = Decimal.valueOf(specialAllowance);
            employeeCTCRecord.HRA__c = Decimal.valueOf(hra);
            employeeCTCRecord.Professional_Tax__c = Decimal.valueOf(professionalTax);
            employeeCTCRecord.EPF__c = epf;
            employeeCTCRecord.Active__c = active;

            // Insert the Employee CTC record
            insert employeeCTCRecord;

            // Redirect back to the Employee record page after saving it
            PageReference employeePageRedirect = new PageReference('/' + employeeRecord);
            employeePageRedirect.setRedirect(true);
            return employeePageRedirect;

        } catch (Exception e) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,
                'Error occured while saving this Employee CTC record: ' + e.getMessage()));
            return null;
        }
    }


    /**
    * @description: This is the method to cancel the creation of record and redirect back to the Employee page
    without actually saving the record.
    * @return: PageReference type
    */
    public PageReference cancelEmployeeCTC() {

        // Redirect back to the Employee record page. Hence, doesn't save the record and cancels it.
        PageReference employeePageRedirect = new PageReference('/' + employeeRecord);
        employeePageRedirect.setRedirect(true);
        return employeePageRedirect;
}
}