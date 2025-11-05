/*
 *
 * changes made by - Arshad
 * Date - 14 December 2022
 * Change made - methods getAllDetails,getscannedProducts
 * Reason - to show zero in stock inventory records as well
 *
*/
global  with sharing class StockTake {
    @AuraEnabled global List<Location__c> locationList         { get; set; }
    @AuraEnabled global List<StorageContainer__c > binList     { get; set; }
    @AuraEnabled global String LocationsIds                          { get; set; }
    @AuraEnabled global String BinIds                                { get; set; }

    global StockTake(){
        locationList = new List<Location__c>();
        binList = new List<StorageContainer__c>();
    }

    // For Stock Take List Start

    @AuraEnabled
    global static stocksWrapper getAll(String searchText, String Channel, String Site, Integer Offset, Integer Show){
        stocksWrapper sWrap = new stocksWrapper();
        String stockFields = UtilClass.selectStarFromSObject('Stock_Take__c');
        utilClass.FLSCheck(stockFields.split(','),'Stock_Take__c');

        try{
            List<Employees__c> empList = new List<Employees__c>();
            empList = [Select Id, Name, First_Name__c, Last_Name__c, Channel__c, Channel__r.Name,  Employee_User__c,
                       Email__c, Employee_Profiling__c, Company__c, Organisation_Business_Unit__c
                       From Employees__c
                       Where Employee_User__c = : UserInfo.getUserId()
                       Order by CreatedDate Asc Limit 1];

            if(empList.size() > 0) {
                sWrap.Employee = empList[0];
                if(Channel != Null && Channel != '') sWrap.Employee.Channel__c = Channel;
                if(sWrap.Employee.Channel__c != Null){
                    List<Distribution_Channel__c> DistributionChannels = [Select Id, Name, Active__c, Primary__c, Channel__c, Site__c, Site__r.Name
                                                                                From Distribution_Channel__c
                                                                                Where Channel__c = : sWrap.Employee.Channel__c And
                                                                                Active__c = true And
                                                                                Site__c != Null
                                                                                Order By Primary__c Desc,Priority__c];
                    if(DistributionChannels.size() > 0) {
                        for(Distribution_Channel__c DC: DistributionChannels) {
                            sWrap.channelSites.add(new pickOptions(DC.Site__c, DC.Site__r.Name));
                        }
                        sWrap.selectedSite = DistributionChannels[0].Site__c;
                    }
                    if(Site != Null && Site != '') sWrap.selectedSite = Site;
                }

                String empChannel = sWrap.Employee.Channel__c;
                String selectedSite = sWrap.selectedSite;
                String searchAllText = '%'+searchText+'%';
                List<Stock_Take__c> Stocks = new List<Stock_Take__c>();
                List<Stock_Take__c> Recs = new List<Stock_Take__c>();

                Stocks = Database.query('select ' + String.escapeSingleQuotes(stockFields) + ' , Employee__r.Channel__c, Employee__r.Name, Approver__r.Name from Stock_Take__c where (Status__c  =\'Open\') And Line_Item_Count__c > 0 And Channel__c =: empChannel And Site__c =: selectedSite And (Name like : searchAllText Or Employee__r.Name like : searchAllText Or Approver__r.Name like : searchAllText) Order by CreatedDate Desc Limit 9999');
                sWrap.recSize = Stocks.size();
                sWrap.PNS = new List<Integer>();
                sWrap.show = Show;
                sWrap.Offset = Offset;
                Integer ES = sWrap.recSize;
                Integer j=0;
                while(ES >= sWrap.show){ j++; sWrap.PNS.add(j); ES=ES-sWrap.show; }
                if(ES > 0) sWrap.PNS.add(j+1);

                for(Integer i = 0; i < Stocks.size(); i++){ if(i >= sWrap.Offset+sWrap.show) break; if(i >= sWrap.Offset) Recs.add(Stocks[i]); }

                Stocks = Recs;

                if(Stocks.size() > 0 && sWrap.Offset != 0){ sWrap.startCount = sWrap.Offset + 1; sWrap.endCount = sWrap.Offset + Stocks.size(); sWrap.PageNum = (sWrap.Offset+sWrap.show)/sWrap.show; }
                else if(Stocks.size() > 0 && sWrap.Offset == 0){ sWrap.startCount = 1; sWrap.endCount = Stocks.size(); sWrap.PageNum = 1; }

                if(Stocks.size() > 0) sWrap.StockTakeRecs = Stocks;
            }
        return sWrap; } catch (Exception ex){ sWrap.exceptionError = ex.getMessage() +' Line Number @ : '+ ex.getLineNumber();   System.debug('Exception ~> '+ ex.getMessage()+'; at line ~> '+ex.getStackTraceString()); return sWrap; }
    }

    @AuraEnabled
    global static Stock_Take__c getStockTakeRec(String StTaId){
        try{
            Stock_Take__c stRec = new Stock_Take__c();
            if(String.isNotEmpty(StTaId)) stRec = [Select Id, Name, Channel__c, Channel__r.Name, Site__c, Site__r.Name, Employee__c, Employee__r.Name, Approver__c, Approver__r.Name, Start_Date__c, End_Date__c, toLabel(Status__c), Description__c FROM Stock_Take__c WHERE Id =: StTaId Limit 1];
            if(stRec.Id != null) return stRec; else return null; } catch (Exception e) { System.debug('Exception ~> '+ e.getMessage()+'; at line ~> '+e.getStackTraceString()); throw new AuraHandledException(e.getMessage()+'; at line ~> '+e.getLineNumber()); }
    }

    @AuraEnabled
    global static string deleteStockTake(String StTaId){
        try{
            if(String.isNotEmpty(StTaId)){
                Stock_Take__c stRec = new Stock_Take__c();
                stRec = [Select Id, Name, Channel__c, Channel__r.Name , Site__c, Site__r.Name, Employee__c, Employee__r.Name, Approver__c, Approver__r.Name, Start_Date__c, End_Date__c, toLabel(Status__c), Description__c FROM Stock_Take__c WHERE Id =: StTaId Limit 1];
                if(stRec.Id != null && Stock_Take__c.sObjectType.getDescribe().isDeletable()) { delete stRec;   } else { return ' No access to delete'; }
            }
            return ''; } catch (Exception ex){ System.debug('Exception ~> '+ ex.getMessage()+'; at line ~> '+ex.getStackTraceString()); return ex.getMessage();  }
    }

    @AuraEnabled
    global static string updateStockTake(String StockTakeRec){
        try{
            if(String.isNotEmpty(StockTakeRec)){
                Stock_Take__c StTaRec = new Stock_Take__c();
                StTaRec = (Stock_Take__c) JSON.deserialize(StockTakeRec, Stock_Take__c.class);
                if(StTaRec.Id != null && Schema.sObjectType.Stock_Take__c.isUpdateable()) {
                    update StTaRec;
                }
                else{ return 'No access to update' ;}
            }
            return ''; } catch (Exception ex){ System.debug('Exception ~> '+ ex.getMessage()+'; at line ~> '+ex.getStackTraceString()); return ex.getMessage(); }
    }

    // For Stock Take List End

    // For Stock Take Process Start

    @AuraEnabled
    global static defaultWrapper getAllDetails(String recordId, String searchText, String Channel, String Site,Integer Offset, Integer Show,String location,String inventoryRecs,Boolean showlocStocks,String ProdId){
        defaultWrapper dWrap = new defaultWrapper();
        try{
            if(showlocStocks == null) showlocStocks = false;
            String stockFields = 'Id,Name,Channel__c,Channel__r.Name,Site__c,Site__r.Name,Location__c,Location__r.Name,Employee__c,Employee__r.Name,Approver__c,Approver__r.Name,Start_Date__c,End_Date__c,Status__c,Description__c,Audit_Period__c';
            utilClass.FLSCheck(stockFields.split(','),'Stock_Take__c');

            String iSFields = 'Id,Name,Product__c,Serial__c,Batch_Lot__c,Number_of_Item_In_Stock__c';
            utilClass.FLSCheck(iSFields.split(','),'Inventory_Stock__c');

            List<Employees__c> empList = new List<Employees__c>();
            empList = [Select Id, Name, First_Name__c, Last_Name__c, Channel__c, Channel__r.Name,  Employee_User__c,
                       Employee_User__r.ManagerId, Email__c, Employee_Profiling__c, Company__c, Organisation_Business_Unit__c
                       From Employees__c
                       Where Employee_User__c != null AND Employee_User__c = : UserInfo.getUserId()
                       Order by CreatedDate Asc Limit 1];

            Boolean considerZeroStocks = false;
            List<String> inventoryIds = new List<String>();
            if(inventoryRecs != null && inventoryRecs != '') inventoryIds = (List<String>) JSON.deserialize(inventoryRecs,List<String>.class);
            List<pickOptions> statusOptions = new List<pickOptions>();
            Schema.DescribeFieldResult fieldResult = Stock_Take__c.Status__c .getDescribe();
            List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
            for (Schema.PicklistEntry f: ple) dWrap.statusOption.add(new pickOptions(f.getValue(), f.getLabel()));

            List<pickOptions> options1 = new List<pickOptions>();
            Schema.DescribeFieldResult fieldResult1 = Stock_Outward_Line_Item__c.Status__c .getDescribe(); System.debug('fieldResult1 '+fieldResult1);
            List<Schema.PicklistEntry> ple1 = fieldResult1.getPicklistValues();
            System.debug('ple1 : '+ple1);
            for (Schema.PicklistEntry f: ple1) options1.add(new pickOptions(f.getValue(), f.getLabel()));
            System.debug('options '+options1);
            dWrap.stockOutwardStatus = options1;
            System.debug('dwrap.stockoutwardstatus '+dWrap.stockOutwardStatus);
            List<pickOptions> options2 = new List<pickOptions>();
            Schema.DescribeFieldResult fieldResult2 = Stock_Inward_Line_Item__c.Reason__c.getDescribe();
            List<Schema.PicklistEntry> ple2 = fieldResult2.getPicklistValues();
            for (Schema.PicklistEntry f: ple2) options2.add(new pickOptions(f.getValue(), f.getLabel()));
            dWrap.stockInwardReason = options2;

            List<pickOptions> options3 = new List<pickOptions>();
            Schema.DescribeFieldResult fieldResult3 = Stock_Take__c.Audit_Period__c .getDescribe();
            List<Schema.PicklistEntry> ple3 = fieldResult3.getPicklistValues();
            for (Schema.PicklistEntry f: ple3) options3.add(new pickOptions(f.getValue(), f.getLabel()));
            dWrap.stAudit = options3;

            Boolean DontshowzeroQtyInvnetory  = false;
            Functionality_Control__c FC = new Functionality_Control__c();
            FC = Functionality_Control__c.getValues(userInfo.getuserid());
            if(FC == null){
                FC = Functionality_Control__c.getValues(userInfo.getProfileId());
                if(FC==null) FC = Functionality_Control__c.getInstance();
            }
            if(FC != null){
                dwrap.showVendorCode = FC.Show_Vendor_Product_Code__c;
                dwrap.showAdjustedQty = FC.Show_adjusted_Qty_in_Stock_Take__c;
                DontshowzeroQtyInvnetory  = true;
                dWrap.displayStockAddress =FC.Show_Stock_Address_In_Outbound__c; dWrap.displayAudit = FC.Show_Audit_in_Stock_Take__c; dWrap.showProdCode = FC.hide_product_code_in_stock_take__c; dWrap.showApprover = FC.showApproverStockTake__c;
            }

            if(empList.size() > 0) {
                dWrap.Employee = empList[0];
                if(Channel != Null && Channel != '') dWrap.Employee.Channel__c = Channel;
                if(dWrap.Employee.Channel__c != Null){
                    List<Distribution_Channel__c> DistributionChannels = [Select Id, Name, Active__c, Primary__c, Channel__c, Site__c, Site__r.Name
                                                                                From Distribution_Channel__c
                                                                                Where Channel__c = : dWrap.Employee.Channel__c And
                                                                                Active__c = true And
                                                                                Site__c != Null
                                                                                Order By Primary__c Desc,Priority__c];
                    if(DistributionChannels.size() > 0) {
                        for(Distribution_Channel__c DC: DistributionChannels) {
                            dWrap.channelSites.add(new pickOptions(DC.Site__c, DC.Site__r.Name));
                        }
                        dWrap.selectedSite = DistributionChannels[0].Site__c;
                    }
                    if(Site != Null && Site != '') dWrap.selectedSite = Site;
                }

                String empChannel = dWrap.Employee.Channel__c;
                String selectedSite = dWrap.selectedSite;

                String searchAllText = '%'+searchText+'%';

                Stock_Take__c  stockTake = new Stock_Take__c();

                if(String.isNotEmpty(recordId)){
                    List<stockTakeWrapper> stockTakeWrapperList = new List<stockTakeWrapper>();
                    List<stockTakeWrapper> stockTakeWrapperListRecs = new List<stockTakeWrapper>();
                    Map<Id, List<Stock_Outward_Line_Item__c>> stockOutWardMap = new Map<Id, List<Stock_Outward_Line_Item__c>>();
                    Map<Id, List<Stock_Inward_Line_Item__c>> stockInWardMap = new Map<Id, List<Stock_Inward_Line_Item__c>>();

                    stockTake = [SELECT Id, Name, Channel__c, Channel__r.Name, Channel__r.Id, Start_Date__c, End_Date__c, Status__c, Audit_Period__c, Site__r.Name, Site__r.Id, Employee__c,
                                 Employee__r.Name, Employee__r.Id, Approver__c, Approver__r.Name, Approver__r.Id, Description__c FROM Stock_Take__c WHERE Id=:recordId];

                    for(Stock_Inward_Line_Item__c sili : [SELECT Id, Name, Reason__c, Stock_Take_Line_Item__c, Stock_Take_Line_Item__r.Id, Stock_Take_Line_Item__r.Name, Location__c, Location__r.Id,
                                                                Location__r.Name, StorageContainer__c, StorageContainer__r.Id, StorageContainer__r.Name, Serial__c, Serial__r.Id, Serial__r.Name,
                                                                Serial__r.Serial_Number__c, Material_Batch_Lot__c, Material_Batch_Lot__r.Id, Material_Batch_Lot__r.Name, Product__c, Product__r.Id,Stock_Take_Id__c,
                                                                Product__r.Name, Quantity__c, Site_ProductService_InventoryStock__c, Site_ProductService_InventoryStock__r.Id, Site_ProductService_InventoryStock__r.Name, Notes__c,
                                                                Purchase_Orders__c, Purchase_Orders__r.Id, Purchase_Orders__r.Name, Purchase_Line_Items__c, Purchase_Line_Items__r.Id, Purchase_Line_Items__r.Name, Scrap__c
                                                                FROM Stock_Inward_Line_Item__c WHERE Stock_Take_Line_Item__r.Stock_Take__c =: recordId]){
                        List<Stock_Inward_Line_Item__c> stockTakeList = (stockInWardMap.get(sili.Stock_Take_Line_Item__c) !=null)? stockInWardMap.get(sili.Stock_Take_Line_Item__c): new List<Stock_Inward_Line_Item__c>();
                        stockTakeList.add(sili);
                        stockInWardMap.put(sili.Stock_Take_Line_Item__c,stockTakeList);
                    }

                    for(Stock_Outward_Line_Item__c soli : [SELECT Id, Name, Stock_Take_Line_Item__c, Stock_Take_Line_Item__r.Id, Stock_Take_Line_Item__r.Name, Serial__c, Serial__r.Id, Serial__r.Name, Material_Batch_Lot__c,
                                                                 Material_Batch_Lot__r.Id, Material_Batch_Lot__r.Name, Product__c, Product__r.Id, Product__r.Name, Quantity__c, Site_Product_Service_Inventory_Stock__c,Stock_Take_Id__c,
                                                                 Site_Product_Service_Inventory_Stock__r.Id, Site_Product_Service_Inventory_Stock__r.Name, Notes__c, Scrap__c, Status__c FROM Stock_Outward_Line_Item__c WHERE Stock_Take_Line_Item__r.Stock_Take__c =: recordId]){
                        List<Stock_Outward_Line_Item__c> stockTakeList = (stockOutWardMap.get(soli.Stock_Take_Line_Item__c) !=null)? stockOutWardMap.get(soli.Stock_Take_Line_Item__c): new List<Stock_Outward_Line_Item__c>();
                        stockTakeList.add(soli);
                        stockOutWardMap.put(soli.Stock_Take_Line_Item__c,stockTakeList);
                    }
                    List<String> StInvIds = new List<String>();

                    for(Stock_Take_Line_Item__c  stockTakeLI : [SELECT Id, Name, Adjusted_Quantity__c, Inventory_Stock__c, Material_Batch_Lot__c, Product__c, Serial__c, Stock_Available__c, Stock_In_Hand__c, Stock_Take__c, Variance__c, Inventory_Stock__r.Id,
                                                                      Inventory_Stock__r.Name, Inventory_Stock__r.Location__c,Inventory_Stock__r.Warehouse__c,Inventory_Stock__r.Warehouse__r.Name ,Inventory_Stock__r.Location__r.Id, Inventory_Stock__r.Location__r.Name,
                                                                      Inventory_Stock__r.Serial__c, Inventory_Stock__r.Serial__r.Id, Inventory_Stock__r.Serial__r.Name,Inventory_Stock__r.Serial__r.Serial_Number__c, Inventory_Stock__r.Batch_Lot__c,
                                                                      Inventory_Stock__r.Batch_Lot__r.Id, Inventory_Stock__r.Batch_Lot__r.Name, Inventory_Stock__r.StorageContainer__c, Inventory_Stock__r.StorageContainer__r.Id, Inventory_Stock__r.StorageContainer__r.Name,
                                                                      Serial__r.Id,Serial__r.Name,Serial__r.Serial_Number__c,Material_Batch_Lot__r.Id,Material_Batch_Lot__r.Name,
                                                                      Product__r.Id, Product__r.Name,  Product__r.ProductCode,Product__r.Vendor_product_Name__c,Product__r.StockKeepingUnit, Product__r.Barcode__c, Product__r.Is_Asset__c, Product__r.Serialise__c, Product__r.Lot_Tracked__c
                                                                      FROM Stock_Take_Line_Item__c Where Stock_Take__c =: recordId AND Inventory_Stock__c != null]){
                        stockTakeWrapper stockTakeItem = new stockTakeWrapper();
                        stockTakeItem.stockTakeLineItem = stockTakeLI;
                        stockTakeItem.stockInWardList = (stockInWardMap.get(stockTakeLI.Id) != null)?stockInWardMap.get(stockTakeLI.Id):new List<Stock_Inward_Line_Item__c>();
                        stockTakeItem.stockOutWardList = (stockOutWardMap.get(stockTakeLI.Id) != null)?stockOutWardMap.get(stockTakeLI.Id):new List<Stock_Outward_Line_Item__c>();
                        //stockTakeItem.stockInWardList = new List<Stock_Inward_Line_Item__c>();
                        //stockTakeItem.stockOutWardList = new List<Stock_Outward_Line_Item__c>();
                          if(stockTakeLI.Inventory_Stock__c != null){
                              if(!StInvIds.contains(stockTakeLI.Inventory_Stock__c)){
                                  StInvIds.add(stockTakeLI.Inventory_Stock__c);
                              }
                          }
                        dwrap.adjustedstockTakeWrapperList.add(stockTakeItem);
                    }

                    List<Inventory_Stock__c> inventoryStocks = new List<Inventory_Stock__c>();

                    String invqry = 'select ' + String.escapeSingleQuotes(iSFields) + ' , Warehouse__r.Id,Warehouse__r.Name,Product__r.Id, Product__r.Name, Product__r.Is_Kit__c, Product__r.Vendor_product_Name__c, Product__r.Is_Asset__c, Product__r.StockKeepingUnit, Product__r.Barcode__c, Product__r.Track_Inventory__c, Product__r.Serialise__c, Product__r.Lot_Tracked__c, Product__r.Item_Type__c, Product__r.ProductCode,Fixed_Asset__r.Product__c, Fixed_Asset__r.Serial__c,Location__r.Id, Location__r.Name, Fixed_Asset__r.Serial__r.Serial_Number__c, Fixed_Asset__r.Name, Fixed_Asset__r.Serial__r.Name,StorageContainer__r.Id, StorageContainer__r.Name,Batch_Lot__r.Id, Batch_Lot__r.Name,Batch_Lot__r.Barcode__c,Serial__r.Id, Serial__r.Name, Serial__r.Serial_Number__c,Serial__r.Barcode__c,BOM__r.Id,BOM__r.Name  from Inventory_Stock__c where Number_of_Item_In_Stock__c >= 0 And Warehouse__c  =: selectedSite And (Name like : searchAllText Or Product__r.Name like : searchAllText Or Product__r.Barcode__c like : searchAllText Or Serial__r.Name like :searchAllText Or Batch_Lot__r.Name like :searchAllText or Product__r.ProductCode like :searchAllText) AND Product__c != null AND Product__r.IsActive = true And Product__r.Track_Inventory__c = true ';

                    String Awaiting = '%Awaiting%';
                    invqry += ' AND (Not Name Like :Awaiting) ';
                    if(DontshowzeroQtyInvnetory)  invqry += ' AND Number_of_Item_In_Stock__c > 0 ';
                    if(StInvIds.size() > 0) invqry += ' AND Id Not In : StInvIds ';
                    if(inventoryIds.size() > 0) invqry += ' AND Id Not In : inventoryIds ';
                    invqry += ' AND Product__r.Not_for_Stock_Take__c = false';
                    if(location != null  && location != '') invqry += ' AND Location__c =: location ';
                    system.debug('showlocStocks : '+showlocStocks);
                    if (showlocStocks) {
                        invqry += ' AND Location__c != null ';
                        if (location != null && location != '') {
                            invqry += ' AND Location__c =: location ';
                        }
                    } else {
                        if (location != null && location != '') {
                            invqry += ' AND Location__c =: location ';
                        } else {
                            invqry += ' AND Location__c = null ';
                        }
                    }
                    invqry += ' Order by Product__r.Name ASC Limit 2000 '; //changed from Lastmodified to Product name on 28_03_23 //Order by LastModifiedDate Desc Limit 9999 //ORDER BY Product__r.Serialise__c ASC

                    Boolean showOtherProds = false;

                    if(stockTake.Id != null){
                        if(String.isNotEmpty(stockTake.Status__c)){ if(stockTake.Status__c == 'Open'){ showOtherProds = true; }else showOtherProds = false; }else showOtherProds = false;
                    }
                    Map<Id,Integer> countofInventoryduplicate = new  Map<Id,Integer>();
                    Map<Id,Stock_Take_Line_Item__c> stkProd = new  Map<Id,Stock_Take_Line_Item__c>();
                    if(showOtherProds){
                        inventoryStocks = Database.query(invqry);
                        system.debug('inventoryStocks size~>'+inventoryStocks.size());
                        system.debug('1 Limits.getLimitHeapSize() : '+Limits.getLimitHeapSize()+ ' Actual heap size : '+Limits.getHeapSize());
                        for(Inventory_Stock__c  Is :inventoryStocks){
                            stockTakeWrapper stockTakeItem = new stockTakeWrapper();  Stock_Take_Line_Item__c stli = new Stock_Take_Line_Item__c();stli.Inventory_Stock__c  = Is.Id; stli.Inventory_Stock__r = Is; stli.Product__c = Is.Product__c; stli.Product__r = Is.Product__r;if(Is.Location__c == null && Is.StorageContainer__c == null){stockTakeItem.inventoryLocation =  Is.Warehouse__r.Name;
                            }
                            else if(Is.Location__c != null && Is.StorageContainer__c == null){stockTakeItem.inventoryLocation = Is.Location__r.Name;
                            }
                            else if(Is.Location__c != null && Is.StorageContainer__c != null){stockTakeItem.inventoryLocation = Is.Location__r.Name+ '-' +Is.StorageContainer__r.Name;
                            }
                            if(Is.Serial__c != null){ stli.Serial__c = Is.Serial__c; stli.Serial__r = Is.Serial__r;
                            }
                            if(Is.Batch_Lot__c != null){ stli.Material_Batch_Lot__c = Is.Batch_Lot__c; stli.Material_Batch_Lot__r = Is.Batch_Lot__r;
                            }
                            stli.Stock_Available__c = Is.Number_of_Item_In_Stock__c; stli.Stock_In_Hand__c = null; stli.Variance__c = 0.00; stli.Adjusted_Quantity__c = 0.00;
                            stockTakeItem.stockTakeLineItem = stli;if(stli.Product__r.ProductCode != null && String.isNotEmpty(stli.Product__r.ProductCode)){ stockTakeItem.stliProdCodeSKU = stli.Product__r.ProductCode;}else if(stli.Product__r.StockKeepingUnit != null && String.isNotEmpty(stli.Product__r.StockKeepingUnit)){ stockTakeItem.stliProdCodeSKU = stli.Product__r.StockKeepingUnit;
                            }
                              if(countofInventoryduplicate.containsKey(stli.Product__c) &&  stli.Serial__c == null && stli.Material_Batch_Lot__c == null ){Integer count = countofInventoryduplicate.get(stli.Product__c);count = count + 1;countofInventoryduplicate.put(stli.Product__c,count);
                                }
                                else countofInventoryduplicate.put(stli.Product__c,1);if(stli.Stock_Available__c == 0 && stli.Serial__c == null && stli.Material_Batch_Lot__c == null){if(countofInventoryduplicate.containsKey(stli.Product__c) && countofInventoryduplicate.get(stli.Product__c) > 1){
                             }
                             else{
                                stockTakeWrapperList.add(stockTakeItem);
                              }
                                //stkProd.put(stli.Inventory_Stock__c,stli);

                            }

                            else stockTakeWrapperList.add(stockTakeItem);
                        }

                    }
                    system.debug('2 Limits.getLimitHeapSize() : '+Limits.getLimitHeapSize()+ ' Actual heap size : '+Limits.getHeapSize());

                    dWrap.allstockTakeWrapperList = stockTakeWrapperList;
                    system.debug('stockTakeWrapperList size~>'+stockTakeWrapperList.size());

                    dWrap.recSize = stockTakeWrapperList.size();
                    dWrap.PNS = new List<Integer>();
                    dWrap.show = Show;
                    dWrap.Offset = Offset;
                    Integer ES = dWrap.recSize;
                    Integer j=0;
                    while(ES >= dWrap.show){ j++; dWrap.PNS.add(j); ES=ES-dWrap.show; }
                    if(ES > 0) dWrap.PNS.add(j+1);

                    Integer countST = 0;
                    for(Integer i = 0; i < stockTakeWrapperList.size(); i++){
                        if(countST < (dWrap.Offset + dWrap.show) && countST >= dWrap.Offset){ stockTakeWrapperListRecs.add(stockTakeWrapperList[i]); }
                        if(countST > (dWrap.Offset+dWrap.show)) break;
                        countST++;
                    }
                     system.debug('3 Limits.getLimitHeapSize() : '+Limits.getLimitHeapSize()+ ' Actual heap size : '+Limits.getHeapSize());
                    stockTakeWrapperList = stockTakeWrapperListRecs;

                    if(stockTakeWrapperList.size() > 0 && dWrap.Offset != 0){  dWrap.startCount = dWrap.Offset + 1;  dWrap.endCount = dWrap.Offset + stockTakeWrapperList.size();  dWrap.PageNum = (dWrap.Offset+dWrap.show)/dWrap.show;  }
                    else if(stockTakeWrapperList.size() > 0 && dWrap.Offset == 0){  dWrap.startCount = 1;  dWrap.endCount = stockTakeWrapperList.size();  dWrap.PageNum = 1;
                    }

                    dWrap.stockTakeWrapperList = stockTakeWrapperList;

                    if(stockTake.Id != null) dWrap.StockTakeRec = stockTake;

                }
                else {

                    stockTake.Name='STK-'+System.Today().Format();
                    stockTake.Audit_Period__c = 'Monthly';
                    stockTake.Full_Audit__c = false;
                    stockTake.Start_Date__c=System.Today();
                    if(dWrap.Employee.Id != null){
                        stockTake.Employee__c = dWrap.Employee.Id;
                        List<Employees__c> empManager = new List<Employees__c>();
                        if(dWrap.Employee.Employee_User__r.ManagerId != null){
                            empManager = [Select Id, Name, Employee_User__c FROM Employees__c WHERE Employee_User__c =: dWrap.Employee.Employee_User__r.ManagerId];if(empManager.size()>0) stockTake.Approver__c = empManager[0].Id;
                        }
                    }

                    List<stockTakeWrapper> stockTakeWrapperList = new List<stockTakeWrapper>();
                    List<stockTakeWrapper> stockTakeWrapperListRecs = new List<stockTakeWrapper>();

                    List<Inventory_Stock__c> inventoryStocks = new List<Inventory_Stock__c>();

                    String invqry = 'select ' + String.escapeSingleQuotes(iSFields) + ' , Warehouse__r.Id,Warehouse__r.Name,Product__r.Id, Product__r.Name, Product__r.Vendor_product_Name__c,Product__r.Is_Kit__c, Product__r.Is_Asset__c, Product__r.StockKeepingUnit, Product__r.Barcode__c, Product__r.Track_Inventory__c, Product__r.Serialise__c, Product__r.Lot_Tracked__c, Product__r.Item_Type__c, Product__r.ProductCode,Fixed_Asset__r.Product__c, Fixed_Asset__r.Serial__c,Location__r.Id, Location__r.Name, Fixed_Asset__r.Serial__r.Serial_Number__c, Fixed_Asset__r.Name, Fixed_Asset__r.Serial__r.Name,StorageContainer__r.Id, StorageContainer__r.Name,Batch_Lot__r.Id, Batch_Lot__r.Name,Batch_Lot__r.Barcode__c,Serial__r.Id, Serial__r.Name, Serial__r.Serial_Number__c,Serial__r.Barcode__c,BOM__r.Id,BOM__r.Name  from Inventory_Stock__c where Number_of_Item_In_Stock__c >= 0 And Warehouse__c  =: selectedSite And (Name like : searchAllText Or Product__r.Name like : searchAllText Or Product__r.Barcode__c like : searchAllText Or Serial__r.Name like :searchAllText Or Batch_Lot__r.Name like :searchAllText or Product__r.ProductCode like :searchAllText) AND Product__c != null AND Product__r.IsActive = true And Product__r.Track_Inventory__c = true ';

                    String Awaiting = '%Awaiting%';
                    invqry += ' AND (Not Name Like :Awaiting) ';
                    if(DontshowzeroQtyInvnetory)  invqry += ' AND Number_of_Item_In_Stock__c > 0 ';
                    invqry += ' AND Product__r.Not_for_Stock_Take__c = false';
                    if(inventoryIds.size() > 0) invqry += ' AND Id Not In : inventoryIds ';
                    if (showlocStocks) {
                        invqry += ' AND Location__c != null ';
                        if (location != null && location != '') {
                            invqry += ' AND Location__c =: location ';
                        }
                    } else {
                        if (location != null && location != '') {
                            invqry += ' AND Location__c =: location ';
                        } else {
                            invqry += ' AND Location__c = null ';
                        }
                    }
					if(ProdId != null && ProdId != '') invqry += ' AND Product__c = :ProdId '; // added by shaguftha on 13_02_23
                    invqry += ' Order by Product__r.Name ASC Limit 9999 '; //changed from Lastmodified to Product name on 28_03_23  //Order by LastModifiedDate Desc Limit 9999 //ORDER BY Product__r.Serialise__c ASC

                    inventoryStocks = Database.query(invqry);
                    system.debug('inventoryStocks size~>'+inventoryStocks.size());
                    system.debug('1 Limits.getLimitHeapSize() : '+Limits.getLimitHeapSize()+ ' Actual heap size : '+Limits.getHeapSize());
                     Map<Id,Integer> countofInventoryduplicate = new Map<Id,Integer>();
                    Map<Id,Stock_Take_Line_Item__c> stkProd = new  Map<Id,Stock_Take_Line_Item__c>();
                    for(Inventory_Stock__c  Is :inventoryStocks){
                        stockTakeWrapper stockTakeItem = new stockTakeWrapper();  Stock_Take_Line_Item__c stli = new Stock_Take_Line_Item__c();stli.Inventory_Stock__c  = Is.Id; stli.Inventory_Stock__r = Is; stli.Product__c = Is.Product__c; stli.Product__r = Is.Product__r;if(Is.Location__c == null && Is.StorageContainer__c == null){stockTakeItem.inventoryLocation =  Is.Warehouse__r.Name;
                        }
                        else if(Is.Location__c != null && Is.StorageContainer__c == null){stockTakeItem.inventoryLocation = Is.Location__r.Name;
                        }
                        else if(Is.Location__c != null && Is.StorageContainer__c != null){stockTakeItem.inventoryLocation = Is.Location__r.Name+ '-' +Is.StorageContainer__r.Name;
                        }
                        if(Is.Serial__c != null){stli.Serial__c = Is.Serial__c; stli.Serial__r = Is.Serial__r;
                        }
                        if(Is.Batch_Lot__c != null){ stli.Material_Batch_Lot__c = Is.Batch_Lot__c; stli.Material_Batch_Lot__r = Is.Batch_Lot__r;
                        }
                        stli.Stock_Available__c = Is.Number_of_Item_In_Stock__c; stli.Stock_In_Hand__c = null; stli.Variance__c = 0.00; stli.Adjusted_Quantity__c = 0.00;stockTakeItem.stockTakeLineItem = stli;if(stli.Product__r.ProductCode != null && String.isNotEmpty(stli.Product__r.ProductCode)){ stockTakeItem.stliProdCodeSKU = stli.Product__r.ProductCode;}else if(stli.Product__r.StockKeepingUnit != null && String.isNotEmpty(stli.Product__r.StockKeepingUnit)){ stockTakeItem.stliProdCodeSKU = stli.Product__r.StockKeepingUnit;
                        }
                        if(countofInventoryduplicate.containsKey(stli.Product__c) &&  stli.Serial__c == null && stli.Material_Batch_Lot__c == null){Integer count = countofInventoryduplicate.get(stli.Product__c); count = count + 1; countofInventoryduplicate.put(stli.Product__c,count);
                        }
                        else countofInventoryduplicate.put(stli.Product__c,1);if(stli.Stock_Available__c == 0 && stli.Serial__c == null && stli.Material_Batch_Lot__c == null){if(countofInventoryduplicate.containsKey(stli.Product__c) && countofInventoryduplicate.get(stli.Product__c) > 1){
                                 //stkProd.put(stli.Inventory_Stock__c,stli);
                             }
                            else{
                                stockTakeWrapperList.add(stockTakeItem);
                            }
                        }
                        else stockTakeWrapperList.add(stockTakeItem);
                    }
                   system.debug('2 Limits.getLimitHeapSize() : '+Limits.getLimitHeapSize()+ ' Actual heap size : '+Limits.getHeapSize());

                     system.debug('stockTakeWrapperList after : '+stockTakeWrapperList.size());
                    dWrap.allstockTakeWrapperList = stockTakeWrapperList;
                    dWrap.recSize = stockTakeWrapperList.size();
                    dWrap.PNS = new List<Integer>();
                    dWrap.show = Show;
                    dWrap.Offset = Offset;
                    Integer ES = dWrap.recSize;
                    Integer j=0;
                    while(ES >= dWrap.show){ j++; dWrap.PNS.add(j); ES=ES-dWrap.show; }
                    if(ES > 0) dWrap.PNS.add(j+1);

                    Integer countST = 0;
                    for(Integer i = 0; i < stockTakeWrapperList.size(); i++){
                        if(countST < (dWrap.Offset + dWrap.show) && countST >= dWrap.Offset){ stockTakeWrapperListRecs.add(stockTakeWrapperList[i]); }if(countST > (dWrap.Offset+dWrap.show)) break;countST++;
                    }
                    system.debug('3 Limits.getLimitHeapSize() : '+Limits.getLimitHeapSize()+ ' Actual heap size : '+Limits.getHeapSize());
                    stockTakeWrapperList = stockTakeWrapperListRecs;

                    if(stockTakeWrapperList.size() > 0 && dWrap.Offset != 0){  dWrap.startCount = dWrap.Offset + 1;  dWrap.endCount = dWrap.Offset + stockTakeWrapperList.size();  dWrap.PageNum = (dWrap.Offset+dWrap.show)/dWrap.show;
                    }
                    else if(stockTakeWrapperList.size() > 0 && dWrap.Offset == 0){  dWrap.startCount = 1;  dWrap.endCount = stockTakeWrapperList.size();  dWrap.PageNum = 1;
                    }
                    dWrap.stockTakeWrapperList = stockTakeWrapperList;

                    dWrap.StockTakeRec = stockTake;
                }

            }

        } catch (Exception ex){ system.debug('Exception ~> '+ ex.getMessage()+'; at line ~> '+ex.getStackTraceString());  dWrap.exceptionError = ex.getMessage() +' Line Number @ : '+ ex.getLineNumber();  }
        return dWrap;
    }

    // @AuraEnabled
    // global static stockTakeObjWrapper update_Stocks(String stockTakeObj,String stockTakeITemsObj){ //,String stockInList
    //     try{
    //     stockTakeObjWrapper  stockTake_Obj = new stockTakeObjWrapper();
    //         if(String.isNotEmpty(stockTakeObj) && String.isNotEmpty(stockTakeITemsObj)){

    //             Stock_Take__c  stockTake = new Stock_Take__c();
    //             stockTake = (Stock_Take__c) JSON.deserialize(stockTakeObj, Stock_Take__c.class);
    //             System.debug('stock take --> '+stockTake);
    //             if(Schema.sObjectType.Stock_Take__c.isCreateable() && Schema.sObjectType.Stock_Take__c.isUpdateable()){ upsert stockTake; } else{ /* no access*/}
    //             stockTake_Obj.stockTake = stockTake;
    //             List<Stock_Take_Line_Item__c> stockTakeList2Createlist = new List<Stock_Take_Line_Item__c>();
    //             List<Stock_Outward_Line_Item__c> stockOutWardList = new List<Stock_Outward_Line_Item__c>();
    //             List<Stock_Inward_Line_Item__c> stockInWardList = new List<Stock_Inward_Line_Item__c>();

    //             List<stockTakeWrapper> stockTakeWrapperList = new List<stockTakeWrapper>();
    //             stockTakeWrapperList = (List<stockTakeWrapper>) JSON.deserialize(stockTakeITemsObj, List<stockTakeWrapper>.class);
    //             System.debug('stockTakeWrapperList --> '+stockTakeWrapperList);

    //             for(stockTakeWrapper stockTakeWrapperObj : stockTakeWrapperList){
    //                 if(stockTakeWrapperObj.stockTakeLineItem.Product__c != null){
    //                     //stockTakeWrapperObj.stockTakeLineItem.Inventory_Stock__r = null;
    //                     String Name = 'STLI-'+stockTakeWrapperObj.stockTakeLineItem.Product__r.Name;if(stockTakeWrapperObj.stockTakeLineItem.Stock_Take__c == null) stockTakeWrapperObj.stockTakeLineItem.Stock_Take__c = stockTake.Id;stockTakeWrapperObj.stockTakeLineItem.Name = (Name.length() >= 79) ? Name.substring(0,78) : Name; // added to trim name 80 charsstockTakeWrapperObj.stockTakeLineItem.Adjusted_Quantity__c = (stockTakeWrapperObj.stockTakeLineItem.Variance__c < 0)? (0-stockTakeWrapperObj.stockTakeLineItem.Variance__c) : stockTakeWrapperObj.stockTakeLineItem.Variance__c;
    //                     System.debug('stli --> '+stockTakeWrapperObj.stockTakeLineItem);
    //                     stockTakeList2Createlist.add(stockTakeWrapperObj.stockTakeLineItem);
    //                 }
    //             }
    //             system.debug('stockTakeList2Createlist~>'+stockTakeList2Createlist.size());
    //             if(stockTakeList2Createlist.size()>0 && Schema.sObjectType.Stock_Take_Line_Item__c.fields.Name.isCreateable() && Schema.sObjectType.Stock_Take_Line_Item__c.fields.Name.isUpdateable() && Schema.sObjectType.Stock_Take_Line_Item__c.fields.Adjusted_Quantity__c.isCreateable() && Schema.sObjectType.Stock_Take_Line_Item__c.fields.Adjusted_Quantity__c.isUpdateable() && Schema.sObjectType.Stock_Take_Line_Item__c.fields.Stock_Take__c.isCreateable()){
    //                //upsert stockTakeList2Createlist;
    //                List<SObject> safeST = FLSHelper.getSafeRecords(
    //                     stockTakeList2Createlist,
    //                     'Stock_Take_Line_Item__c',
    //                     AccessType.UPDATABLE
    //                 );
    //                 List<Stock_Take_Line_Item__c> typedST = new List<Stock_Take_Line_Item__c>();
    //                 for (SObject s : safeST) {
    //                   Stock_Take_Line_Item__c sRecords = (Stock_Take_Line_Item__c)s;
    //                   if(!sRecords.getPopulatedFieldsAsMap().containsKey('Stock_Take__c') && stockTake.Id !=null){
    //                     sRecords.Stock_Take__c = stockTake.Id;
    //                   }
    //                   if(!sRecords.getPopulatedFieldsAsMap().containsKey('Inventory_Stock__c') && stockTakeList2Createlist[0].Inventory_Stock__c != null){
    //                     sRecords.Inventory_Stock__c = stockTakeList2Createlist[0].Inventory_Stock__c;
    //                   }
    //                     typedST.add((Stock_Take_Line_Item__c)s);
    //                 }
    //                 if (!typedST.isEmpty()) {
    //                     upsert typedST; // or insert/update as needed
    //                 }
    //         // matheen commented       System.SObjectAccessDecision securityDecigsr5sionv99 = Security.stripInaccessible(AccessType.UPDATABLE,stockTakeList2Createlist);List<SObject> accessibleVensgrsions  = securityDecigsr5sionv99.getRecords();

    //             //    if (Schema.sObjectType.Stock_Take_Line_Item__c.isCreateable() && Schema.sObjectType.Stock_Take_Line_Item__c.isUpdateable() &&!accessibleVensgrsions.isEmpty()) {
    //             //        // Perform the insert operation with the accessible version
    //             //        upsert accessibleVensgrsions[0];
    //             //    } else {
    //             //        // Handle the case where FLS validation fails
    //             //        // You may log an error, throw an exception, or perform other appropriate actions
    //             //    }

    //             } else{ /* no access*/ }


    //             for(Integer i=0;i<stockTakeList2Createlist.size();i++){
    //                 if(stockTakeWrapperList[i].stockInWardList.size() >0){
    //                     for(Integer j=0;j<stockTakeWrapperList[i].stockInWardList.size();j++){
    //                         if(stockTakeWrapperList[i].stockInWardList[j].Product__c != null){
    //                             //if(stockTakeWrapperList[i].stockInWardList[j].Quantity__c != null && stockTakeWrapperList[i].stockInWardList[j].Quantity__c > 0){
    //                             stockTakeWrapperList[i].stockInWardList[j].Stock_Take_Line_Item__c = stockTakeList2Createlist[i].Id;
    //                             stockTakeWrapperList[i].stockInWardList[j].Stock_Take_Line_Item__r = null;
    //                             stockTakeWrapperList[i].stockInWardList[j].Active__c=true;
    //                             //stockTakeWrapperList[i].stockInWardList[j].Stock_Take_Line_Item__r = new Stock_Take_Line_Item__c(Name =  stockTakeList2Createlist[i].Name);
    //                             if(stockTakeWrapperList[i].stockInWardList[j].Location__c == null)stockTakeWrapperList[i].stockInWardList[j].Location__r = null;if(stockTakeWrapperList[i].stockInWardList[j].StorageContainer__c == null)stockTakeWrapperList[i].stockInWardList[j].StorageContainer__r = null;if(stockTakeWrapperList[i].stockInWardList[j].Serial__c == null)stockTakeWrapperList[i].stockInWardList[j].Serial__r = null;if(stockTakeWrapperList[i].stockInWardList[j].Serial__c != null)stockTakeWrapperList[i].stockInWardList[j].Serial__c = stockTakeList2Createlist[i].Serial__c;stockTakeWrapperList[i].stockInWardList[j].Material_Batch_Lot__c = stockTakeList2Createlist[i].Material_Batch_Lot__c;if(stockTakeWrapperList[i].stockInWardList[j].BOM__c == null) stockTakeWrapperList[i].stockInWardList[j].BOM__c= stockTakeList2Createlist[i].Inventory_Stock__r.BOM__c;String name = stockTakeWrapperList[i].stockInWardList[j].Name;
    //                             system.debug('Name : '+name);
    //                             stockTakeWrapperList[i].stockInWardList[j].Name = (name.length() >= 80)  ? name.subString(0,78) : name;
    //                             system.debug('stockTakeWrapperList[i].stockInWardList[j].Name : '+stockTakeWrapperList[i].stockInWardList[j].Name);
    //                             stockInWardList.add(stockTakeWrapperList[i].stockInWardList[j]);
    //                             /*}else{
    //                             system.debug('inward to del');
    //                             //delete todo stli if id exists (need confirmation)
    //                             }*/
    //                         }
    //                     }
    //                 }

    //                 if(stockTakeWrapperList[i].stockOutWardList.size() >0){for(Integer j=0;j<stockTakeWrapperList[i].stockOutWardList.size();j++){if(stockTakeWrapperList[i].stockOutWardList[j].Product__c != null){
    //                             // if(stockTakeWrapperList[i].stockOutWardList[j].Quantity__c != null && stockTakeWrapperList[i].stockOutWardList[j].Quantity__c > 0){
    //                             stockTakeWrapperList[i].stockOutWardList[j].Stock_Take_Line_Item__c = stockTakeList2Createlist[i].Id;stockTakeWrapperList[i].stockOutWardList[j].Stock_Take_Line_Item__r = null;
    //                             //stockTakeWrapperList[i].stockOutWardList[j].Stock_Take_Line_Item__r = new Stock_Take_Line_Item__c(Name =  stockTakeList2Createlist[i].Name);
    //                             if(stockTakeWrapperList[i].stockOutWardList[j].Serial__c == null) stockTakeWrapperList[i].stockOutWardList[j].Serial__r = null;stockTakeWrapperList[i].stockOutWardList[j].Material_Batch_Lot__c = stockTakeList2Createlist[i].Material_Batch_Lot__c;stockTakeWrapperList[i].stockOutWardList[j].Status__c = 'Committed';String name = stockTakeWrapperList[i].stockOutWardList[j].Name;
    //                             system.debug('Name bfr: '+name.length());
    //                             stockTakeWrapperList[i].stockOutWardList[j].Name = (name.length() >= 80)  ? name.subString(0,78) : name;
    //                             system.debug('Name after: '+stockTakeWrapperList[i].stockOutWardList[j].Name.length());
    //                             stockOutWardList.add(stockTakeWrapperList[i].stockOutWardList[j]);
    //                             /* }else{
    //                                 system.debug('outward to del');
    //                                 //delete todo stli if id exists (need confirmation)
    //                             } */
    //                         }
    //                     }
    //                 }
    //             }

    //             system.debug('stockInWardList~>'+stockInWardList.size());
    //             if(stockInWardList.size()>0 && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Material_Batch_Lot__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Material_Batch_Lot__c.isUpdateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Serial__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Serial__c.isUpdateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.BOM__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.BOM__c.isUpdateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.StorageContainer__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.StorageContainer__c.isUpdateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Location__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Location__c.isUpdateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Stock_Take_Line_Item__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Stock_Take_Line_Item__c.isUpdateable()){ upsert stockInWardList;
    //             } else{ /* no access*/ }

    //             system.debug('stockOutWardList~>'+stockOutWardList.size());
    //             if(stockOutWardList.size()>0 && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Serial__c.isCreateable() && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Serial__c.isUpdateable() && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Material_Batch_Lot__c.isCreateable() && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Material_Batch_Lot__c.isUpdateable() && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Stock_Take_Line_Item__c.isCreateable() && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Stock_Take_Line_Item__c.isUpdateable()){ upsert stockOutWardList;
    //             } else{ /* no access*/ }

    //             stockTake_Obj.stockTakeWrapperList = stockTakeWrapperList;
    //         }
    //         return stockTake_Obj; } catch (Exception e) { System.debug('Exception ~> '+ e.getMessage()+'; at line ~> '+e.getStackTraceString()); throw new AuraHandledException(e.getMessage()+'; at line ~> '+e.getLineNumber()); }
    // }
     @AuraEnabled
    global static stockTakeObjWrapper update_Stocks(String stockTakeObj,String stockTakeITemsObj){ //,String stockInList
        try{
        stockTakeObjWrapper  stockTake_Obj = new stockTakeObjWrapper();
            if(String.isNotEmpty(stockTakeObj) && String.isNotEmpty(stockTakeITemsObj)){

                Stock_Take__c  stockTake = new Stock_Take__c();
                stockTake = (Stock_Take__c) JSON.deserialize(stockTakeObj, Stock_Take__c.class);
                System.debug('stock take --> '+stockTake);
                if(Schema.sObjectType.Stock_Take__c.isCreateable() && Schema.sObjectType.Stock_Take__c.isUpdateable()){ upsert stockTake; } else{ /* no access*/}
                stockTake_Obj.stockTake = stockTake;
                List<Stock_Take_Line_Item__c> stockTakeList2Createlist = new List<Stock_Take_Line_Item__c>();
                List<Stock_Outward_Line_Item__c> stockOutWardList = new List<Stock_Outward_Line_Item__c>();
                List<Stock_Inward_Line_Item__c> stockInWardList = new List<Stock_Inward_Line_Item__c>();

                List<stockTakeWrapper> stockTakeWrapperList = new List<stockTakeWrapper>();
                stockTakeWrapperList = (List<stockTakeWrapper>) JSON.deserialize(stockTakeITemsObj, List<stockTakeWrapper>.class);
                System.debug('stockTakeWrapperList --> '+stockTakeWrapperList);

                for(stockTakeWrapper stockTakeWrapperObj : stockTakeWrapperList){
                    if(stockTakeWrapperObj.stockTakeLineItem.Product__c != null){
                        //stockTakeWrapperObj.stockTakeLineItem.Inventory_Stock__r = null;
                        String Name = 'STLI-'+stockTakeWrapperObj.stockTakeLineItem.Product__r.Name;if(stockTakeWrapperObj.stockTakeLineItem.Stock_Take__c == null) stockTakeWrapperObj.stockTakeLineItem.Stock_Take__c = stockTake.Id;stockTakeWrapperObj.stockTakeLineItem.Name = (Name.length() >= 79) ? Name.substring(0,78) : Name; // added to trim name 80 charsstockTakeWrapperObj.stockTakeLineItem.Adjusted_Quantity__c = (stockTakeWrapperObj.stockTakeLineItem.Variance__c < 0)? (0-stockTakeWrapperObj.stockTakeLineItem.Variance__c) : stockTakeWrapperObj.stockTakeLineItem.Variance__c;
                        System.debug('stli --> '+stockTakeWrapperObj.stockTakeLineItem);
                        stockTakeList2Createlist.add(stockTakeWrapperObj.stockTakeLineItem);
                    }
                }
                system.debug('stockTakeList2Createlist~>'+stockTakeList2Createlist.size());
                List<Stock_Take_Line_Item__c> typedST = new List<Stock_Take_Line_Item__c>();
                if(stockTakeList2Createlist.size()>0 && Schema.sObjectType.Stock_Take_Line_Item__c.fields.Name.isCreateable() && Schema.sObjectType.Stock_Take_Line_Item__c.fields.Name.isUpdateable() && Schema.sObjectType.Stock_Take_Line_Item__c.fields.Adjusted_Quantity__c.isCreateable() && Schema.sObjectType.Stock_Take_Line_Item__c.fields.Adjusted_Quantity__c.isUpdateable() && Schema.sObjectType.Stock_Take_Line_Item__c.fields.Stock_Take__c.isCreateable()){
                   upsert stockTakeList2Createlist;
                   //commented by matheen 604 to 623 just the FLS part on 30/7/25
                //    List<SObject> safeST = FLSHelper.getSafeRecords(
                //         stockTakeList2Createlist,
                //         'Stock_Take_Line_Item__c',
                //         AccessType.UPDATABLE
                //     );
                //     // List<Stock_Take_Line_Item__c> typedST = new List<Stock_Take_Line_Item__c>();
                //     for (SObject s : safeST) {
                //       Stock_Take_Line_Item__c sRecords = (Stock_Take_Line_Item__c)s;
                //       if(!sRecords.getPopulatedFieldsAsMap().containsKey('Stock_Take__c') && stockTake.Id !=null){
                //         sRecords.Stock_Take__c = stockTake.Id;
                //       }
                //       if(!sRecords.getPopulatedFieldsAsMap().containsKey('Inventory_Stock__c') && stockTakeList2Createlist[0].Inventory_Stock__c != null){
                //         sRecords.Inventory_Stock__c = stockTakeList2Createlist[0].Inventory_Stock__c;
                //       }
                //         typedST.add((Stock_Take_Line_Item__c)s);
                //     }
                //     if (!typedST.isEmpty()) {
                //         upsert typedST; // or insert/update as needed
                //     }
                        // matheen commented       System.SObjectAccessDecision securityDecigsr5sionv99 = Security.stripInaccessible(AccessType.UPDATABLE,stockTakeList2Createlist);List<SObject> accessibleVensgrsions  = securityDecigsr5sionv99.getRecords();

                //    if (Schema.sObjectType.Stock_Take_Line_Item__c.isCreateable() && Schema.sObjectType.Stock_Take_Line_Item__c.isUpdateable() &&!accessibleVensgrsions.isEmpty()) {
                //        // Perform the insert operation with the accessible version
                //        upsert accessibleVensgrsions[0];
                //    } else {
                //        // Handle the case where FLS validation fails
                //        // You may log an error, throw an exception, or perform other appropriate actions
                //    }

                } else{ /* no access*/ }

                System.debug('stockTakeList2Createlist~>'+stockTakeList2Createlist);
                for(Integer i=0;i<stockTakeList2Createlist.size();i++){
                    if(stockTakeWrapperList[i].stockInWardList.size() >0){
                        System.debug('stockInWardList size~>'+stockTakeWrapperList[i].stockInWardList.size());
                        system.debug('stockInwardList~>'+stockTakeWrapperList[i].stockInWardList);
                        for(Integer j=0;j<stockTakeWrapperList[i].stockInWardList.size();j++){
                            if(stockTakeWrapperList[i].stockInWardList[j].Product__c != null){
                                //if(stockTakeWrapperList[i].stockInWardList[j].Quantity__c != null && stockTakeWrapperList[i].stockInWardList[j].Quantity__c > 0){
                                stockTakeWrapperList[i].stockInWardList[j].Stock_Take_Line_Item__c = stockTakeList2Createlist[i].Id;
                                stockTakeWrapperList[i].stockInWardList[j].Stock_Take_Line_Item__r = null;
                                stockTakeWrapperList[i].stockInWardList[j].Active__c=true;
                                //stockTakeWrapperList[i].stockInWardList[j].Stock_Take_Line_Item__r = new Stock_Take_Line_Item__c(Name =  stockTakeList2Createlist[i].Name);
                                if(stockTakeWrapperList[i].stockInWardList[j].Location__c == null)stockTakeWrapperList[i].stockInWardList[j].Location__r = null;if(stockTakeWrapperList[i].stockInWardList[j].StorageContainer__c == null)stockTakeWrapperList[i].stockInWardList[j].StorageContainer__r = null;if(stockTakeWrapperList[i].stockInWardList[j].Serial__c == null)stockTakeWrapperList[i].stockInWardList[j].Serial__r = null;if(stockTakeWrapperList[i].stockInWardList[j].Serial__c != null)stockTakeWrapperList[i].stockInWardList[j].Serial__c = stockTakeList2Createlist[i].Serial__c;stockTakeWrapperList[i].stockInWardList[j].Material_Batch_Lot__c = stockTakeList2Createlist[i].Material_Batch_Lot__c;if(stockTakeWrapperList[i].stockInWardList[j].BOM__c == null) stockTakeWrapperList[i].stockInWardList[j].BOM__c= stockTakeList2Createlist[i].Inventory_Stock__r.BOM__c;String name = stockTakeWrapperList[i].stockInWardList[j].Name;
                                system.debug('Name : '+name);
                                stockTakeWrapperList[i].stockInWardList[j].Name = (name.length() >= 80)  ? name.subString(0,78) : name;
                                system.debug('stockTakeWrapperList[i].stockInWardList[j].Name : '+stockTakeWrapperList[i].stockInWardList[j].Name);
                                stockInWardList.add(stockTakeWrapperList[i].stockInWardList[j]);
                                System.debug('stockInWardList~>'+stockInWardList);
                                /*}else{
                                system.debug('inward to del');
                                //delete todo stli if id exists (need confirmation)
                                }*/
                            }
                        }
                    }

                    if(stockTakeWrapperList[i].stockOutWardList.size() >0){for(Integer j=0;j<stockTakeWrapperList[i].stockOutWardList.size();j++){if(stockTakeWrapperList[i].stockOutWardList[j].Product__c != null){
                                // if(stockTakeWrapperList[i].stockOutWardList[j].Quantity__c != null && stockTakeWrapperList[i].stockOutWardList[j].Quantity__c > 0){
                                stockTakeWrapperList[i].stockOutWardList[j].Stock_Take_Line_Item__c = typedST[i].Id;stockTakeWrapperList[i].stockOutWardList[j].Stock_Take_Line_Item__r = null;
                                //stockTakeWrapperList[i].stockOutWardList[j].Stock_Take_Line_Item__r = new Stock_Take_Line_Item__c(Name =  stockTakeList2Createlist[i].Name);
                                if(stockTakeWrapperList[i].stockOutWardList[j].Serial__c == null) stockTakeWrapperList[i].stockOutWardList[j].Serial__r = null;stockTakeWrapperList[i].stockOutWardList[j].Material_Batch_Lot__c = stockTakeList2Createlist[i].Material_Batch_Lot__c;stockTakeWrapperList[i].stockOutWardList[j].Status__c = 'Committed';String name = stockTakeWrapperList[i].stockOutWardList[j].Name;
                                system.debug('Name bfr: '+name.length());
                                stockTakeWrapperList[i].stockOutWardList[j].Name = (name.length() >= 80)  ? name.subString(0,78) : name;
                                system.debug('Name after: '+stockTakeWrapperList[i].stockOutWardList[j].Name.length());
                                stockOutWardList.add(stockTakeWrapperList[i].stockOutWardList[j]);
                                /* }else{
                                    system.debug('outward to del');
                                    //delete todo stli if id exists (need confirmation)
                                } */
                            }
                        }
                    }
                }

                system.debug('stockInWardList~>'+stockInWardList.size());
                // ✅ Step 1: Collect all Stock_Take_Line_Item__c Ids from incoming SILIs
Set<Id> stliIds = new Set<Id>();
for (Stock_Inward_Line_Item__c sili : stockInWardList) {
    if (sili.Stock_Take_Line_Item__c != null) {
        stliIds.add(sili.Stock_Take_Line_Item__c);
    }
}

// ✅ Step 2: Query existing SILIs related to these STLI Ids
Map<String, Stock_Inward_Line_Item__c> existingSILIMap = new Map<String, Stock_Inward_Line_Item__c>();
if (!stliIds.isEmpty()) {
    for (Stock_Inward_Line_Item__c existing : [
        SELECT Id, Stock_Take_Line_Item__c, Product__c, Site_ProductService_InventoryStock__c,
               Serial__c, Material_Batch_Lot__c
        FROM Stock_Inward_Line_Item__c
        WHERE Stock_Take_Line_Item__c IN :stliIds
    ]) {
        String key = existing.Stock_Take_Line_Item__c + '-' +
                     existing.Product__c + '-' +
                     String.valueOf(existing.Site_ProductService_InventoryStock__c) + '-' +
                     String.valueOf(existing.Serial__c) + '-' +
                     String.valueOf(existing.Material_Batch_Lot__c);
        existingSILIMap.put(key, existing);
    }
}

// ✅ Step 3: Deduplicate incoming SILIs using DB data
Map<String, Stock_Inward_Line_Item__c> finalSILIMap = new Map<String, Stock_Inward_Line_Item__c>();
for (Stock_Inward_Line_Item__c sili : stockInWardList) {
    if (String.isBlank(sili.Stock_Take_Line_Item__c) || String.isBlank(sili.Product__c)) {
        continue; // Skip incomplete records
    }

    String key = sili.Stock_Take_Line_Item__c + '-' +
                 sili.Product__c + '-' +
                 String.valueOf(sili.Site_ProductService_InventoryStock__c) + '-' +
                 String.valueOf(sili.Serial__c) + '-' +
                 String.valueOf(sili.Material_Batch_Lot__c);

    if (existingSILIMap.containsKey(key)) {
        // ✅ Update existing record with latest scan values
        Stock_Inward_Line_Item__c updated = sili.clone(false, false, false, false);
        updated.Id = existingSILIMap.get(key).Id;
        finalSILIMap.put(key, updated);
        System.debug('🟢 Updating existing SILI. Id=' + updated.Id + ' | Qty=' + updated.Quantity__c);
    } else {
        // ✅ New entry
        finalSILIMap.put(key, sili);
        System.debug('🆕 New SILI. Product=' + sili.Product__c + ' | Qty=' + sili.Quantity__c);
    }
}

// ✅ Final list to upsert
stockInWardList = finalSILIMap.values();
System.debug('✅ Final deduplicated stockInWardList size: ' + stockInWardList.size());

// // ✅ Perform upsert if permitted
// if (!stockInWardList.isEmpty() &&
//     Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Stock_Take_Line_Item__c.isCreateable() &&
//     Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Stock_Take_Line_Item__c.isUpdateable()) {
//     upsert stockInWardList;
// }

    if(stockInWardList.size()>0 && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Material_Batch_Lot__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Material_Batch_Lot__c.isUpdateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Serial__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Serial__c.isUpdateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.BOM__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.BOM__c.isUpdateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.StorageContainer__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.StorageContainer__c.isUpdateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Location__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Location__c.isUpdateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Stock_Take_Line_Item__c.isCreateable() && Schema.sObjectType.Stock_Inward_Line_Item__c.fields.Stock_Take_Line_Item__c.isUpdateable()){ upsert stockInWardList;
                } else{ /* no access*/ }

                system.debug('stockOutWardList~>'+stockOutWardList.size());
                if(stockOutWardList.size()>0 && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Serial__c.isCreateable() && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Serial__c.isUpdateable() && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Material_Batch_Lot__c.isCreateable() && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Material_Batch_Lot__c.isUpdateable() && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Stock_Take_Line_Item__c.isCreateable() && Schema.sObjectType.Stock_Outward_Line_Item__c.fields.Stock_Take_Line_Item__c.isUpdateable()){ upsert stockOutWardList;
                } else{ /* no access*/ }

                stockTake_Obj.stockTakeWrapperList = stockTakeWrapperList;
            }
            return stockTake_Obj; } catch (Exception e) { System.debug('Exception ~> '+ e.getMessage()+'; at line ~> '+e.getStackTraceString()); throw new AuraHandledException(e.getMessage()+'; at line ~> '+e.getLineNumber()); }
    }
    @AuraEnabled
    global static void DeleteByOutWardById(String recordData){
        Stock_Outward_Line_Item__c  SOLI_2_Delete = (Stock_Outward_Line_Item__c)JSON.deserialize(recordData, Stock_Outward_Line_Item__c.class);
        if(Stock_Outward_Line_Item__c.sObjectType.getDescribe().isDeletable()) { delete SOLI_2_Delete; } else{ /* no access */ }
    }
    
    @AuraEnabled
    global static void DeleteByInWardById(String recordData){
        Stock_Inward_Line_Item__c   SILI_2_Delete = (Stock_Inward_Line_Item__c )JSON.deserialize(recordData, Stock_Inward_Line_Item__c.class);
        if(Stock_Inward_Line_Item__c.sObjectType.getDescribe().isDeletable()) { delete SILI_2_Delete; } else{ /* no access */}
    }

    @AuraEnabled
    global static List<String> getStockOutWardStatus(){
        List<String> options = new List<String>();
        Schema.DescribeFieldResult fieldResult = Stock_Outward_Line_Item__c.Status__c .getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry f: ple) options.add(f.getLabel()); return options;
    }

     @AuraEnabled
    global static List<String> getSTAudit(){
        List<String> options = new List<String>();
        Schema.DescribeFieldResult fieldResult = Stock_Take__c.Audit_Period__c .getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry f: ple) options.add(f.getLabel()); return options;
    }

    @AuraEnabled
    global static List<String> getStockInWardReason(){
        List<String> options = new List<String>();
        Schema.DescribeFieldResult fieldResult = Stock_Inward_Line_Item__c.Reason__c .getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry f: ple) options.add(f.getLabel()); return options;
    }

    // For Stock Take Process End

    @AuraEnabled
    global static List<selectOptions> getStockTakeStatus(){
        List<selectOptions> options = new List<selectOptions>();
        Schema.DescribeFieldResult fieldResult = Stock_Take__c.Status__c .getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry f: ple) options.add(new SelectOptions(f.getLabel(), f.getValue()));
        return options;
    }

    @AuraEnabled
    global static StockTake fetchLocations_Bins(String recordId){
        StockTake stocktake = new StockTake();
        if(String.isNotEmpty(recordId) && recordId instanceof Id){
            Map<Id,Location__c> locationMap = new Map<Id,Location__c>([Select Id,Name FROM Location__c Where Site__c =: recordId]);
            stocktake.locationList = locationMap.values();
            stocktake.LocationsIds = string.valueof(locationMap.keyset());
            Map<Id,StorageContainer__c> binMap = new Map<Id,StorageContainer__c>([Select Id,Name FROM StorageContainer__c Where Site__c =: recordId]);
            stocktake.binList = binMap.values();
            stocktake.BinIds = string.valueof(locationMap.keyset());
        }
        return stocktake;
    }

    @AuraEnabled
    global static List<stockTakeWrapper> fetch_Products(String siteFilter, String locationFilter, Integer offset, Integer RecordLimit){
        List<stockTakeWrapper> stockTakeWrapperList = new List<stockTakeWrapper>();
        /* removed as we are no longer using this method */
        return stockTakeWrapperList;
    }

    @AuraEnabled
    global static List<stockTakeWrapper> getscannedProducts(String scanval,String site,String location){
        List<stockTakeWrapper> stockTakeWrapperList = new List<stockTakeWrapper>();
        Set<Id> pids = new Set<Id>();
        if(scanval != null && scanval != '' && site != null && site != ''){
            Map<Id,Product2> productMap = new Map<Id,Product2>([Select Id, Name, Is_Kit__c, Is_Asset__c, StockKeepingUnit, Barcode__c, Track_Inventory__c, Serialise__c, Lot_Tracked__c, Item_Type__c, ProductCode FROM Product2 Where Barcode__c=:scanval And IsActive = true And Track_Inventory__c = true limit 9999]);pids = productMap.keySet();

            List<Inventory_Stock__c> inventoryStocks = new List<Inventory_Stock__c>(); List<Inventory_Stock__c> newInventoryStocks = new List<Inventory_Stock__c>(); List<Inventory_Stock__c> inventoryStocksRecs = new List<Inventory_Stock__c>();

            String Awaiting = '%Awaiting%';

            String iSFields = UtilClass.selectStarFromSObject('Inventory_Stock__c'); utilClass.FLSCheck(iSFields.split(','),'Inventory_Stock__c');inventoryStocks = Database.query('select ' + String.escapeSingleQuotes(iSFields) + ' , Product__r.StockKeepingUnit, Product__r.Is_Kit__c, Product__r.Barcode__c, Product__r.Is_Asset__c, Fixed_Asset__r.Product__c, Fixed_Asset__r.Serial__c, Location__r.Name, Fixed_Asset__r.Serial__r.Serial_Number__c, Fixed_Asset__r.Name, Fixed_Asset__r.Serial__r.Name, StorageContainer__r.Name, Batch_Lot__r.Name, Serial__r.Name, Serial__r.Serial_Number__c,BOM__r.Name  from Inventory_Stock__c where (Product__c in: pids or Fixed_Asset__r.Product__c in: pids) AND  (Not Name Like :Awaiting)  AND  Number_of_Item_In_Stock__c >= 0 And Warehouse__c  =: site And (Name like : scanval Or Product__r.Name like : scanval Or Product__r.Barcode__c like : scanval  AND Location__c =:location )  Order by CreatedDate Desc Limit 9999 ');

            newInventoryStocks = inventoryStocks;

            for(Inventory_Stock__c  Is :newInventoryStocks){ product2 pro = (Is.Product__c != null)?productMap.get(Is.Product__c):productMap.get(Is.Fixed_Asset__r.Product__c); stockTakeWrapper stockTakeItem = new stockTakeWrapper();  stockTakeItem.stockTakeLineItem = new Stock_Take_Line_Item__c(Inventory_Stock__c  = Is.Id, Inventory_Stock__r = new Inventory_Stock__c( Id=Is.Id, Name = Is.Name, BOM__c=Is.BOM__c,BOM__r = new BOM__c(Id=Is.BOM__c,Name =Is.BOM__r.Name),Location__c = Is.Location__c, Location__r = new Location__c( Id=Is.Location__c, Name =Is.Location__r.Name ), Serial__c = Is.Serial__c, Serial__r = new Serial_Number__c(Id = Is.Serial__c, Name = Is.Serial__r.Name, Serial_Number__c = Is.Serial__r.Serial_Number__c), Batch_Lot__c = Is.Batch_Lot__c, Batch_Lot__r = new Batch__c( Id = Is.Batch_Lot__c, Name = Is.Batch_Lot__r.Name ), StorageContainer__c = Is.StorageContainer__c, StorageContainer__r = new StorageContainer__c( Id=Is.StorageContainer__c, Name=Is.StorageContainer__r.Name ) ), Product__c =pro.Id, Product__r = new product2( Id = pro.Id, Name = pro.Name, StockKeepingUnit = pro.StockKeepingUnit, Barcode__c = pro.Barcode__c, Is_Asset__c = pro.Is_Asset__c, Serialise__c = pro.Serialise__c, Lot_Tracked__c = pro.Lot_Tracked__c ), Serial__c = Is.Serial__c, Material_Batch_Lot__c = Is.Batch_Lot__c, Stock_Available__c = Is.Number_of_Item_In_Stock__c, Stock_In_Hand__c = null, Variance__c = 0.00, Adjusted_Quantity__c = 0.00); stockTakeWrapperList.add(stockTakeItem); }

        }

        return stockTakeWrapperList;
    }

    @AuraEnabled
    global static String SearchScanCode(String scanCode,String selectedsite){
        try{
            JSONGenerator gen = JSON.createGenerator(true);
            gen.writeStartObject();

            if(String.isNotEmpty(scanCode)){
                List<Site__c > sites = new List<Site__c >();
                sites = [SELECT Id,Name FROM Site__c Where Barcode__c =:scanCode ];
                if(sites.size()>0){
                    gen.writeStringField ('Name',sites[0].Name);
                    gen.writeStringField ('step','Site');
                    gen.writeStringField ('Id',sites[0].Id);
                    gen.writeEndObject();
                    return gen.getAsString();
                }
                if(String.isNotEmpty(selectedsite)){ List<Location__c> locations = new List<Location__c>(); locations = [SELECT Id,Name FROM Location__c  Where Barcode__c =:scanCode AND Site__c=:selectedsite]; if(locations.size()>0){ gen.writeStringField ('Name',locations[0].Name); gen.writeStringField ('step','location'); gen.writeStringField ('Id',locations[0].Id); gen.writeEndObject(); return gen.getAsString(); } }

            }
            return null; }catch(Exception e){ System.debug('Exception ~> '+ e.getMessage()+'; at line ~> '+e.getStackTraceString()); throw new AuraHandledException(e.getMessage()+'; at line ~> '+e.getLineNumber()); }
    }

    @AuraEnabled
    global static stockTakeObjWrapper StockTakeDetails(String recordId){
        stockTakeObjWrapper  stockTake_Obj = new stockTakeObjWrapper();
        /* removed as we are no longer using this method */
        return  stockTake_Obj;
    }

    @AuraEnabled
    global static stocksWrapper fetchSortedList(String OrderBy,String SortOrder, String site,String ChId,Integer Show,Integer Offset){
        stocksWrapper sWrap = new stocksWrapper(); String stockFields = UtilClass.selectStarFromSObject('Stock_Take__c'); utilClass.FLSCheck(stockFields.split(','),'Stock_Take__c');
        try{
            List<Employees__c> empList = new List<Employees__c>();
            empList = [Select Id, Name, First_Name__c, Channel__c, Channel__r.Name, Last_Name__c, Employee_User__c, Email__c, Employee_Profiling__c, Company__c, Organisation_Business_Unit__c From Employees__c Where Employee_User__c = : UserInfo.getUserId() Order by CreatedDate Asc Limit 1];

            if(empList.size() > 0) {
                sWrap.Employee = empList[0];
                if(ChId != Null && ChId != '') sWrap.Employee.Channel__c = ChId;
                if(sWrap.Employee.Channel__c != Null){
                    List<Distribution_Channel__c> DistributionChannels = [Select Id, Name, Active__c, Primary__c, Channel__c, Site__c, Site__r.Name From Distribution_Channel__c Where Channel__c = : sWrap.Employee.Channel__c And  Active__c = true And  Site__c != Null Order By Primary__c Desc,Priority__c];
                    if(DistributionChannels.size() > 0) { for(Distribution_Channel__c DC: DistributionChannels) {  sWrap.channelSites.add(new pickOptions(DC.Site__c, DC.Site__r.Name)); } sWrap.selectedSite = DistributionChannels[0].Site__c; }
                    if(site != Null && site != '') sWrap.selectedSite = site;

                }
                String empChannel = sWrap.Employee.Channel__c; String selectedSite = sWrap.selectedSite; List<Stock_Take__c> Stocks = new List<Stock_Take__c>(); List<Stock_Take__c> Recs = new List<Stock_Take__c>();
                String query = 'select '+ String.escapeSingleQuotes(stockFields) +' , Employee__r.Channel__c, Employee__r.Name, Approver__r.Name from Stock_Take__c where (Status__c  =\'Open\') And Line_Item_Count__c > 0 And Channel__c =: empChannel And Site__c =: selectedSite Order by  ';
                query = query + String.escapeSingleQuotes(OrderBy) + ' ' + String.escapeSingleQuotes(SortOrder);
                Stocks = Database.query(query); sWrap.recSize = Stocks.size(); sWrap.PNS = new List<Integer>(); sWrap.show = Show; sWrap.Offset = Offset; Integer ES = sWrap.recSize; Integer j=0;
                while(ES >= sWrap.show){ j++; sWrap.PNS.add(j); ES=ES-sWrap.show; }
                if(ES > 0) sWrap.PNS.add(j+1);
                for(Integer i = 0; i < Stocks.size(); i++){ if(i >= sWrap.Offset+sWrap.show) break; if(i >= sWrap.Offset) Recs.add(Stocks[i]); }

                Stocks = Recs;

                if(Stocks.size() > 0 && sWrap.Offset != 0){ sWrap.startCount = sWrap.Offset + 1; sWrap.endCount = sWrap.Offset + Stocks.size(); sWrap.PageNum = (sWrap.Offset+sWrap.show)/sWrap.show; }
                else if(Stocks.size() > 0 && sWrap.Offset == 0){ sWrap.startCount = 1; sWrap.endCount = Stocks.size(); sWrap.PageNum = 1; }

                if(Stocks.size() > 0) sWrap.StockTakeRecs = Stocks;
            }
       return sWrap; } catch(Exception e){ sWrap.exceptionError = 'Error at fetchSortedList: '+e.getLineNumber()+'  Message : '+e.getMessage(); return sWrap; }


    }

    global class selectOptions {
        @AuraEnabled global String label     { get; set; }
        @AuraEnabled global String value     { get; set; } @AuraEnabled global Boolean selected { get; set; }

        global selectOptions(String lab, string val) { label = lab; value = val; } global selectOptions(String lab, string val, Boolean sel) { label = lab; value = val; selected = sel; }
    }

    global class stockTakeObjWrapper{
        @AuraEnabled
        global List<stockTakeWrapper> stockTakeWrapperList { get; set;  }
        @AuraEnabled
        global Stock_Take__c  stockTake { get; set;  }
        global stockTakeObjWrapper(){
            stockTake = new  Stock_Take__c();
            stockTakeWrapperList = new List<stockTakeWrapper>();
        }
    }

    global class stocksWrapper {
        @AuraEnabled global List<Stock_Take__c> StockTakeRecs                  { get; set; }
        @AuraEnabled global Employees__c Employee                                    { get; set; }
        @AuraEnabled global List<pickOptions> channelSites                           { get; set; }
        @AuraEnabled global String selectedSite                                      { get; set; }
        @AuraEnabled global String ChannelName                                       { get; set; }
        @AuraEnabled global String SiteName                                          { get; set; }
        @AuraEnabled global String exceptionError                                    { get; set; }

        @AuraEnabled global List<Integer> PNS                                        { get; set; }
        @AuraEnabled global Integer startCount                                       { get; set; }
        @AuraEnabled global Integer endCount                                         { get; set; }
        @AuraEnabled global Integer Offset                                           { get; set; }
        @AuraEnabled global Integer recSize                                          { get; set; }
        @AuraEnabled global Integer PageNum                                          { get; set; }
        @AuraEnabled global Integer show                                             { get; set; }

        global stocksWrapper() {
            StockTakeRecs = new List<Stock_Take__c>();
            Employee = new Employees__c();
            channelSites = new List<pickOptions>();
            selectedSite = '';
            ChannelName = '';
            SiteName = '';
            exceptionError = '';

            PNS = new List<Integer>();
            startCount = endCount = Offset = recSize = PageNum = 0;
            show = 25;
        }
    }

    global class defaultWrapper {
        @AuraEnabled global List<stockTakeWrapper> stockTakeWrapperList              { get; set; }
        @AuraEnabled global List<stockTakeWrapper> allstockTakeWrapperList      { get; set; }
        @AuraEnabled global List<stockTakeWrapper> adjustedstockTakeWrapperList      { get; set; }
        @AuraEnabled global Stock_Take__c StockTakeRec                         { get; set; }
        @AuraEnabled global Employees__c Employee                                    { get; set; }
        @AuraEnabled global List<pickOptions> channelSites                           { get; set; }
        @AuraEnabled global List<pickOptions> statusOption                           { get; set; }
        @AuraEnabled global String selectedSite                                      { get; set; }
        @AuraEnabled global String ChannelName                                       { get; set; }
        @AuraEnabled global String SiteName                                          { get; set; }
        @AuraEnabled global String exceptionError                                    { get; set; }

        @AuraEnabled global List<Integer> PNS                                        { get; set; }
        @AuraEnabled global Integer startCount                                       { get; set; }
        @AuraEnabled global Integer endCount                                         { get; set; }
        @AuraEnabled global Integer Offset                                           { get; set; }
        @AuraEnabled global Integer recSize                                          { get; set; }
        @AuraEnabled global Integer PageNum                                          { get; set; }
        @AuraEnabled global Integer show                                             { get; set; }
        @AuraEnabled global Boolean displayStockAddress                         	 { get; set; }
         @AuraEnabled global Boolean showVendorCode									 { get; set; }
        @AuraEnabled global Boolean displayAudit                        			 { get; set; }
        @AuraEnabled global Boolean showProdCode                        { get; set; }
        @AuraEnabled global Boolean showAdjustedQty                     { get; set; }
        @AuraEnabled global Boolean showApprover                        { get; set; }
        @AuraEnabled global List<pickOptions> stockOutwardStatus                        { get; set; }
        @AuraEnabled global List<pickOptions> stockInwardReason                        { get; set; }
        @AuraEnabled global List<pickOptions> stAudit                        { get; set; }


        global defaultWrapper() {
            displayStockAddress = displayAudit = showProdCode = showApprover = showVendorCode = false;
            stockTakeWrapperList = new List<stockTakeWrapper>();
             allstockTakeWrapperList = new List<stockTakeWrapper>();
            adjustedstockTakeWrapperList = new List<stockTakeWrapper>();
            StockTakeRec = new Stock_Take__c();
            Employee = new Employees__c();
            channelSites = new List<pickOptions>();
            statusOption = new List<pickOptions>();
            selectedSite = '';
            ChannelName = '';
            SiteName = '';
            exceptionError = '';
            PNS = new List<Integer>();
            startCount = endCount = Offset = recSize = PageNum = 0;
            show = 25;
            stockOutwardStatus = stockInwardReason = stAudit = new List<pickOptions>();
            showAdjustedQty = true;
        }
    }

    global class stockTakeWrapper{
        @AuraEnabled global Boolean showSelected                                       { get; set; }
        @AuraEnabled global Stock_Take_Line_Item__c stockTakeLineItem            { get; set; }
        @AuraEnabled global List<Stock_Inward_Line_Item__c>  stockInWardList     { get; set; }
        @AuraEnabled global List<Stock_Outward_Line_Item__c>  stockOutWardList   { get; set; }
        @AuraEnabled global Integer recSize                                            { get; set; }
        @AuraEnabled global String stliProdCodeSKU                                       { get; set; }
        @AuraEnabled global String inventoryLocation						{ get; set; }
        @AuraEnabled global Boolean isScanned                                       { get; set; }

        global stockTakeWrapper(){
            showSelected  = true;
            stockTakeLineItem = new Stock_Take_Line_Item__c();
            stockInWardList = new List<Stock_Inward_Line_Item__c>();
            stockOutWardList = new List<Stock_Outward_Line_Item__c>();
            recSize = 0;
            stliProdCodeSKU = '';
            inventoryLocation = '';
            isScanned = false;
        }
    }

    global class pickOptions {
        @AuraEnabled global String value     { get; set; }
        @AuraEnabled global String label     { get; set; } @AuraEnabled global Boolean selected { get; set; }

        global pickOptions(String val, string lab) { value = val; label = lab; } global pickOptions(String val, string lab, Boolean sel) { value = val; label = lab; selected = sel; }
    }
}