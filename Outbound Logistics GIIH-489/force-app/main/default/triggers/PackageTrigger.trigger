trigger PackageTrigger on Package__c (after insert, after update, after delete, after undelete) {
    if(PreventRecursiveLedgerEntry.packageTrgCheck){
        PreventRecursiveLedgerEntry.packageTrgCheck = false;
        Set < Id > orderIds = new Set < Id > ();
        if(!Trigger.Isdelete){
            for(Package__c s: Trigger.New) {
                if(s.Logistic__c != Null) {
                    orderIds.add(s.Logistic__c);   System.debug('LOG Id added afr deletion=> '+s.Logistic__c); }
            }
        } else {
            for(Package__c s: Trigger.Old) {
                if(s.Logistic__c != Null) {
                    orderIds.add(s.Logistic__c);    System.debug('LOG Id added => '+s.Logistic__c);}
            }
        }
        System.debug('Will be upserting the package list');
        System.debug('orderIds.size =>'+orderIds.size());
        
        if(orderIds.size() > 0){
            List< Package_List__c > PLs = [Select Id, Name, Logistic__c From Package_List__c Where Logistic__c In :orderIds];
            System.debug('PLs size =>'+PLs.size());
            System.debug('PLs '+PLs);
            if(PLs.size() > 0 && Schema.sObjectType.Package_List__c.isCreateable() && Schema.sObjectType.Package_List__c.isUpdateable()) { System.debug('Upserting PLs');    upsert PLs; System.debug('Afr upsert PLs'); } else{ /* no acccess */ }
        }
    }
}