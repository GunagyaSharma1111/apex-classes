/*
    @Name: EmployeeLeaveSchedulable
    @Author: Gunagya Sharma

    @Description: Here in this EmployeeLeaveSchedulable Class, we will be performimg multiple types of
    operations related to Employee object mainly like use of collections (lists, set, maps) and this class 
    basically assigns 5 leaves to employees on the 1st of every quarter and updates their leave balance records. 
    At the end of the year (31st December), it checks if employees have more than 5 unused leaves; if so, only
    5 are carried forward. If fewer than 5 leaves remain, the available balance is carried forward to the next 
    year's leave balance.
    
    @CreatedDate: 17/03/2025
    @LastUpdatedDate: 17/03/2025
*/



public with sharing class EmployeeLeaveSchedulable implements Schedulable {

        /**
        * @description: Checks if employees have more than 5 unused leaves; if so, only 5 are carried forward.
        * @return: void
        */
        public void execute(SchedulableContext context) {
        try{    
            // Get today's date
            Date today = Date.today();

            // Query to fetch all employee leave balance records
            List<Leave_Balance__c> leaveBalances = [SELECT Id, Leave_Balance__c 
                                                    FROM Leave_Balance__c
                                                    WHERE Leave_Balance__c.Employee__r.Status__c = 'Active'];
            
            // Assigning 5 leaves to employees on the 1st of every quarter
            // 1(January), 4(April), 7(July), 10(October) are the quarter months and we are taking the 1st day
            // of these months
            if ((today.month() == 1 || today.month() == 4 || today.month() == 7 || today.month() == 10) && today.day() == 1) {
                
                // Loop to Assign 5 leaves to each employee now
                for (Leave_Balance__c leaveBalance : leaveBalances) {  
                    leaveBalance.Leave_Balance__c += 5; 
                }
                
                // Update their leave balances now
                update leaveBalances;
            }
    
            // Carry forward leave balance at the end of the year (31st December)
            if (today.month() == 12 && today.day() == 31) {
                
                // Loop through each employee's leave balance
                for (Leave_Balance__c leaveBalance : leaveBalances) {
                    Decimal currentLeaveBalance = leaveBalance.Leave_Balance__c;
                    
                    // If more than 5 leaves are available, carry forward 5 leaves
                    if (currentLeaveBalance > 5) {
                        leaveBalance.Leave_Balance__c = 5;
                    } else {
                        // If less than 5, carry forward the available leave balance
                        leaveBalance.Leave_Balance__c = currentLeaveBalance;
                    }
                }
                
                // Update the leave balances for carry forward
                update leaveBalances;
            }
        }catch(Exception e){
            System.debug('Error: ' + e.getMessage());
        }
    }
}