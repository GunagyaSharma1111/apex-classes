public class OpportunityPricebookHandler {

    public static void setPricebookForOpportunities(List<Opportunity> oppList) {
        if (oppList.isEmpty()) return;

        // Fetch Record Type Ids
        Map<String, Id> oppRecordTypeMap = new Map<String, Id>();
        for (RecordType rt : [SELECT Id, DeveloperName FROM RecordType WHERE SObjectType = 'Opportunity']) {
            oppRecordTypeMap.put(rt.DeveloperName, rt.Id);
        }

        // Fetch Active Pricebooks
        Map<String, Id> pricebookMap = new Map<String, Id>();
        for (Pricebook2 pb : [SELECT Id, Name FROM Pricebook2 WHERE IsActive = true]) {
            pricebookMap.put(pb.Name, pb.Id);
        }

        // Assign Pricebook based on Record Type
        for (Opportunity opp : oppList) {
            if (opp.Pricebook2Id == null) {
                opp.Pricebook2Id = pricebookMap.get(opp.RecordTypeId == oppRecordTypeMap.get('Retail') ? 'Retail' : 'Wholesale');
            }
        }
    }

    public static void opportunityLineItemHandler(List<Opportunity> oppList) {
        if (oppList.isEmpty()) return;

        Set<Id> oppIds = new Set<Id>();
        Map<Id, Id> oppToPricebookMap = new Map<Id, Id>();

        for (Opportunity opp : oppList) {
            oppIds.add(opp.Id);
            oppToPricebookMap.put(opp.Id, opp.Pricebook2Id);
        }

        // Query all existing Opportunity Line Items in one go (No Query in Loop!)
        Map<Id, Set<Id>> existingOLIsMap = new Map<Id, Set<Id>>();
        List<OpportunityLineItem> oliList = [SELECT OpportunityId, PricebookEntryId FROM OpportunityLineItem WHERE OpportunityId IN :oppIds];

        for (OpportunityLineItem oli : oliList) {
            if (!existingOLIsMap.containsKey(oli.OpportunityId)) {
                existingOLIsMap.put(oli.OpportunityId, new Set<Id>());
            }
            existingOLIsMap.get(oli.OpportunityId).add(oli.PricebookEntryId);
        }

        // Query Pricebook Entries in one go (No Query in Loop!)
        Map<Id, List<PricebookEntry>> pricebookEntryMap = new Map<Id, List<PricebookEntry>>();
        List<PricebookEntry> pbeList = [SELECT Id, Pricebook2Id FROM PricebookEntry WHERE Pricebook2Id IN :oppToPricebookMap.values()];

        for (PricebookEntry pbe : pbeList) {
            if (!pricebookEntryMap.containsKey(pbe.Pricebook2Id)) {
                pricebookEntryMap.put(pbe.Pricebook2Id, new List<PricebookEntry>());
            }
            pricebookEntryMap.get(pbe.Pricebook2Id).add(pbe);
        }

        // Prepare list for insert
        List<OpportunityLineItem> oliToInsert = new List<OpportunityLineItem>();

        for (Opportunity opp : oppList) {
            List<PricebookEntry> pbEntries = pricebookEntryMap.get(opp.Pricebook2Id);
            if (pbEntries == null) continue;

            // FIX: Replacing getOrDefault
            Set<Id> existingProducts = existingOLIsMap.containsKey(opp.Id) ? existingOLIsMap.get(opp.Id) : new Set<Id>();

            for (PricebookEntry pbe : pbEntries) {
                if (!existingProducts.contains(pbe.Id)) {
                    oliToInsert.add(new OpportunityLineItem(
                        OpportunityId = opp.Id,
                        PricebookEntryId = pbe.Id,
                        Quantity = 1,
                        TotalPrice = 100
                    ));
                }
            }
        }

        if (!oliToInsert.isEmpty()) insert oliToInsert;
    }
}
