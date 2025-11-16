/*
    @Name: ProductHandler
    @Author: Gunagya Sharma

    @Description: Here in this ProductHandler Class, we will be performimg multiple types of operations 
    related to Product object like using collections (lists, sets, maps) and exception handling.

    @CreatedDate: 27/02/2025
    @LastUpdatedDate: 28/02/2025
*/


public with sharing class ProductHandler {


     // This is a method to find Product Name, Id and Status according to the search parameter Product_Name
     public static void productController(String Product_Name){
    
        // List to store all active products
        List <Product2> activeProductList = [SELECT Id, Name, IsActive From Product2 
                                             WHERE IsActive = True];
        
        //Flag varialbe to check if product was found or not
        Boolean productIsFound = false;
        
       // Iterate over the list of active products       
        for(Product2 productRecord : activeProductList){
            
            // Match the searched product name with all active products in activeProductList list
            if(Product_Name == productRecord.Name){                
                System.debug('Product Id: ' + productRecord.Id);
                System.debug('Product Name: ' + productRecord.Name);
                System.debug('IsActive: ' + productRecord.IsActive);
                productIsFound = True;                
            }
        }
        
        // Checking if the product was found or not
        if(productIsFound == False){
            System.debug('Product was not found');
        }  
    }




    //This method throws an exception when the given Product ID is not found
    public static void productExceptionHandler(Id productId) {
        try {
            //Query the Product record based on the given Product ID
            List<Product2> productList = [SELECT Id, Name 
                                          FROM Product2 
                                          WHERE Id = :productId];

           // Iterate through the retrieved products (should be at most one due to ID filtering)
            for(Product2 productRecord : productList){
                System.debug('Product found: ' + productRecord);
            }
        }
        catch (Exception e) {
            // Log an error message if an exception occurs
            System.debug('Exception Occured: ' + e.getMessage());
        }
    }




    // This method Fetch all Product records and update prices for products that have a discount applied.
    public static void productPriceHandler(Id productId) {
    try{
        // List to store all the products
        List<Product2> productLists = [SELECT Id, Name, Price__c, Discounted_Price__c 
                                       FROM Product2 
                                       WHERE IsActive = True 
                                       AND Price__c != NULL];
        
        // List to store products that needs to be updated
        List<Product2> productsToBeUpdated = new List<Product2>();
     
         // Loop to iterate through all the retrieved products  
        for(Product2 productRecord : productLists){
         productRecord.Discounted_Price__c = productRecord.Price__c - ((productRecord.Discounted_Price__c)/100*productRecord.Price__c);
         productsToBeUpdated.add(productRecord);
     }
     
     // Check if productsToBeUpdated list is empty or not
     if(!productsToBeUpdated.isEmpty()){         
         update productsToBeUpdated;
     }
    }
    catch(Exception e){
         // Log an error message if an exception occurs
         System.debug('Exception Occured: ' + e.getMessage());
        }   
    }
}