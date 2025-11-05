trigger ShippedItems on Package_List__c (after insert, after update, after delete, after undelete) {
    if(PreventRecursiveLedgerEntry.shippedItemsCheck){
        List<Id> soliIds = new List<Id>();
        Set < Id > StandorderIds = new Set < Id > ();
        List <Logistic_Line_Item__c> solis = new List <Logistic_Line_Item__c>();
        String SOLIFields = UtilClass.selectStarFromSObject('Logistic_Line_Item__c');
        SOLIFields += ',Product__r.Is_Kit__c';
        String PLSFields = UtilClass.selectStarFromSObject('Package_List__c');
        
        
        PLSFields += ',Logistic__r.Order_S__c';
        String StockOutwardFields = UtilClass.selectStarFromSObject('Stock_Outward_Line_Item__c');
        if(!Trigger.IsDelete){
            for(Package_List__c PL : System.Trigger.New){
                if(PL.Logistic_Line_Item__c != Null) soliIds.add(PL.Logistic_Line_Item__c);
            }
        }else{
            for(Package_List__c PL : System.Trigger.Old){
                if(PL.Logistic_Line_Item__c != Null) soliIds.add(PL.Logistic_Line_Item__c);
            }
        }
        if(soliIds.size() > 0){
            String bl = '';
            solis = Database.query('Select ' + String.escapeSingleQuotes(SOLIFields) + ' From Logistic_Line_Item__c Where Id In :soliIds');
            List<Package_List__c> PLS = Database.query('Select ' + String.escapeSingleQuotes(PLSFields) + ' From Package_List__c Where Logistic_Line_Item__c In :soliIds ');
            
            for(Logistic_Line_Item__c soli :solis){
                if(Schema.sObjectType.Logistic_Line_Item__c.fields.Shipped_Quantity__c.isUpdateable()){soli.Shipped_Quantity__c = 0;}else{/*No access*/}
                if(Schema.sObjectType.Logistic_Line_Item__c.fields.Packed_Quantity__c.isUpdateable()){soli.Packed_Quantity__c = 0;}else{/*No access*/}
                for(Package_List__c pl :PLS){
                    system.debug('solis Shipped_Quantity__c bfr: '+soli.Shipped_Quantity__c);
                    system.debug('soli.Id: '+soli.Id+', pl.Logistic_Line_Item__c: '+pl.Logistic_Line_Item__c+', pl.Quantity__c: '+pl.Quantity__c+', pl.Shipment_ID__c: '+pl.Shipment_ID__c);
                    StandorderIds.add(pl.Logistic__r.Order_S__c);
                    if(soli.Id == pl.Logistic_Line_Item__c && pl.Quantity__c != Null && Schema.sObjectType.Logistic_Line_Item__c.fields.Packed_Quantity__c.isUpdateable()){ soli.Packed_Quantity__c = soli.Packed_Quantity__c + pl.Quantity__c;}else{/*No access*/}
                    if(soli.Id == pl.Logistic_Line_Item__c && pl.Quantity__c != Null  && pl.Shipment_ID__c != Null && pl.Shipment_ID__c != '' && Schema.sObjectType.Logistic_Line_Item__c.fields.Shipped_Quantity__c.isUpdateable()){ soli.Shipped_Quantity__c = soli.Shipped_Quantity__c + pl.Quantity__c;}else{/*No access*/}//pl.Shipment_ID__c != Null && pl.Shipment_ID__c != '' &&
                    system.debug('solis Shipped_Quantity__c aftr: '+soli.Shipped_Quantity__c);
                    //system.debug('soli.DeliveredQuantity__c : '+soli.DeliveredQuantity__c);
                    //system.debug('pl.Delivered_Quantity__c : '+pl.Delivered_Quantity__c);
                    //system.debug('pl.Quantity__c : '+pl.Quantity__c);
                     
                    //if(soli.Id == pl.Logistic_Line_Item__c && pl.Delivered_Quantity__c != Null && pl.Shipment_ID__c != Null && pl.Shipment_ID__c != '' && pl.Status__c == 'Delivered' && Schema.sObjectType.Logistic_Line_Item__c.fields.DeliveredQuantity__c.isUpdateable()){ soli.DeliveredQuantity__c = soli.DeliveredQuantity__c + pl.Delivered_Quantity__c;}else{/*No access*/}
                }
            }
            
            PreventRecursiveLedgerEntry.SOLI_SufficientStockCheck = false; PreventRecursiveLedgerEntry.SOLI_ApplyTaxes = false; PreventRecursiveLedgerEntry.SOLI_CalculateLogisticQuantity = false; PreventRecursiveLedgerEntry.SOLI_AllocateStock = false; PreventRecursiveLedgerEntry.SOLI_CreateMrpsOnExplode = false;
            if(Schema.sObjectType.Logistic_Line_Item__c.isUpdateable()){PreventRecursiveLedgerEntry.LogisticLineRollup =true; update solis;  system.debug('ShippedItems solis : '+solis.size());} else { /* no access */ }
        }
        PreventRecursiveLedgerEntry.shippedItemsCheck = false;
        system.debug('Shipped Items StandorderIds : '+StandorderIds);
        if(StandorderIds.size() > 0){
          /*  List<Order> ordlist = [Select Id,Name,Total_Quantity__c,Shipped_Quantity__c,Total_Logistic_Quantity_U__c,Status from Order where Id IN : StandorderIds];
            system.debug('ordlist StandorderIds : '+ordlist.size());
            for(order ord:ordlist){
                if(ord.Total_Logistic_Quantity_U__c > 0 && ord.Shipped_Quantity__c > 0 && ord.Shipped_Quantity__c == ord.Total_Logistic_Quantity_U__c) ord.Status = 'Shipped';
                else if(ord.Status == 'Shipped') ord.Status = 'Activated';
            }
            update ordlist;
            */
            //arshad commented 11/03/23 
        }
    }
}