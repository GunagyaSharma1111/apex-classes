public class EmployeeCTCSalarySlipController {
    public ApexPages.StandardController stdController {get; set;}
       
        //current employee record Id
         Id cTCId=apexpages.currentpage().getparameters().get('id');
       
        //Wrapper class instance
        public EmployeeCTCWrapper employeeCTCWrapper { get; set; }
       
        //Global variables
        public Decimal sumOfEarning=0;
         public Decimal sumOfDeduction=0;
    
        public EmployeeCTCSalarySlipController(ApexPages.StandardController controller){
            stdController = controller;
            fetchEmployeeCTC();
        }
       
        //Wrapper class to store information
         public class EmployeeCTCWrapper{
            public Employee__c emp {get; set;}
            public Employee_CTC__c empCTC {get; set;}
             public Decimal totalDeduction {get; set;}
             public Decimal totalService {get; set;}
             public Decimal totalAmount {get; set;}
           
           
        }
       
        //method to fetch employee ctc and employee details
        public void fetchEmployeeCTC(){
           
            //fetch employee ctc details
             Employee_CTC__c employeeCTC=[SELECT Id,Name,Employee_Name__c,HRA__c,Basic_Salary__c,Gross_Salary__c,Net_Amount__c,Gratuity__c,Total_Deduction__c,Employer_EPF__c,Employee_EPF__c,Internet_Allowance__c,
                                 Medical_Allowance__c,Professional_Tax__c,ESIC__c,Special_Allowance__c,Travel_Allowance__c FROM Employee_CTC__c WHERE Id=:cTCId];
             
              //fetch employee details
            Employee__c employee= [SELECT Id, Name,Email_Address__c,Primary_Contact_No__c,Gender__c,Address__c,Correspondence_Address__c,
            Work_Email__c,Total_Experience_In_years__c,Techmatrix_Experience_In_years__c,Department__c,Bank_Name__c,Bank_Account_Number__c,Bank_Branch_Name__c,IFSC_Code__c
            FROM Employee__c WHERE Id=:employeeCTC.Employee_Name__c];
    
               employeeCTCWrapper=new EmployeeCTCWrapper();
               //add employee and employee ctc to wrapper class
               employeeCTCWrapper.emp=employee;
               employeeCTCWrapper.empCTC=employeeCTC;
               
           
           
            //update global variables
               sumOfEarning+=employeeCTC.HRA__c!=NULL?employeeCTC.HRA__c:0;
                sumOfEarning+=employeeCTC.Medical_Allowance__c!=NULL?employeeCTC.Medical_Allowance__c:0;
                   sumOfEarning+=employeeCTC.Internet_Allowance__c!=NULL?employeeCTC.Internet_Allowance__c:0;
                   sumOfEarning+=employeeCTC.Basic_Salary__c!=NULL?employeeCTC.Basic_Salary__c:0;
                      sumOfEarning+=employeeCTC.Special_Allowance__c!=NULL?employeeCTC.Special_Allowance__c:0;
                               
                  sumOfDeduction+=employeeCTC.ESIC__c!=NULL?employeeCTC.ESIC__c:0;
                   sumOfDeduction+=employeeCTC.Professional_Tax__c!=NULL?employeeCTC.Professional_Tax__c:0;
                    sumOfDeduction+=employeeCTC.Employee_EPF__c!=NULL?employeeCTC.Employee_EPF__c:0;
                       
                   
                   
                   
              // employeeCTCWrapper.totalService=employeeCTC.HRA__c+employeeCTC.Medical_Allowance__c+employeeCTC.Travel_Allowance__c+employeeCTC.Internet_Allowance__c+employeeCTC.Special_Allowance__c+
                 //  employeeCTC.Basic_Salary__c;
                  employeeCTCWrapper.totalService=sumOfEarning;
                  employeeCTCWrapper.totalDeduction=sumOfDeduction;
             //  employeeCTCWrapper.totalDeduction=employeeCTC.ESIC__c+employeeCTC.Employee_EPF__c+employeeCTC.Professional_Tax__c;
                employeeCTCWrapper.totalAmount=sumOfEarning-sumOfDeduction;
             
                 
           
        }
       
         public PageReference downloadPdf() {
             PageReference resultPage;
              try {
     
                // Create the Visualforce page for PDF generation
                PageReference pageRef = Page.EmployeeCTCVFPage;  // Replace with your Visualforce page name
                pageRef.getParameters().put('id', cTCId);
               // Blob pdfBlob = pageRef.getContentAsPDF();
                // Set the filename for the PDF download
                String fileName = EmployeeCTCWrapper.emp.Name + '-CTC-Details.pdf';  // Customize file name
    
                // Set headers to force a PDF download
                ApexPages.currentPage().getHeaders().put('Content-Type', 'application/pdf');
                ApexPages.currentPage().getHeaders().put('Content-Disposition', 'attachment; filename="' + fileName + '"');
               
                // Return the page reference to render as PDF
                resultPage=pageRef;
             
               
             
            } catch (Exception e) {
                // Handle any exceptions and log them
                System.debug('Error generating PDF: ' + e.getMessage());
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'An error occurred while generating the PDF.'));
                resultPage=null;
            }
         
           
           return resultPage;
    
    }
    
       
    }