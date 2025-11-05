trigger RollupShipmentDetailsOnOrder on Shipment__c(After insert, After update) {
    if(PreventRecursiveLedgerEntry.shippedItemsCheck){
        Set < Id > orderIds = new Set < Id > ();
        Set < Id > packIDs = new Set < Id > ();
        Set < Id > shipIDs = new Set < Id > ();
        list<Id> StandorderIds = new list < Id > ();
        for(Shipment__c s: Trigger.new) {
            if(s.Logistic__c != Null)orderIds.add(s.Logistic__c);
            shipIDs.add(s.Id);
            System.debug('Shipment__c Logistic__c: ' + s.Logistic__c);
            System.debug('Shipment__c Package__c: ' + s.Package__c);
            if(s.Package__c != Null) packIDs.add(s.Package__c);
            system.debug('packIDs in shipment: '+packIDs);
            //if(s.order_Ids__c != null && s.order_Ids__c != '') StandorderIds.addAll(s.order_Ids__c.split(','));
        }
        //packIDs=new Set < Id > ();
        system.debug('shipIDs: '+shipIDs);
        if(orderIds.size() > 0){
            system.debug('RollupShipmentDetailsOnOrder orderIds : '+orderIds);
            List<Package__c> pack = [Select Id,Name,Multi_Order_Ids__c from Package__c where Shipment__c IN :trigger.newMap.keyset()];
            system.debug('pack : '+pack.size());
            for(Package__c pck : pack){
                packIDs.add(pck.Id);
            }
            system.debug('packIDs in logistics: '+packIDs); 
            List<Package__c> PLs = [Select Id, Name, Logistic__c,Logistic__r.Order_S__c From Package__c Where  Logistic__c   IN :packIDs]; //Logistic__c In :orderIds or
            system.debug('PLs : '+PLs.size());
            for(Package__c pck : PLs) { if(pck.Logistic__r.Order_S__c != null) StandorderIds.add(pck.Logistic__r.Order_S__c ); } 
            if(PLs.size() > 0 && Schema.sObjectType.Package__c.isCreateable() && Schema.sObjectType.Package__c.isUpdateable()) { upsert PLs; } else { /* no access */ }
        }
        system.debug('RollupShipmentDetailsOnOrder StandorderIds : '+StandorderIds.size());
    }
}