/*
    @Name: OrderController
    @Author: Gunagya Sharma

    @Description: Here in this OrderController Class, we will be performimg multiple types of operations 
    related to Order__c object like using collections (lists, sets, maps) and exception handling.

    @CreatedDate: 02/02/2025
    @LastUpdatedDate: 02/02/2025
*/



public with sharing class OrderController {

    // This method queries all Order records and group the total amount as per Account and 
    // updates the Total_Order_Amount field on related account.
    public static void orderAccountHandler() {
        try{
        // Map to store AccountId with its respective Total_Order_Amount__c field
        Map<Id, Decimal> accountIdToOrderMap = new Map<Id, Decimal>();
        
        // List to store account records that need to be updated
        List<Account> accountToBeUpdated = new List<Account>();

        // Account sObject created
        Account accountRecord = new Account ();
        
        // List to store the Total Order Amount per Account
        List<AggregateResult> ordersList = [SELECT Account__c, SUM(Total_Order_Amount__c) totalAmount 
                                            FROM Order__c 
                                            WHERE Name != null 
                                            GROUP BY Account__c];
        
        // Iterate over the ordersList per account to populate the accountIdToOrderMap
        for(AggregateResult result : ordersList){
            accountIdToOrderMap.put((Id)result.get('Account__c'), (Decimal)result.get('totalAmount'));            
        }
		        
        // Iterate over the 'accountIdToOrderMap' map 
        for(Id accountId : accountIdToOrderMap.keySet()){
            Decimal totalAmount = accountIdToOrderMap.get(accountId);
            accountRecord.Id = accountId;
            accountRecord.Total_Order_Amount__c = totalAmount;
            accountToBeUpdated.add(accountRecord);
        }
        
        if(!accountToBeUpdated.isEmpty()){
            update accountToBeUpdated;
            }
        }
        catch(Exception e){
        System.debug('Error occured -->' + e.getMessage());
        }
    }
}
