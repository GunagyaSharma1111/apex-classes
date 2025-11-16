@isTest
private class Test_OpportunityPricebookHandler {
    
    static Id standardPriceBookId;
    static Id recordTypeId;

    @testSetup
    static void setupTestData() {
        // Step 1: Create a Price Book
        Pricebook2 standardPriceBook = TestDataFactory.createTestPriceBook(true);
        standardPriceBookId = standardPriceBook.Id;

        // Step 2: Create Products and Price Book Entries
        Product2 product1 = TestDataFactory.createProduct('Test Product 1');
        Product2 product2 = TestDataFactory.createProduct('Test Product 2');

        PricebookEntry pbe1 = TestDataFactory.createPriceBookEntry(product1, standardPriceBook, 100);
        PricebookEntry pbe2 = TestDataFactory.createPriceBookEntry(product2, standardPriceBook, 200);

        // Step 3: Create Record Type
        recordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Test Opp Record Type').getRecordTypeId();
    }

    @isTest
    static void testAssignProductsToOpportunities() {
        Test.startTest();

        // Step 4: Create an Opportunity
        Opportunity testOpp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Pricebook2Id = standardPriceBookId,
            RecordTypeId = recordTypeId
        );
        insert testOpp;

        // Step 5: Query Opportunity Line Items
        List<OpportunityLineItem> oppLineItems = [SELECT Id, PricebookEntryId FROM OpportunityLineItem WHERE OpportunityId = :testOpp.Id];

        // Assertions
        System.assertEquals(2, oppLineItems.size(), 'Two products should be assigned to the Opportunity.');

        Test.stopTest();
    }
}
