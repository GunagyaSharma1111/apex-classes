/*
    @Name: TestDataFactory
    @Author: Gunagya Sharma

    @Description: TestDataFactory class offers multiple methods for creating test records of various Salesforce
                  standard objects such as Accounts, Contacts, Opportunities, Leads, Cases, Orders, 
                  Contracts, Assets, PriceBooks, PriceBookEntries, Products, Tasks, etc.
                  We are also handling the methods for creating the test records of some custom objects
                  such as Practice_Head__c, Employee__c, Leave__c, Reimbursement__c, Leave_Balance__c, 
                  Time_Entry__c, Time_Sheet__c, Project__c, Project_Resource__c, Employee_CTC__c, 
                  Employee_Salary__c, Monthly_Salary__c, Public_Holiday__c and Policies_Guidelines__c

    @CreatedDate: 04/03/2025
    @LastUpdatedDate: 04/03/2025
*/


@isTest
public with sharing class TestDataFactory {

    /**
    * @description: This method creates and returns a test Account record.
    * @return: The created Account record.
    */
    public static Account createTestAccount(String name, String phone, String isActive) {
        Account account = new Account(
            Name = name,
            Phone = phone,
            Active__c = isActive
        );
        return account;
    }


    /**
    * @description: This method creates and returns a test Contact record.
    * @return: The created Contact record.
    */
    public static Contact createTestContact(Id accountId, String firstName, String lastName, String phone, String email) {
        Contact contact = new Contact(
            AccountId = accountId,
            FirstName = firstName,
            LastName = lastName,
            Phone = phone,
            Email = email
        );
        return contact;
    }


    /**
    * @description: This method creates and returns a test Opportunity record.
    * @return: The created Opportunity record.
    */
    public static Opportunity createTestOpportunity(Id accountId, String name, String stageName, Date closeDate, Decimal amount) {
        Opportunity opportunity = new Opportunity(
            AccountId = accountId,
            Name = name,
            StageName = stageName,
            //Discount__c = discount,
            CloseDate = closeDate,
            Amount = amount
        );
        return opportunity;
    }


    /**
    * @description: This method creates and returns a test Lead record.
    * @return: The created Lead record.
    */
    public static Lead createTestLead(String firstName, String lastName, String status, String company) {
        Lead lead = new Lead(
            FirstName = firstName,
            LastName = lastName,
            Status = status,
            Company = company
        );
        return lead;
    }

    
    /**
    * @description: This method creates and returns a test Case record.
    * @return: The created Case record.
    */
    public static Case createTestCase(Id accountId, String status, String origin) {
        Case caseRecord = new Case(
            AccountId = accountId,
            //Subject = subject,
            Status = status,
            Origin = origin
            //Priority = priority
        );
        return caseRecord;
    }


    /**
    * @description: This method creates and returns a test Event record.
    * @return: The created Event record.
    */
    public static Event createTestEvent(Id assignedTo, Date startDate, Date endDate, Id accountId) {
        Event eventRecord = new Event(
            OwnerId = assignedTo,
            StartDateTime = startDate,
            EndDateTime = endDate,	
            WhatId = accountId
        );
        return eventRecord;
    }

    
    /**
    * @description: This method creates and returns a test Order record.
    * @return: The created Order record.
    */
    public static Order createTestOrder(Id accountId, String name, String status) {
        Order order = new Order(
            AccountId = accountId,
            Name = name,
            Status = status
        );
        return order;
    }

    
    /**
    * @description: This method creates and returns a test Contract record.
    * @return: The created Contract record.
    */
    public static Contract createTestContract(Id accountId, Date startDate, String status, Integer contractTerm) {
        Contract contract = new Contract(
            AccountId = accountId,
            StartDate = startDate,
            Status = status,
            ContractTerm = contractTerm
        );
        return contract;
    }

   
    /**
    * @description: This method creates and returns a test Asset record.
    * @return: The created Asset record.
    */
    public static Asset createTestAsset(Id accountId, String name, String status) {
        Asset asset = new Asset(
            AccountId = accountId, 
            Name = name,
            Status = status
        );
        return asset;
    }

    
    /**
    * @description: This method creates and returns a test Pricebook record.
    * @return: The created Pricebook record.
    */
    public static Pricebook2 createTestPricebook(String name, Boolean isActive) {
        Pricebook2 pricebook = new Pricebook2(
            Name = name,
            IsActive = isActive
        );
        return pricebook;
    }

    
    /**
    * @description: This method creates and returns a test PricebookEnrty record.
    * @return: The created PricebookEntry record.
    */
    public static PricebookEntry createTestPricebookEntry(Id pricebookId, Id productId, Decimal unitPrice, Boolean isActive) {
        PricebookEntry pricebookEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = productId,
            UnitPrice = unitPrice,
            IsActive = isActive
        );
        return pricebookEntry;
    }

    
    /**
    * @description: This method creates and returns a test Product record.
    * @return: The created Product record.
    */
    public static Product2 createTestProduct(String name, Boolean isActive) {
        Product2 product = new Product2(
            Name = name,
            IsActive = isActive
        );
        return product;
    }


    /**
    * @description: This method creates and returns a test Task record.
    * @return: The created Task record.
    */
    public static Task createTestTask(Id assignedTo, String subject, String priority, String status, Id accountId) {
        Task task = new Task(
            OwnerId = assignedTo,
            Subject = subject,
            Priority = priority,
            Status = status,
            WhatId = accountId
            //ActivityDate = activityDate
        );
        return task;
    }


    /**
    * @description: This method creates and returns a test Employee record.
    * @return: The created Employee record.
    */
    public static Employee__c createTestEmployee(String employeeName, Date dateOfBirth, Date joiningDate, String emailAddress, String status) 
                                                 /*String address, String primaryContactNo, String department,
                                                 String currentLocation, String workMode,  
                                                 Integer totalExperienceInYears, String aadharNumber, String panCardNumber,
            	                                 )*/ {
        Employee__c employee = new Employee__c(
                    Name = employeeName,  
                    Date_Of_Birth__c = dateOfBirth,
                    Joining_Date__c = joiningDate, 
                    Email_Address__c = emailAddress,
                    Status__c = status
                    /*Address__c = address,
                    Primary_Contact_No__c = primaryContactNo,
                    Department__c = department,
                    Current_Location__c = currentLocation, 
                    Work_Mode__c = workMode,  
                    Total_Experience_In_years__c = totalExperienceInYears,   
                    Aadhar_Number__c = aadharNumber, 
                    Pan_Card_Number__c = panCardNumber*/
                );
                return employee;
	}
    

/**
 * @description: This method creates and returns a test Employee Salary record.
 * @return: The created Employee Salary record.
 */
public static Employee_Salary__c createTestEmployeeSalary(Id employeeId, Decimal hra, Decimal travelAllowance, Decimal medicalAllowance, 
                                                          Decimal internetAllowance, Decimal professionalTax, Decimal employeeEPF, Decimal employerEPF) {
    Employee_Salary__c salary = new Employee_Salary__c(
        Employee_Name__c = employeeId,
        HRA__c = hra,
        Travel_Allowance__c = travelAllowance,
        Medical_Allowance__c = medicalAllowance,
        Internet_Allowance__c = internetAllowance,
        Professional_Tax__c = professionalTax,
        Employee_EPF__c = employeeEPF,
        Employer_EPF__c = employerEPF
    );
    return salary;
}


/**
    * @description: This method creates and returns a test Employee CTC record.
    * @return: The created Employee CTC record.
    */
    public static Employee_CTC__c createTestEmployeeCTC(Id employeeId, Decimal basicSalary, Decimal hra, Decimal specialAllowance,
                                                        Decimal travelAllowance, Decimal medicalAllowance, Decimal internetAllowance, 
                                                        Decimal professionalTax) {
        Employee_CTC__c employeeCTC = new Employee_CTC__c(
            Employee_Name__c = employeeId,
            Basic_Salary__c = basicSalary,
            HRA__c = hra,
            Special_Allowance__c = specialAllowance,
            Travel_Allowance__c = travelAllowance,
            Medical_Allowance__c = medicalAllowance,
            Internet_Allowance__c = internetAllowance,
            Professional_Tax__c = professionalTax,
            Active__c = TRUE
        );
        return employeeCTC;
    }


    /**
    * @description: This method creates and returns a test Monthly Salary record.
    * @return: The created Monthly Salary record.
    */
    public static Monthly_Salary__c createTestMonthlySalary(String name) {
        Monthly_Salary__c monthlySalary = new Monthly_Salary__c(
            Name = name
        );
        return monthlySalary;
    }


    
    /**
    * @description: This method creates and returns a test Time Entry record.
    * @return: The created Time Entry record.
    */
    public static Time_Entry__c createTestTimeEntry(Date inTime, Date outTime) {
        Time_Entry__c timeEntry = new Time_Entry__c(
        In_Time__c = inTime,  
        Out_Time__c = outTime 
        );
        return timeEntry;
        }

    
    /**
    * @description: This method creates and returns a test Time Entry record.
    * @return: The created Time Entry record.
    */
    public static Public_Holiday__c createTestPublicHoliday(String nameOfHoliday,  Date dateOfHoliday) {
        Public_Holiday__c holiday = new Public_Holiday__c(
        Name = nameOfHoliday,  
        Date__c = dateOfHoliday   
        );  
        return holiday;
        }
            
       
    /**
    * @description: This method creates and returns a test Leave record.
    * @return: The created Leave record.
    */
    public static Leave__c createTestLeave(Id employeeId, String leaveType, String leaveStatus, Date startDate, Date endDate) {
        Leave__c leave = new Leave__c(
        Employee__c = employeeId,     
        Leave_Type__c = leaveType,         
        Leave_Status__c = leaveStatus,     
        Start_Date__c = startDate,         
        End_Date__c = endDate              
        );
        return leave;
    }


    public static Leave_Balance__c createTestLeaveBalance(Id employeeId, Decimal leaveBalance){
        Leave_Balance__c leaveBalanceTest = new Leave_Balance__c(
            Employee__c = employeeId,
            Leave_Balance__c = leaveBalance
        );
        return leaveBalanceTest;
    }


    /**
    * @description: This method creates and returns a test Policies and Guidelines record.
    * @return: The created Policies and Guidelines record.
    */
    public static Policies_Guidelines__c createTestPoliciesGuidelines(String policyName, String policyType, String status, Integer versionNumber) {
        Policies_Guidelines__c policy = new Policies_Guidelines__c(
        Name = policyName,
        Policy_Type__c = policyType,
        Status__c = status,
        Version_Number__c = versionNumber
        );
        return policy;
    }

    
    /**
    * @description: This method creates and returns a test Candidate Application record.
    * @return: The created Candidate_Application__c record.
    */
    public static Candidate_Application__c createTestCandidateApplication(String candidateName, String email) {
        Candidate_Application__c candidate = new Candidate_Application__c(
            Name = candidateName,
            Email__c = email        
        );
        return candidate;
    }


    /**
    * @description: This method creates and returns a test Interview record.
    * @return: The created Interview__c record.
    */
    public static Interview__c createTestInterview(Id candidateId, Date interviewDate, String interviewStatus) {
        Interview__c interview = new Interview__c(
            Candidate__c = candidateId,
            Interview_Date__c = interviewDate,
            Interview_Status__c = interviewStatus
        );
        return interview;
    }


    // Create EmailTemplate data 
    public static EmailTemplate createTestEmailTemplate(String developerName, String name, String subject, String body) {
        EmailTemplate emailTemplate = new EmailTemplate(
            DeveloperName = developerName,
            Name = name,
            Subject = subject,
            Body = body
        );
        return emailTemplate;
    }
    
}
