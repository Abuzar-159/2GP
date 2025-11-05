global with sharing class InternalStockTransfer {
    
    @AuraEnabled
    global static List<Cart_Putaway_Item__c> getAll(String Site,String destination,Datetime fromdate,Datetime To){
        List<Cart_Putaway_Item__c> cartlist = [Select Id,Name,Cart_Item__r.Cart__r.Name,Cart_Item__r.Product__r.Name,Picked_Quantity__c,Putaway_Quantity__c,Cart_Item__r.From_Location__r.Name,Site__r.Name,To_Location__r.Name,
                                                     Cart_Item__r.Product__r.Lot_Tracked__c,Cart_Item__r.Batch_Lot__c,Cart_Item__r.Product__r.Serialise__c,Cart_Item__r.Serial_Number__c,CreatedDate,
                                                     Cart_Item__r.Batch_Lot__r.Name,Cart_Item__r.Serial_Number__r.Name from Cart_Putaway_Item__c 
                                                     where Site__c =:destination and Cart_Item__r.Cart__r.Site__c =:Site and CreatedDate >= :fromdate and CreatedDate < :To Order By CreatedDate ASC];
        if(cartlist.size() > 0)  return  cartlist; else return null;
    } 
    
    @AuraEnabled 
    global static String searchBarcode1(String bcode,String SiteId,String LocId ,String step,String cartPickedItem){
        
        /*-----searchBarcode-----*/
        Cart_Picked_Item__c  PickedItem = new Cart_Picked_Item__c();
        
        if(String.isNotBlank(cartPickedItem))  PickedItem =(Cart_Picked_Item__c)JSON.deserialize(cartPickedItem, Cart_Picked_Item__c.class); 
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        if(String.isNotEmpty(bcode) && String.isNotEmpty(SiteId)) bcode = bcode.trim();
      
       
            List<Location__c> locList = new List<Location__c>();
            List<Inventory_Stock__c> InventoryStocks = new List<Inventory_Stock__c>();
            locList = [SELECT Id,Name,Barcode__c FROM Location__c  Where Barcode__c =:bcode AND Site__c =:SiteId ]; 
        	Id LocationId = locList[0].Id;
        	
            if(locList.size()>0){ 
                InventoryStocks = [SELECT Id,Name,Product__c,Warehouse__c,Location__c FROM Inventory_Stock__c  Where  Location__c =:LocationId AND Warehouse__c =:SiteId];
                
                PickedItem.From_Location__c  = locList[0].Id;
                PickedItem.From_Location__r =  new Location__c(Id = locList[0].Id,Name = locList[0].Name,Barcode__c = locList[0].Barcode__c ); 
                PickedItem.Product__c = InventoryStocks[0].Product__c;
                return JSON.serialize(PickedItem);
                
            }
        
        	String qryFilter = '';
            Boolean isAsset = false;
            Boolean isSerialised = false;
            String prodId = '';
            String assetid = '';
            List<Serial_Number__c > serialList = new List<Serial_Number__c >();
            List<Batch__c  > batchList = new List<Batch__c  >();
            serialList = [SELECT Id,Name,Product__c,Asset__c,Available__c,Serial_Number__c  FROM Serial_Number__c   Where (Serial_Number__c  =:bcode or Name =:bcode)  AND Available__c = true];  //AND Warehouse__c  =:SiteId
            if(serialList.size()>0){
                isSerialised = true;
                if(serialList[0].Asset__c != null){ assetid=serialList[0].Asset__c ;  qryFilter = 'AND Fixed_Asset__c =:serialList[0].Asset__c'; 
                                                         isAsset = true; }
                else { prodId = serialList[0].Product__c; qryFilter = 'AND Product__c =:serialList[0].Product__c'; 
                     } 
                return JSON.serialize(PickedItem);
            }
            
        	/*else{
            String qryFilter = '';
            Boolean isAsset = false;
            Boolean isSerialised = false;
            String prodId = '';
            String assetid = '';
            List<Serial_Number__c > serialList = new List<Serial_Number__c >();
            List<Batch__c  > batchList = new List<Batch__c  >();
            serialList = [SELECT Id,Name,Product__c,Asset__c,Available__c,Serial_Number__c  FROM Serial_Number__c   Where (Serial_Number__c  =:bcode or Name =:bcode)  AND Available__c = true];  //AND Warehouse__c  =:SiteId
            if(serialList.size()>0){
                isSerialised = true;
                if(serialList[0].Asset__c != null){ assetid=serialList[0].Asset__c ;  qryFilter = 'AND Fixed_Asset__c =:serialList[0].Asset__c'; 
                                                         isAsset = true; }
                else { prodId = serialList[0].Product__c; qryFilter = 'AND Product__c =:serialList[0].Product__c'; 
                     } 
            }else{
                
                batchList = [SELECT Id,Name,Product__c,Asset__c   FROM Batch__c  Where Name   =:bcode];  
                
                if(batchList.size()>0){ if(batchList[0].Asset__c != null){   assetid= batchList[0].Asset__c; qryFilter = 'AND Fixed_Asset__c =:assetid'; isAsset = true; } else { prodId= batchList[0].Product__c;qryFilter = 'AND Product__c =:prodId';} }
                else{ gen.writeStringField ('Error','No Serial/Batch Found!'); gen.writeStringField ('step','serialcode'); gen.writeEndObject(); return gen.getAsString(); }
                
            } 
            List<Inventory_Stock__c> stockList = new List<Inventory_Stock__c>();
            if(String.isNotEmpty(LocId))qryFilter += ' AND Location__c =:LocId';
            stockList = Database.query('SELECT Id,Name,Product__c,Product__r.Name,Product__r.Id,Product__r.StockKeepingUnit,Product__r.Serialise__c, Product__r.Is_Asset__c,Fixed_Asset__c,Fixed_Asset__r.Id,Fixed_Asset__r.Name,Fixed_Asset__r.Serial__c,Fixed_Asset__r.Serial__r.Id,Fixed_Asset__r.Serial__r.Name,Fixed_Asset__r.Serial__r.Serial_Number__c ,Location__r.Name , Number_of_Item_In_Stock__c, StorageContainer__c,Warehouse__c, Location__c,StorageContainer__r.Name, Batch_Lot__c , Batch_Lot__r.Id, Batch_Lot__r.Name FROM Inventory_Stock__c  WHERE  Number_of_Item_In_Stock__c > 0.00 AND Warehouse__c =:siteId '+qryFilter); //AND (Product__c =: prodId Or Fixed_Asset__c=:assetid Or Location__c =:LocId ) ');
            system.debug('stockList Qry'+ qryFilter);
            if(stockList.size()>0){
                PickedItem.Quantity__c = 1.00; Inventory_Stock__c stock =  stockList[0]; PickedItem.Inventory_Stock__c =stockList[0].Id; PickedItem.Inventory_Stock__r = new Inventory_Stock__c(Id = stockList[0].Id,Number_of_Sample_Items_Checked_In__c  = stockList[0].Number_of_Item_In_Stock__c);
                
                If(isSerialised){
                    
                    PickedItem.Serial_Number__c = serialList[0].Id;  PickedItem.Serial_Number__r = new Serial_Number__c(Id= serialList[0].Id,Name = serialList[0].Name,Serial_Number__c = serialList[0].Serial_Number__c);
                    PickedItem.Name = PickedItem.Serial_Number__r.Name;
                    if(isAsset){
                        PickedItem.Fixed_Asset__c = stockList[0].Fixed_Asset__c; PickedItem.Fixed_Asset__r = new Asset__c(Id =stockList[0].Fixed_Asset__c,Name = stockList[0].Fixed_Asset__r.Name);
                    }
                    else{ 
                        PickedItem.Product__c = stockList[0].Product__c; PickedItem.Product__r = new Product2(Id =stockList[0].Product__c,Name = stockList[0].Product__r.Name,Is_Asset__c = stockList[0].Product__r.Is_Asset__c);
                    }   
                }else{ 
                    pickedItem.Batch_Lot__c = batchList[0].Id;  pickedItem.Batch_Lot__r = new Batch__c(Id = batchList[0].Id,Name = batchList[0].Name);   
                    //PickedItem.Quantity__c = 1.00;
                    PickedItem.Product__c = stockList[0].Product__c; PickedItem.Product__r = new Product2(Id =stockList[0].Product__c,Name = stockList[0].Product__r.Name); PickedItem.Name = PickedItem.Batch_Lot__r.Name;
                }     
                return JSON.serialize(PickedItem);
            }else{ gen.writeStringField ('Error','No stock Found!'); gen.writeStringField ('step','serialcode'); gen.writeEndObject(); return gen.getAsString(); }
            
        }   */     
		return JSON.serialize(PickedItem);        
    }
    
    @AuraEnabled
    global static String searchLocation(String bcode, String SiteId){
        if (String.isNotEmpty(bcode) && String.isNotEmpty(SiteId)) {
            bcode = bcode.trim();
            Location__c locList = [SELECT Id, Name, Barcode__c FROM Location__c WHERE Barcode__c = :bcode AND Site__c = :SiteId LIMIT 1];
            return locList.Id;
        }
        return null;
    }
    
    @AuraEnabled
    global static wrapper_Location_products searchBarcode(String bcode, String SiteId, String LocId, String step, String cartPickedItem) {
        
        wrapper_Location_products wrapperItems = new wrapper_Location_products();
        
        if (String.isNotEmpty(bcode) && String.isNotEmpty(SiteId)) {
            bcode = bcode.trim();
            List<Location__c> locList = [SELECT Id, Name, Barcode__c FROM Location__c WHERE Barcode__c = :bcode AND Site__c = :SiteId LIMIT 1];
            List<Cart_Picked_Item__c> pickedItemList = new List<Cart_Picked_Item__c>();

            if (locList.Size()>0) {
                Id LocationId = locList[0].Id;
                Cart_Picked_Item__c pickedItem1 = new Cart_Picked_Item__c();
                if(cartPickedItem != null && cartPickedItem != ''){
                 pickedItem1 = (Cart_Picked_Item__c) JSON.deserialize(cartPickedItem,Cart_Picked_Item__c.class);
                
                }
                Id prodId = pickedItem1.Product__c;
                Id BatchId = pickedItem1.Batch_Lot__c;
                Id SerialId = pickedItem1.Serial_Number__c; 
                if(prodId != null){
                    pickedItem1.From_Location__c = LocationId;
                    system.debug('pickedItem1 : '+pickedItem1);
                    InvWrap invwrp = fetchProductSiteInvStock(prodId,SiteId,LocationId,BatchId,SerialId);
                    pickedItemList.add(pickedItem1);
                    integer j=0;
                    wrapper_PickedItem1 wrappicked = new wrapper_PickedItem1();
                    wrappicked.cpi = pickedItem1;
                    wrappicked.index = j++;
                    wrappicked.invdetails = invwrp;
                    wrapperItems.PickedItemWrapList.add(wrappicked);
                   return wrapperItems;
                }
              /*  List<Inventory_Stock__c> InventoryStocks = [SELECT Id, Name, Product__c, Warehouse__c, Location__c FROM Inventory_Stock__c WHERE Location__c = :LocationId AND Warehouse__c = :SiteId];
                List<Cart_Picked_Item__c> pickedItemList = new List<Cart_Picked_Item__c>();
                
                for (Integer i = 0; i < InventoryStocks.size(); i++) {
                    Cart_Picked_Item__c pickedItem1 = new Cart_Picked_Item__c();
                    pickedItem1.From_Location__c = LocationId;
                    pickedItem1.Product__c = InventoryStocks[i].Product__c;
                    pickedItemList.add(pickedItem1);
                }
                if (!InventoryStocks.isEmpty()) {
                    Integer j = 0;
                    for(Cart_Picked_Item__c cpi:pickedItemList){
                        wrapper_PickedItem1 wrappicked = new wrapper_PickedItem1();
                        wrappicked.cpi = cpi;
                        wrappicked.index = j++;
                        wrapperItems.PickedItemWrapList.add(wrappicked);
                    } 
                    
                    system.debug('inside wrapperItems:'+wrapperItems);
                    return wrapperItems;
                    //return JSON.serialize(wrapperItems);
                }*/
            }
            
            List<Product2> ProductList = [SELECT Id, Name, Barcode__c FROM Product2 WHERE Name = :bcode OR ProductCode = :bcode OR Barcode__c= :bcode Limit 1];if(ProductList.size() > 0){		Id prodId = ProductList[0].Id;		if(prodId != null){		Cart_Picked_Item__c pickedItem1 = new Cart_Picked_Item__c();		pickedItem1.Product__c = prodId;		InvWrap invwrp = fetchProductSiteInvStock(prodId,SiteId,LocId,'','');		pickedItemList.add(pickedItem1);		integer j=0;	wrapper_PickedItem1 wrappicked = new wrapper_PickedItem1();		wrappicked.cpi = pickedItem1;		wrappicked.index = j++;		wrappicked.invdetails = invwrp;		wrapperItems.PickedItemWrapList.add(wrappicked);		return wrapperItems;
                }
                
            }
            
            
			List<Batch__c> BacthList = [SELECT Id, Name, Barcode__c, Product__c FROM Batch__c WHERE (Name = :bcode OR Barcode__c= :bcode) And Available_Quantity__c > 0 And Expired__c=false Limit 1];			if(BacthList.size() > 0){		Id prodId = BacthList[0].Product__c;		Id BatchId = BacthList[0].Id;		if(prodId != null){		Cart_Picked_Item__c pickedItem1 = new Cart_Picked_Item__c();		pickedItem1.Product__c = prodId;		pickedItem1.Batch_Lot__c = BatchId;		InvWrap invwrp = fetchProductSiteInvStock(prodId,SiteId,LocId,BatchId,'');		pickedItemList.add(pickedItem1);		integer j=0;		wrapper_PickedItem1 wrappicked = new wrapper_PickedItem1();		wrappicked.cpi = pickedItem1;		wrappicked.index = j++;		wrappicked.invdetails = invwrp;		wrapperItems.PickedItemWrapList.add(wrappicked);		return wrapperItems;
                }
                /*Cart_Picked_Item__c pickedItem1 = new Cart_Picked_Item__c();
                pickedItem1.Product__c = prodId;
                pickedItem1.Batch_Lot__c = BatchId;
                //pickedItemList.add(pickedItem1);
                integer j=0;
                wrapper_PickedItem1 wrappicked = new wrapper_PickedItem1();
                wrappicked.cpi = pickedItem1;
                wrappicked.index = j++;
                wrapperItems.PickedItemWrapList.add(wrappicked);
                return wrapperItems;*/
            }            
            
            List<Serial_Number__c> SerailList = [SELECT Id, Name, Barcode__c,Material_Batch_Lot__c, Product__c FROM Serial_Number__c WHERE (Name = :bcode OR Barcode__c= :bcode) And Available__c=true Limit 1];			if(SerailList.size() > 0){		Id prodId = SerailList[0].Product__c;		Id BatchId = SerailList[0].Material_Batch_Lot__c;		Id SerialId = SerailList[0].Id;		if(prodId != null){		Cart_Picked_Item__c pickedItem1 = new Cart_Picked_Item__c();		pickedItem1.Product__c = prodId;			pickedItem1.Batch_Lot__c = BatchId;			pickedItem1.Serial_Number__c = SerialId;		InvWrap invwrp = fetchProductSiteInvStock(prodId,SiteId,LocId,BatchId,SerialId);			pickedItemList.add(pickedItem1);		integer j=0;		wrapper_PickedItem1 wrappicked = new wrapper_PickedItem1();		wrappicked.cpi = pickedItem1;		wrappicked.index = j++;			wrappicked.invdetails = invwrp;			wrapperItems.PickedItemWrapList.add(wrappicked);			return wrapperItems;
                }

               /* Cart_Picked_Item__c pickedItem1 = new Cart_Picked_Item__c();
                pickedItem1.Product__c = prodId;
                pickedItem1.Batch_Lot__c = BatchId;
                pickedItem1.Serial_Number__c = SerialId;
                //pickedItemList.add(pickedItem1);
                integer j=0;
                wrapper_PickedItem1 wrappicked = new wrapper_PickedItem1();
                wrappicked.cpi = pickedItem1;
                wrappicked.index = j++;
                wrapperItems.PickedItemWrapList.add(wrappicked);
                return wrapperItems;*/
            }
            
        }
        wrapperItems.errMsg = 'No Products/batch/Serial avaialble with barcode : '+bcode;			return wrapperItems;
    }

    global class wrapper_PickedItem1{
        @AuraEnabled 
        global Integer index { get; set; }
        @AuraEnabled 
        global Cart_Picked_Item__c cpi { get; set; }
        @AuraEnabled 
        global InvWrap invdetails { get; set; }
        global wrapper_PickedItem1(){
            cpi = new Cart_Picked_Item__c();
            index = 0;
            invdetails = new InvWrap();
        }
    }
    
    
    
    

    
    global class wrapper_Location_products{
        
        @AuraEnabled 
        global List<wrapper_PickedItem1> PickedItemWrapList { get; set; }
        @AuraEnabled 
        global string errMsg { get; set; }
        global wrapper_Location_products(){
            PickedItemWrapList = new List<wrapper_PickedItem1>();
            errMsg = '';
        }
    }
    @AuraEnabled
    global static Site__c searchwarehouse(String bcode){
        List<Site__c> searchList = new List<Site__c>();
        searchList  = [Select Id,Name FROM Site__c where Barcode__c =:bcode.trim()];
        
        if(searchList.size()>0) return searchList[0]; else return null;
        
    }
    
    @AuraEnabled
    global static Cart__c createCart(String cart1) {
        Cart__c cart = (Cart__c) JSON.deserialize(cart1, Cart__c.class); cart.Active__c=true;
        if (cart != null) {
            if (Schema.SObjectType.Cart__c.isCreateable() && Schema.SObjectType.Cart__c.isUpdateable()) { upsert cart; } else{ }
        }
        return cart;
    }
    
    @AuraEnabled
    global static list < Cart__c > getCartDetails() {
        List < Cart__c > cart;
        cart = [select id, name, Employee__c, Employee__r.Name, Site__c, Account__c, Account__r.Name, Cart__c, Channel__c, CreatedDate
                from Cart__c where Active__c=true
               ];
        return cart;
    }
    
    
    @AuraEnabled
    global static list < Cart_Picked_Item__c > getCartItemDetails(String cartId) {
        List < Cart_Picked_Item__c > cartInfo;
        cartInfo = [select id, name, Cart__c, Product__r.Name, Product__r.Picture__c, Quantity__c,
                    From_Location__c, From_Location__r.Name, Product__r.Serialise__c, Product__r.Lot_Tracked__c
                    from Cart_Picked_Item__c where Cart__c =: cartId
                   ];
        return cartInfo;
    }
    
    @AuraEnabled
    global static List<Cart_Putaway_Item__c> createCartputawayItem(String cartId) {
        /*inside createCartputawayItem :'+cartId)*/
        List<Cart_Putaway_Item__c> listofputawayItems = new List<Cart_Putaway_Item__c>();
        if(String.isNotEmpty(cartId)){
            for(Cart_Picked_Item__c CartPickedItem : [SELECT Id, Name,From_Location__c,Picked_Quantity__c ,From_Location__r.Name ,Quantity__c , Cart__c, Batch_Lot__c, Product__c,Serial_Number__r.Id,Serial_Number__r.Name, 
                                                            Serial_Number__c, Product__r.Id,Product__r.Name,Product__r.Serialise__c ,Total_Putaway_Quantity__c,Product__r.Is_Asset__c,Batch_Lot__r.Id,Batch_Lot__r.Name,  
                                                            Product__r.Lot_Tracked__c, Fixed_Asset__c, Fixed_Asset__r.Name, Inventory_Stock__c , Inventory_Stock__r.Name, Inventory_Stock__r.Number_of_Item_In_Stock__c,Available_Stock__c,Remaining_Quantity__c from Cart_Picked_Item__c  
                                                            where Cart__c  =: cartId And Remaining_Quantity__c  > 0]){ 
                                                                Cart_Putaway_Item__c putawayItems = new Cart_Putaway_Item__c(Name = CartPickedItem.Name,Cart_Item__c = CartPickedItem.id,To_Location__c=null,Putaway_Quantity__c= CartPickedItem.Remaining_Quantity__c);
                                                                
                                                                putawayItems.Cart_Item__r = new Cart_Picked_Item__c(Id=CartPickedItem.id,Name = CartPickedItem.Name,Quantity__c = CartPickedItem.Remaining_Quantity__c,Product__c = CartPickedItem.Product__c,Product__r = new Product2(Id =CartPickedItem.Product__c,Name = CartPickedItem.Product__r.Name), Fixed_Asset__c = CartPickedItem.Fixed_Asset__c, Fixed_Asset__r = new Asset__c(Id = CartPickedItem.Fixed_Asset__c,Name = CartPickedItem.Fixed_Asset__r.Name), Serial_Number__c = CartPickedItem.Serial_Number__c, Serial_Number__r = new Serial_Number__c(Id = CartPickedItem.Serial_Number__c, Name = CartPickedItem.Serial_Number__r.Name), Batch_Lot__c = CartPickedItem.Batch_Lot__c, Batch_Lot__r = new Batch__c(Id = CartPickedItem.Batch_Lot__c, Name = CartPickedItem.Batch_Lot__r.Name));
                                                                
                                                                listofputawayItems.add(putawayItems);
                                                            }                  
        }   
        return listofputawayItems;
    }
    
    @AuraEnabled
    global static void saveCartputawayItem(String items,String siteId){
        List<Cart_Putaway_Item__c> listofputawayItems = new List<Cart_Putaway_Item__c>();
        
        listofputawayItems = (List<Cart_Putaway_Item__c>) JSON.deserialize(items, List<Cart_Putaway_Item__c>.class);
        if(listofputawayItems.size()>0 && Schema.sObjectType.Cart_Putaway_Item__c.isCreateable() && Schema.sObjectType.Cart_Putaway_Item__c.isUpdateable()) { upsert listofputawayItems; } else{ }
    }
    
    //prodChange cartPickItem
    @AuraEnabled
    global static Product2 fetchProductDetails(String currProdId){
        Product2 currProduct = [SELECT Id, Name, Lot_Tracked__c, Serialise__c FROM Product2 WHERE Id =: currProdId LIMIT 1];
        return currProduct;
    }
    
    @AuraEnabled
    global static InvWrap fetchProductSiteInvStock(String currProdId,String site,String fromLocation,String batch,String serial){
        try{
            //New Code added by Arshad 29/05/2023
            Product2 prod = new Product2();
            InvWrap wr=new InvWrap();
            String iSFields = UtilClass.selectStarFromSObject('Inventory_Stock__c');
            utilClass.FLSCheck(iSFields.split(','),'Inventory_Stock__c');
            List<Inventory_Stock__c> productInventories = new List<Inventory_Stock__c>();
            
            List<Inventory_Stock__c> AllProductInventories = new List<Inventory_Stock__c>();
            List<Inventory_Stock__c> SingleProductInventories = new List<Inventory_Stock__c>();
            Set<String> availLocIds = new Set<String>();
            Set<String> availBatchIds = new Set<String>();
            Set<String> availSerialIds = new Set<String>();
            
            if(String.isNotEmpty(currProdId)){
                List<Product2> prolist = [Select Id, Name, Lot_Tracked__c, Serialise__c from product2 where Id =:currProdId Limit 1];
                if(prolist.size() > 0){
                    prod = prolist[0];
                    String prodId = prod.Id;
                    if(prod.Serialise__c) wr.isSerial = true;
                    if(prod.Lot_Tracked__c) wr.isBatch = true;
                    
                    system.debug('prodId~>'+prodId);
                    system.debug('site~>'+site);
                    system.debug('fromLocation~>'+fromLocation);
                    system.debug('batch~>'+batch);
                    system.debug('serial~>'+serial);
                    
                    system.debug('wr.isBatch~>'+wr.isBatch);
                    system.debug('wr.isSerial~>'+wr.isSerial);
                                                                                                                     //(Number_of_Item_In_Stock__c > 0 OR (Number_of_Item_In_Stock__c < 0 or Name=\'Serial Stock Holder\'))
                    String invqry = 'select ' + String.escapeSingleQuotes(iSFields) + '  from Inventory_Stock__c where Number_of_Item_In_Stock__c > 0  AND Active__c = true AND Warehouse__c != null AND Product__c != null AND Product__r.IsActive = true And Product__r.Track_Inventory__c = true AND Product__c =: prodId ';
                    System.debug('invqry--'+invqry);
                    
                    if(String.isNotEmpty(site)) invqry += ' AND Warehouse__c =: site ';
                    if(String.isNotEmpty(fromLocation)){
                        if(String.isNotEmpty(site)) invqry += ' AND Location__c =: fromLocation AND Location__r.Site__c =: site ';
                        else invqry += ' AND Location__c =: fromLocation ';
                    }
                    //else invqry += ' AND Location__c = null ';
                    
                    if(String.isNotEmpty(batch)) invqry += ' AND Batch_Lot__c =: batch ';
                    if(String.isNotEmpty(serial)) invqry += ' AND Serial__c =: serial ';
                    if(wr.isBatch) invqry += ' AND Batch_Lot__c != null AND Batch_Lot__r.Expired__c = false AND Batch_Lot__r.Available_Quantity__c > 0 AND Batch_Lot__r.Product__c =: prodId ';
                    if(wr.isSerial) invqry += ' AND Serial__c != null And Serial__r.Expired__c = false AND Serial__r.Product__c =: prodId AND Serial__r.Available__c = true ';
                    
                    invqry += 'Order By Number_of_Item_In_Stock__c,CreatedDate DESC ';
                    //if(wr.isSerial) invqry += ' LIMIT 1 '; 
                    invqry += ' LIMIT 9000 ';
                    AllProductInventories = Database.query(invqry);
                    
                                                                                                         // (Number_of_Item_In_Stock__c > 0 OR (Number_of_Item_In_Stock__c < 0 or Name=\'Serial Stock Holder\'))
                    invqry = 'select ' + String.escapeSingleQuotes(iSFields) + '  from Inventory_Stock__c where Number_of_Item_In_Stock__c > 0  AND Active__c = true AND Warehouse__c != null AND Product__c != null AND Product__r.IsActive = true And Product__r.Track_Inventory__c = true AND Product__c =: prodId ';
                    
                    if(String.isNotEmpty(site)) invqry += ' AND Warehouse__c =: site ';
                    if(String.isNotEmpty(fromLocation)){ if(String.isNotEmpty(site)) invqry += ' AND Location__c =: fromLocation AND Location__r.Site__c =: site '; else invqry += ' AND Location__c =: fromLocation '; }
                    else invqry += ' AND Location__c = null ';
                    
                   // if(String.isNotEmpty(batch)){ invqry += ' AND Batch_Lot__c =: batch '; }else if(!wr.isBatch){ invqry += ' AND Batch_Lot__c = null ';}
                   if(String.isNotEmpty(batch)) invqry += ' AND Batch_Lot__c =: batch '; else if (wr.isBatch) {} else invqry += ' AND Batch_Lot__c = null ';// added by matheen for GIIH-286 on 21/8/25
                   if(String.isNotEmpty(serial)) invqry += ' AND Serial__c =: serial '; else if (wr.isSerial) {} else invqry += ' AND Serial__c = null ';
                    
                    invqry += 'Order By Number_of_Item_In_Stock__c,CreatedDate DESC ';
                    // invqry += ' LIMIT 1';
                    System.debug('Inventory Stock Query for Single Product~>'+invqry);
                    SingleProductInventories = Database.query(invqry);
                }
            }
            
            system.debug('SingleProductInventories.size()~>'+SingleProductInventories.size());
            system.debug('AllProductInventories.size()~>'+AllProductInventories.size());
            
            Decimal totalQuantity = 0;
            
            //added by abuzar on 06-10-2025

            if (!wr.isSerial) { // Use the AllProductInventories for total quantity if not serial tracked
    totalQuantity = 0; // Reset total quantity calculation
    for(Inventory_Stock__c IS : AllProductInventories) { 				
        if(IS.Number_of_Item_In_Stock__c > 0) {
            totalQuantity += IS.Number_of_Item_In_Stock__c;
        }
    }
}


            if(AllProductInventories.size() > 0){
                
                for(Inventory_Stock__c IS : AllProductInventories) { 				
                    if(IS.Location__c != null){ availLocIds.add(IS.Location__c); } 			
                    if(IS.Batch_Lot__c != null){ availBatchIds.add(IS.Batch_Lot__c); } 			
                    if (IS.Serial__c != null) { 
                        if (String.isBlank(fromLocation) && IS.Location__c == null) {
                            availSerialIds.add(IS.Serial__c); 
                        }else if (String.isNotBlank(fromLocation) && IS.Location__c == fromLocation) {
                            availSerialIds.add(IS.Serial__c); 
                        }
                    }

                    if (wr.isSerial) {
                        if (String.isBlank(fromLocation) && IS.Location__c == null) {
                            totalQuantity += IS.Number_of_Item_In_Stock__c;
                        }
                        else if (String.isNotBlank(fromLocation) && IS.Location__c == fromLocation) {
                            totalQuantity += IS.Number_of_Item_In_Stock__c;
                        }
                    } 
                }
                System.debug('availSerialIds----'+availSerialIds.size());
                System.debug('total quanityt---'+totalQuantity);
                wr.totalQuantity = totalQuantity;
            }
            //commented out by Abuzar on 06-10-2025
            
            // if (SingleProductInventories.size() > 0) {
            //     wr.inventory = SingleProductInventories[0].Id; 			if(wr.isSerial && wr.isBatch) wr.batchId = SingleProductInventories[0].Batch_Lot__c;
            //     system.debug('wr.inventory~>'+wr.inventory);
                
            //     //for lookups options
                
             		
            //  if(wr.isSerial){ /*totalQuantity += SingleProductInventories[0].Number_of_Item_In_Stock__c;*/ }		else{ for(Inventory_Stock__c IS : SingleProductInventories) { if(IS.Number_of_Item_In_Stock__c > 0) totalQuantity += IS.Number_of_Item_In_Stock__c; } }
                
            //     wr.totalQuantity = totalQuantity;
            // }else{ wr.totalQuantity=0; }

            // Replace the above block with a simpler one after calculating totalQuantity

            //added by abuzar on 06-10-2025
            if (SingleProductInventories.size() > 0) {
    wr.inventory = SingleProductInventories[0].Id; 			
    if(wr.isSerial && wr.isBatch) wr.batchId = SingleProductInventories[0].Batch_Lot__c;
}
wr.totalQuantity = totalQuantity;
            
            wr.availLocIds = availLocIds;
            wr.availBatchIds = availBatchIds;
            wr.availSerialIds = availSerialIds;
            system.debug('wr.totalQuantity~>'+wr.totalQuantity);
            system.debug('wr.availLocIds~>'+wr.availLocIds);
            system.debug('wr.availBatchIds~>'+wr.availBatchIds);
            system.debug('wr.availSerialIds~>'+wr.availSerialIds);
            //New Code added by Arshad 29/05/2023
            
            /*
            InvWrap wr=new InvWrap();
            boolean isbatchAndserial = false;

            if(currProdId != null || currProdId != ''){
            List<Product2> prolist = [Select Id, Name, Lot_Tracked__c, Serialise__c from product2 where Id =:currProdId Limit 1];
            if(prolist.size() > 0){
            Product2 pro = prolist[0]; //new Product2();
            if(pro.Lot_Tracked__c && pro.Serialise__c){ wr.isSerial=true; isbatchAndserial = true; }
            else if(pro.Serialise__c) wr.isSerial=true;
            else if(pro.Lot_Tracked__c) wr.isBatch=true;
            else{ wr.isBatch=false;wr.isSerial=false; }
            }
            }

            List<Inventory_Stock__c> productInventories=new List<Inventory_Stock__c>();
            if(site != null || site != ''){
            if(wr.isSerial && isbatchAndserial && fromLocation == ''){ wr.qno=13; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0 AND Warehouse__c =:site  AND Location__c =:null AND Batch_Lot__c !=null and Serial__c != null Order By CreatedDate DESC Limit 1]; }
            else if(fromLocation != '' && batch !=''){ wr.qno=1; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0 AND Warehouse__c =:site  AND Location__c =:fromLocation AND Batch_Lot__c =:batch Order By CreatedDate DESC Limit 1]; }
            else if(fromLocation != '' && serial !=''){ wr.qno=2; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0 AND Warehouse__c =:site  AND Location__c =:fromLocation AND Serial__c=:serial Order By CreatedDate DESC Limit 1]; }
            else if(fromLocation == '' && batch !=''){ wr.qno=3; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0 AND Warehouse__c =:site  AND Location__c =null AND Batch_Lot__c =:batch Order By CreatedDate DESC Limit 1]; }
            else if(fromLocation == '' && serial !=''){ wr.qno=4; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0 AND Warehouse__c =:site  AND Location__c =null AND Serial__c=:serial Order By CreatedDate DESC Limit 1]; }
            else if(fromLocation != '' && batch =='' && serial ==''){ wr.qno=5; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0 AND Warehouse__c =:site  AND Location__c =:fromLocation AND Batch_Lot__c = null AND Serial__c = null Limit 1]; }
            else if(fromLocation == '' && batch =='' && serial ==''){ wr.qno=6; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0 AND Warehouse__c =:site  AND Location__c =null AND Batch_Lot__c = null AND Serial__c = null Limit 1]; }
            }
            //else if(fromLocation == '' && (batch !='' || serial !='')) {wr.qno=5; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0 AND Warehouse__c =:site  AND Location__c =null AND (Batch_Lot__c =:batch OR Serial__c=:serial)];}
            if(site == null || site == ''){
            if(fromLocation != '' && batch !=''){wr.qno=7; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0   AND Location__c =:fromLocation AND Batch_Lot__c =:batch Order by Number_of_Item_In_Stock__c ASC Limit 1 ];}
            else if(fromLocation != '' && serial !=''){wr.qno=8; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0   AND Location__c =:fromLocation AND Serial__c=:serial Order by Number_of_Item_In_Stock__c ASC Limit 1];}
            else if(fromLocation == '' && batch !=''){wr.qno=9; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0    AND Location__c =null AND Batch_Lot__c =:batch Order by Number_of_Item_In_Stock__c ASC Limit 1];}
            else if(fromLocation == '' && serial !=''){wr.qno=10; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0    AND Location__c =null AND Serial__c=:serial Order by Number_of_Item_In_Stock__c ASC Limit 1];}

            else if(fromLocation != '' && batch =='' && serial ==''){wr.qno=11; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0   AND Location__c =:fromLocation AND Batch_Lot__c =null AND Serial__c=null Order by Number_of_Item_In_Stock__c ASC Limit 1];}
            else if(fromLocation == '' && batch =='' && serial ==''){wr.qno=12; productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0   AND Location__c =null AND Batch_Lot__c =null AND Serial__c=null Order by Number_of_Item_In_Stock__c ASC Limit 1];}

            }
            if (productInventories.size()>0) {
            Decimal totalQuantity = 0; 
            for(Inventory_Stock__c IS : productInventories) { wr.inventory=IS.Id;  totalQuantity += IS.Number_of_Item_In_Stock__c; }
            wr.totalQuantity=totalQuantity;
            }else{ wr.totalQuantity=0; }
            */
          system.debug('No issue till here?');   
            return wr; } catch (Exception ex){ system.debug('Exception ~> '+ ex.getMessage()+'; at line ~> '+ex.getStackTraceString());   throw new AuraHandledException(ex.getMessage()+'; at line ~> '+ex.getStackTraceString());  }
    }
    
    global class InvWrap{
        @AuraEnabled global Decimal totalQuantity { get; set; }
        @AuraEnabled global Decimal qno { get; set; }
        @AuraEnabled global boolean isBatch { get; set; }
        @AuraEnabled global boolean isSerial { get; set; }
        @AuraEnabled global String inventory { get; set; }
        @AuraEnabled global String batchId { get; set; }
        //New Code added by Arshad 29/05/2023
        @AuraEnabled global Set<String> availLocIds { get; set; }
        @AuraEnabled global Set<String> availBatchIds { get; set; }
        @AuraEnabled global Set<String> availSerialIds { get; set; }
        
        global InvWrap(){
            totalQuantity=qno=0;
            isBatch=isSerial=false;
            inventory='';
            batchId = '';
            availLocIds = availBatchIds = availSerialIds = new Set<String>();
            
        }
    }
    
    @AuraEnabled
    global static Decimal fetchProductInventoryStock(String currProdId){
        List<Inventory_Stock__c> productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0];
        if (productInventories != null && productInventories.size()>0) { Decimal totalQuantity = 0; for(Inventory_Stock__c IS : productInventories) totalQuantity += IS.Number_of_Item_In_Stock__c;  return totalQuantity; }
        return 0;
    }
    
    @AuraEnabled
    global static Decimal fetchBatchProductInventoryStock(String currProdId, String currBatchLot){
        List<Inventory_Stock__c> productInventories = [Select Id, Name, product__c, Number_of_Item_In_Stock__c From Inventory_Stock__c Where Batch_Lot__c =: currBatchLot AND Product__c =: currProdId And Active__c = true And Number_of_Item_In_Stock__c > 0];
        if (productInventories != null && productInventories.size()>0) {
            Decimal totalQuantity = 0; for(Inventory_Stock__c IS : productInventories) totalQuantity += IS.Number_of_Item_In_Stock__c; 		return totalQuantity;
        }
        return 0;
    }
    //prodChange cartPickItem end
    
    @AuraEnabled
    global static Cart__c getSiteofCartDetails(String siteId) {
        /*inside getSiteofCartDetails :'+siteId)*/
        List<Cart__c> cartList = new List<Cart__c>();
        cartList = [select id, name, Employee__c, Employee__r.Name, Employee__r.Employee_User__c, Site__c,Site__r.Id,Site__r.Name, Account__c, Account__r.Name, Cart__c, Channel__c, CreatedDate
                    from Cart__c where Active__c=true AND Site__c =: siteId  order by Site__c Limit 1 ]; //or Employee__r.Employee_User__c =: UserInfo.getUserId()
        if(cartList.size()>0) return cartList[0];
        return new Cart__c(Site__c = siteId);
    }
    
    @AuraEnabled
    global static Cart__c getScannedCartDetails(String siteId,String SacnnedValue) {
        /*inside getSiteofCartDetails :'+siteId)*/
        List<Cart__c> cartList = new List<Cart__c>();
        String searchCartByName='%'+SacnnedValue+'%';
        cartList = [select id, name, Employee__c, Employee__r.Name, Employee__r.Employee_User__c, Site__c,Site__r.Id,Site__r.Name, Account__c, Account__r.Name, Cart__c, Channel__c, CreatedDate
                    from Cart__c where Active__c=true AND Site__c =: siteId And (Name like: searchCartByName) order by Site__c Limit 1 ]; //or Employee__r.Employee_User__c =: UserInfo.getUserId()
        if(cartList.size()>0) return cartList[0];
        return new Cart__c(Site__c = siteId);
    }
    
    @AuraEnabled
    global static String delSlctRec(String slctRec){ 
        /*inside slctRec is :'+slctRec*/
        List<Cart_Picked_Item__c> delcartPickList = new List<Cart_Picked_Item__c>();
        if(String.isNotEmpty(slctRec)){
            for(String s :slctRec.split(','))     
                if(s instanceof Id){
                    Cart_Picked_Item__c item = new Cart_Picked_Item__c(Id=s);
                    delcartPickList.add(item);
                }
        }
        
        if(Cart_Picked_Item__c.sObjectType.getDescribe().isDeletable()) { delete delcartPickList; } else{ }
        
        return 'SUCCESS';
        
    } 
    
    global class wrapper_PickedItem{
        @AuraEnabled 
        global Integer index { get; set; }
        @AuraEnabled 
        global Cart_Picked_Item__c cpi { get; set; }
        global wrapper_PickedItem(Integer index,Cart_Picked_Item__c cpi){
            this.index = index;
            this.cpi = cpi;
        }
    }
    
    @AuraEnabled  
    global static List<wrapper_PickedItem> fetchCartPickedDetails(String cartId){
        List<wrapper_PickedItem> wrapperItems = new List<wrapper_PickedItem>();
        /*inside fetchCartPickedDetails is :'+cartId*/
        Integer i=0;
        for(Cart_Picked_Item__c cpi:[Select Id, Name,From_Location__c,From_Location__r.Name ,Quantity__c , Cart__c, Batch_Lot__c, Product__c,Serial_Number__r.Id,Serial_Number__r.Name, 
                                           Serial_Number__c, Product__r.Id,Product__r.Name,Product__r.Serialise__c ,Total_Putaway_Quantity__c,Product__r.Is_Asset__c,Batch_Lot__r.Id,Batch_Lot__r.Name,  
                                           Product__r.Lot_Tracked__c,Remaining_Quantity__c, Fixed_Asset__c, Fixed_Asset__r.Name, Inventory_Stock__c , Inventory_Stock__r.Name, Inventory_Stock__r.Number_of_Item_In_Stock__c,Available_Stock__c  From Cart_Picked_Item__c 
                                           where Cart__c=:cartId AND Remaining_Quantity__c  > 0])
            If(cpi.Total_Putaway_Quantity__c <= cpi.Quantity__c ){		cpi.Quantity__c = cpi.Remaining_Quantity__c; wrapperItems.add(new wrapper_PickedItem(i++, cpi));
            }
        
        return wrapperItems;
        
    }
    
    @AuraEnabled
    global static String getLocationByBarcode(String bcode,String SiteId){
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        system.debug('SiteId : '+SiteId);
        system.debug('bcode : '+bcode);
        if(!String.isEmpty(bcode)){ 
            List<Location__c> locList = new List<Location__c>();
            bcode = bcode.trim();
            locList = [SELECT Id,Name,Barcode__c FROM Location__c  Where Barcode__c =:bcode AND Site__c =:SiteId ];  
            if(locList.size()>0){  gen.writeStringField ('Error',''); gen.writeStringField ('Id',locList[0].Id); gen.writeStringField ('Name',locList[0].Name);
                                }  
            else{
                gen.writeStringField ('Id','');			gen.writeStringField ('Name','');		gen.writeStringField ('Error','No Location Found!');
            }
        }
        
        gen.writeEndObject();
        return gen.getAsString();
        
    }
    
    @AuraEnabled
    global static Cart_Picked_Item__c saveCartItem(String pickeditem){
        
        Cart_Picked_Item__c returnItem = (Cart_Picked_Item__c)JSON.deserialize(pickeditem, Cart_Picked_Item__c.class);
        
        /*returnItem Invetory:'+returnItem.Inventory_Stock__c)*/
        /*if(returnItem.Inventory_Stock__c == null && returnItem.Batch_Lot__c == null && returnItem.Serial_Number__c==null){ 
Cart__c cart=[Select Id,Site__c from Cart__c where Id=:returnItem.Cart__c  AND Active__c=trueLimit 1];
Inventory_Stock__c inv=[Select Id,Name from Inventory_Stock__c where Active__c=true AND Number_of_Item_In_Stock__c>0 AND Product__c=:returnItem.Product__c AND Warehouse__c=:cart.Site__c Limit 1]; 
returnItem.Inventory_Stock__c=inv.Id;
}
'returnItem Invetory:'+returnItem.Inventory_Stock__c);*/
        //if(returnItem.Id == null)
        
        if(Schema.sObjectType.Cart_Picked_Item__c.fields.Picked_Quantity__c.isCreateable() && Schema.sObjectType.Cart_Picked_Item__c.fields.Picked_Quantity__c.isUpdateable()) returnItem.Picked_Quantity__c = (returnItem.Total_Putaway_Quantity__c != null)?(returnItem.Quantity__c + returnItem.Total_Putaway_Quantity__c):returnItem.Quantity__c;
        if(Schema.sObjectType.Cart_Picked_Item__c.isCreateable() && Schema.sObjectType.Cart_Picked_Item__c.isUpdateable()) { upsert returnItem; } else { }
        
        return [Select Id, Name,Remaining_Quantity__c ,From_Location__c,From_Location__r.Name ,Quantity__c , Cart__c, Batch_Lot__c, Product__c,Serial_Number__r.Id,Serial_Number__r.Name, 
                Serial_Number__c, Picked_Quantity__c,Product__r.Id,Product__r.Name,Product__r.Serialise__c ,Total_Putaway_Quantity__c,Product__r.Is_Asset__c,Batch_Lot__r.Id,Batch_Lot__r.Name,  
                Product__r.Lot_Tracked__c, Fixed_Asset__c, Fixed_Asset__r.Name, Inventory_Stock__c , Inventory_Stock__r.Name, Inventory_Stock__r.Number_of_Item_In_Stock__c,Available_Stock__c  From Cart_Picked_Item__c 
                where Id=:returnItem.Id];
    }
    
    
    @AuraEnabled
    global static wrapSerial PreparePickSerialNos(String productId,String searchString,String siteID,String locId,string lmt,List<string> serialIds){		wrapSerial wrapS = new wrapSerial();		try{		String srchString = (searchString != null && searchString != '') ? searchString : '';
            
            List<SerialWrapper> serlist = new  List<SerialWrapper>();			List<Inventory_Stock__c> invlist = new List<Inventory_Stock__c>();			String query = 'Select Id,Name,Serial__c,Product__c,Serial__r.Name,Serial__r.Barcode__c from Inventory_Stock__c where Product__c=:productId and (Number_of_Item_In_Stock__c > 0 OR (Number_of_Item_In_Stock__c < 0 or Name=\'Serial Stock Holder\')) AND Active__c = true AND Warehouse__c != null AND Product__c != null and Serial__c != null and Serial__r.Available__c = true';		if(siteID != null && siteID != '') query += '  and Warehouse__c = :siteID';			if(locId != null && locId != '') query += '  and Location__c= :locId';			else query += '  and Location__c=null';			if(srchString != null && srchString != '') query += ' and (Serial__r.Name like :srchString or Serial__r.Barcode__c like :srchString)';			if(serialIds != null && serialIds.size() > 0) query += '  and Serial__c NOT IN :serialIds';			query += ' Order By Serial__r.Name ASC ';		query +=  'Limit '+lmt;		invlist  = database.query(query);
            system.debug('invlist.size() : '+invlist.size());
            if(invlist.size() == 0){		SerialWrapper SW = new SerialWrapper();		wrapS.error = 'No Serial Number Available';		serlist.add(SW);
            }
            else if(invlist.size() == 1){		SerialWrapper SW = new SerialWrapper();		SW.isSelected = true;		SW.SerialNo = new Serial_Number__c(Id = invlist[0].Serial__c,Name = invlist[0].Serial__r.Name,Barcode__c = invlist[0].Serial__r.Barcode__c);		serlist.add(SW);  }              else if(invlist.size() > 0){		for(Inventory_Stock__c inv : invlist){		if(inv.Serial__c != null && inv.Product__c == productId){		SerialWrapper SW = new SerialWrapper();		SW.SerialNo = new Serial_Number__c(Id = inv.Serial__c,Name = inv.Serial__r.Name,Barcode__c = inv.Serial__r.Barcode__c);		serlist.add(SW);

            
                    }
                }  
            }
            system.debug('serlist : '+serlist.size());
            wrapS.PickSerialNos = serlist;  
        }
        catch(Exception e){		string error = 'Error : '+e.getMessage()+ 'at line : '+e.getLineNumber();		wrapS.error = error;
            
        }
        system.debug('wrapS.error  : '+wrapS.error);
        return wrapS;
    }
    
    
    global class SerialWrapper{
        @AuraEnabled global Serial_Number__c SerialNo           { get; set; }		@AuraEnabled global Boolean isSelected                        { get; set; }
        
        
        global SerialWrapper(){ 		SerialNo = new Serial_Number__c();		isSelected = false;
            
        }
    }
    global class wrapSerial{
        @AuraEnabled global List<SerialWrapper> PickSerialNos  { get; set; }		@AuraEnabled global String error                       { get; set; }		global wrapSerial(){		PickSerialNos = new List<SerialWrapper>();		error = '';
        }
    }
    @AuraEnabled 
    global static List<wrapper_PickedItem> createInventoryforSerial(string productId,string serials,string siteID,string locId,string cartId){			try{			List<String> serialList = (List<String>) JSON.deserialize(serials, List<String>.class);			List<Inventory_Stock__c> invlist = [Select Id,Name,Serial__c,Product__c,Number_of_Item_In_Stock__c,Location__c,Batch_Lot__c from Inventory_Stock__c where Product__c = :productId and Warehouse__c = :siteID and Location__c=:locId and  Serial__c IN:serialList and Serial__c != null and Number_of_Item_In_Stock__c > 0];			if(invlist.size() > 0){		List<Cart_Picked_Item__c> cartPickItems = new List<Cart_Picked_Item__c>();		for(String ser : serialList){		for(Inventory_Stock__c inv : invlist){		if(inv.Serial__c != null && inv.Serial__c == ser){                            Cart_Picked_Item__c cartitem = new Cart_Picked_Item__c();

                            system.debug('IN ');
                            // cartitem.Available_Stock__c = inv.Number_of_Item_In_Stock__c;
                            cartitem.Quantity__c = 1;		cartitem.Product__c = inv.Product__c;		cartitem.From_Location__c = inv.Location__c;		cartitem.Serial_Number__c = inv.Serial__c;		cartitem.Batch_Lot__c= inv.Batch_Lot__c;		cartitem.Cart__c = cartId;		cartitem.Inventory_Stock__c = inv.Id;		cartitem.Picked_Quantity__c = cartitem.Quantity__c;		cartPickItems.add(cartitem);
                        }
                    }
                }
                if(cartPickItems.size() > 0) {
                  //  upsert cartPickItems;
                    List<SObject> safeCPI = FLSHelper.getSafeRecords(cartPickItems,'Cart_Picked_Item__c',AccessType.UPDATABLE);
                                List<Cart_Picked_Item__c> typedCPI = new List<Cart_Picked_Item__c>();
                                for (SObject s : safeCPI) {                                    Cart_Picked_Item__c typeRecord = (Cart_Picked_Item__c)s;
                                    if (!typeRecord.getPopulatedFieldsAsMap().containsKey('Cart__c') && cartId != null) {                      typeRecord.Cart__c =cartId ;
                                    }
                                    typedCPI.add(typeRecord);
                                }
                                if (!typedCPI.isEmpty()) {
                                    upsert typedCPI;
                                }


                }	
                List<wrapper_PickedItem> cartWrap =fetchCartPickedDetails(cartId);	
                return cartWrap;
            }
        }
        catch(exception e){
            system.debug('error : '+e.getLineNumber()+' Msg : '+e.getMessage());
        }
        return null;
    }
     @AuraEnabled
    global static wrapProd getProdDetails(String prodId,String siteId){
        if(prodId != null && prodId != ''){
            wrapProd result = new wrapProd();
            Product2 prod = [Select Id,Name,Vendor_product_Name__c,Description,ProductCode,Purchase_Lead_Time_days__c,Serialise__c,Lot_Tracked__c from Product2 where Id =:prodId limit 1];
            String selectedSite = '';
            if(String.isNotEmpty(siteId)){
					 selectedSite= siteId;
            }
            else{
                List<Employees__c> empList = [Select Id, Name, Employee_User__c, Channel__c , Channel__r.company__c from Employees__c		where Employee_User__c=:UserInfo.getUserId()];		if(empList.size()>0 && empList != null){		String channel = empList[0].Channel__c;		List<Distribution_Channel__c> DistributionChannels=[Select Id, Name, Active__c,  Channel__c, Site__c
                                                                        From Distribution_Channel__c
                                                                        Where 
                                                                        Channel__c=:channel And Active__c = true order by Priority__c ASC Limit 1];                        if(DistributionChannels.size() > 0) selectedSite= DistributionChannels[0].Site__c;

                    
                }
            }
            
            result.product = prod;
            result.prodName = prod.Name;
            result.description = prod.Description;
            if(!prod.Serialise__c && !prod.Lot_Tracked__c){
                /*List<AggregateResult> WIISLists = [Select Product__c,SUM(Number_of_Item_In_Stock__c) totalStock, SUM(Number_of_Items_Awaiting_in_Stock__c) awaitingStock,SUM(No_of_Items_Requested__c)requestedStocks FROM Inventory_Stock__c   WHERE Active__c = true   And Warehouse__c =: selectedSite And (Number_of_Item_In_Stock__c > 0 ) AND Product__c =: prodId GROUP BY Product__c];   
                if(WIISLists.size() > 0) {
                    result.stock = (Decimal) WIISLists[0].get('totalStock');
                }
				system.debug('WIISLists : '+WIISLists);
				*/
                List<Inventory_Stock__c> inventoryList = [Select Id,Name,Number_of_Item_In_Stock__c from Inventory_Stock__c  WHERE Active__c = true   And Warehouse__c =: selectedSite And (Number_of_Item_In_Stock__c > 0) AND Product__c =: prodId limit 1];
                result.inventory = (inventoryList.size() > 0) ? inventoryList[0].Id : null;
                result.stock = (inventoryList.size() > 0) ? inventoryList[0].Number_of_Item_In_Stock__c : null;
            }
            return  result;           
        }
        else return null;
    }
    global class wrapProd{
        @AuraEnabled global Product2 product            {get;set;}
        @AuraEnabled global String inventory            {get;set;}
        @AuraEnabled global String prodName            {get;set;}
        @AuraEnabled global String  VendorPartNumber {get;set;}
        @AuraEnabled global String ProductCode       {get;set;}
        @AuraEnabled global String description              {get;set;}
        @AuraEnabled global String venId             {get;set;}
        @AuraEnabled global String errMsg            {get;set;}
        @AuraEnabled global Decimal stock            {get;set;}
        @AuraEnabled global Decimal demand           {get;set;}
        @AuraEnabled global Decimal AwaitStock       {get;set;}
        @AuraEnabled global String selCostCardId     {get;set;}
        @AuraEnabled global Decimal LeadTime         {get;set;} 
        @AuraEnabled global Decimal cost             {get;set;}
        global wrapProd(){
            product     = new Product2();
            inventory = '';
            prodName            = '';
            VendorPartNumber = '';
            ProductCode      = '';
            description            = '';
            venId            = '';
            errMsg            = '';
            stock           =0; 
            demand            =0; 
            AwaitStock       =0; 
            selCostCardId   = '';
            LeadTime         =0; 
            cost             =0;
        }
    }
  
    @AuraEnabled
    global static boolean getFunctionality() {
        boolean allowGlobalLocation = false;
        Functionality_Control__c fc = Functionality_Control__c.getValues(UserInfo.getUserId());
        
        if (fc == null) {
            fc = Functionality_Control__c.getValues(UserInfo.getProfileId());
            if (fc == null) {  fc = Functionality_Control__c.getInstance();}
        }
        
        if (fc != null) {  allowGlobalLocation = fc.show_Global_Location_Stock_Transfer__c	; }
        return allowGlobalLocation;
    }
   
}