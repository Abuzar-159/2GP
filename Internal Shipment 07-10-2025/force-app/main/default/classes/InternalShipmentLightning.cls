global With Sharing class InternalShipmentLightning {
    public InternalShipmentLightning(){ }

    @AuraEnabled
    public static Contact getShiptoContact(String packId){
        system.debug('--> inside getShiptoContact packageId is :' +packId);
         List<String> pakIds = new List<String>();
        if(String.isNotEmpty(packId)) pakIds = (List<String>) JSON.deserialize(packId, List<String> .class);
        if(pakIds.size()>0){
            Package__c packages = new Package__c();
            contact con = new contact();
            packages = [Select Id, Name,Order__c,Order__r.Contact__c,Order__r.Contact__r.Name,Transfer_Order__c,Transfer_Order__r.Contact__c,Transfer_Order__r.Contact__r.Name,Return_Merchandise_Authorisation__c ,Return_Merchandise_Authorisation__r.Return_Contact__c,Return_Merchandise_Authorisation__r.Return_Contact__r.Name from Package__c where Id IN:pakIds limit 1];
            if(packages != null){
                system.debug('packages.Order__c : '+packages.Order__c);
                if(packages.Order__c != null) {system.debug('packages.Order__r.Contact__c : '+packages.Order__r.Contact__c); if(packages.Order__r.Contact__c != null) { con = [Select Id,Name from Contact where Id=:packages.Order__r.Contact__c]; system.debug('con : '+con); return con; } else return null; }

                else if(packages.Transfer_Order__c != null) { if(packages.Transfer_Order__r.Contact__c != null) { con = [Select Id,Name from Contact where Id=:packages.Transfer_Order__r.Contact__c]; return con; } else return null; } else if(packages.Return_Merchandise_Authorisation__c != null) { if(packages.Return_Merchandise_Authorisation__r.Return_Contact__c != null) { con = [Select Id,Name from Contact where Id=:packages.Return_Merchandise_Authorisation__r.Return_Contact__c]; return con; } else return null; } else return null;
            }
            else return null;
        }


        else return null;
    }

   @AuraEnabled
 global static wrapper initSetUp1(List < String > packageID, String shipmentid) {
   System.debug('packageID==>' + packageID + ' *** shipmentid==>' + shipmentid);
   /*'packageID=>'+packageID+' *** shipmentid=>'+shipmentid); */
   wrapper wrapper = new Wrapper();
   /* Visibility Control */
   Functionality_Control__c FC = new Functionality_Control__c();
   FC = Functionality_Control__c.getValues(userInfo.getuserid());
   if (FC == null) {
     FC = Functionality_Control__c.getValues(userInfo.getProfileId());
     if (FC == null) FC = Functionality_Control__c.getInstance();
   }
   if (FC != null) {
     wrapper.showDimension = FC.Show_Dimensions_in_internal_shipment__c;
     wrapper.hideShipment = FC.Hide_shipment_section_in_outbound__c; //Asra 10/4/24
   }
   Schema.DescribeFieldResult fieldResultCntry = Shipment__c.Package_Weight_Unit__c.getDescribe();
   List < Schema.PicklistEntry > cntry = fieldResultCntry.getPicklistValues();
   for (Schema.PicklistEntry f: cntry) {
     wrapper.WeightUnit.add(new SelectOptions(f.getValue(), f.getLabel()));
   }
   fieldResultCntry = Shipment__c.Dimension__c.getDescribe();
   cntry = fieldResultCntry.getPicklistValues();
   for (Schema.PicklistEntry f: cntry) {
     wrapper.DimensionUnit.add(new SelectOptions(f.getValue(), f.getLabel()));
   }
   try {
     if (Schema.sObjectType.Shipment__c.fields.TrackingNumber__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment__c.fields.Shipment_Identification_Number__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment__c.fields.Shipping_Amount__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment__c.fields.Admin_Shipping_Amount__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment__c.fields.Declared_Value__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment__c.fields.Description__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }

     if (Schema.sObjectType.Shipment_Flow__c.fields.Transportation_Allocation__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment_Flow__c.fields.Shipping_point__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment_Flow__c.fields.Loading_point__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment_Flow__c.fields.Description__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }

     if (Schema.sObjectType.Shipment__c.fields.Shipment_Type__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment__c.fields.UPS_Package_Type__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment__c.fields.Product_Unit_Code__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Package__c.fields.Declared_Value__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment__c.fields.Invoice_Number__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment__c.fields.Tax_Number__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment__c.fields.Bill_Number__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }
     if (Schema.sObjectType.Shipment__c.fields.Carrier_Forwarder__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }

     if (Schema.sObjectType.Shipment__c.fields.Purchase_Orders__c.isAccessible()) {
       wrapper.renderFields.add(true);
     } else {
       wrapper.renderFields.add(false);
     }

     /*'packageID==>'+packageID+' package size '+packageID.size()+', shipmentid==> '+shipmentid);*/

     if (packageID.size() == 0) {
       wrapper.fetchPackage = [Select Id, Name, Package_Quantity__c, Dimension__c, Weight__c, Return_Merchandise_Authorisation__c, Logistic__r.Order_S__c, Transfer_Order__r.Customer_Name__c, Transfer_Order__r.Expected_Date__c, Transfer_Order__c, Transfer_Order__r.Name,
         Weight_Unit__c, Shipment__c, Length__c, Order__c, Order__r.Name, Order__r.OrderNumber, Width__c, Height__c, Package_Type__c, Purchase_Order__c,
         Declared_Value__c, Logistic__c, Order__r.Expected_Date__c, Order__r.Customer_Name__c FROM Package__c where Shipment__c =: shipmentid
       ];

     }
     System.debug('wrapper.fetchPackage=0 -> ' + wrapper.fetchPackage.size());
     if (packageID.size() > 0) {
       wrapper.fetchPackage = [Select Id, Dimension__c, Name, Package_Quantity__c, Weight__c, Return_Merchandise_Authorisation__c, Logistic__r.Order_S__c, Transfer_Order__r.Customer_Name__c, Transfer_Order__r.Expected_Date__c, Transfer_Order__c, Transfer_Order__r.Name,
         Weight_Unit__c, Length__c, Order__c, Order__r.Name, Order__r.OrderNumber, Width__c, Height__c, Package_Type__c, Purchase_Order__c,
         Declared_Value__c, Logistic__c, Order__r.Expected_Date__c, Order__r.Customer_Name__c FROM Package__c where Id IN: packageID
       ];

     }
     System.debug('wrapper.fetchPackage>0: ' + wrapper.fetchPackage.size());
     /*'fetchPackage=>'+wrapper.fetchPackage.size()); */
     set < String > packageIDS = new Set < string > ();
     if (wrapper.fetchPackage.size() > 0 && packageID.size() == 0) {
       for (Package__c p: wrapper.fetchPackage) packageIDS.add(p.Id);
     }
     if (wrapper.fetchPackage.size() > 0) {
       /*'wrapper.fetchPackage[0].Purchase_Order__c  : '+wrapper.fetchPackage[0].Purchase_Order__c );*/
       if (wrapper.fetchPackage[0].Purchase_Order__c != null) {
         wrapper.showPO = false;
       }
       if (packageID.size() > 0) {
         List < packWrapper > pcwrp = new List < packWrapper > ();
         List < Package_List__c > pklst = [Select Id, Active__c, Order_Product__r.Product2.Name, Quantity__c, RemaingQuantity__c,
           Order_Product__r.Quantity, Delivered_Quantity__c, Status__c,
           MRP_Material_Requirement_Planning__c, MRP_Material_Requirement_Planning__r.MRP_Product__c, MRP_Material_Requirement_Planning__r.MRP_Product__r.Name,
           RMA_Line_Item__r.Product__r.Name, RMA_Line_Item__r.Quantity_Return__c, Transfer_Order_Line_Item__c, Transfer_Order_Line_Item__r.Products__r.Name
           From Package_List__c where Package__c IN: packageID
         ];
         System.debug('pklst size : ' + pklst.size());
         for (Package_List__c pc: pklst) {
           pcwrp.add(new packWrapper(pc, false));
         }
         wrapper.packageList = pcwrp;

       } else if (packageIDS.size() > 0) {
         List < packWrapper > pcwrp = new List < packWrapper > ();
         List < Package_List__c > pklst = [Select Id, Active__c, Order_Product__r.Product2.Name, Quantity__c, RemaingQuantity__c, Order_Product__r.Quantity, Delivered_Quantity__c, Status__c, MRP_Material_Requirement_Planning__c, MRP_Material_Requirement_Planning__r.MRP_Product__c, MRP_Material_Requirement_Planning__r.MRP_Product__r.Name, RMA_Line_Item__r.Product__r.Name, RMA_Line_Item__r.Quantity_Return__c, Transfer_Order_Line_Item__c, Transfer_Order_Line_Item__r.Products__r.Name From Package_List__c where Package__c IN: packageIDS];
         for (Package_List__c pc: pklst) {
           pcwrp.add(new packWrapper(pc, false));
         }
         wrapper.packageList = pcwrp;
       }
     }

     Set < String > checkDelivered = new Set < String > ();
     for (integer i = 0; i < wrapper.packageList.size(); i++) {
       if (wrapper.packageList[i].pack.Status__c != null) {
         checkDelivered.add(wrapper.packageList[i].pack.Status__c);
       }
     }
     if (checkDelivered.contains('Item(s) Missing')) {
       wrapper.hideDeliveredTab = false;
     }
     /*size===>'+checkDelivered.size()+checkDelivered);   */
     if (checkDelivered.size() == 0 || checkDelivered.size() < wrapper.packageList.size()) {
       wrapper.hideDeliveredTab = false;
     }

     String toAddressId = '';
     String fromAddressId = '';
     List < Return_Merchandise_Authorisation__c > fetchRma = new List < Return_Merchandise_Authorisation__c > ();
     /*'wrapper.fetchPackage[0].Logistic__c : '+wrapper.fetchPackage[0].Logistic__c);*/
     if (wrapper.fetchPackage.size() > 0) {
       if (wrapper.fetchPackage[0].Logistic__c != null) {
         List < Logistic__c > fetchlogistic = [Select Id, From_Address__c, To_Address__c From Logistic__c where Id =: wrapper.fetchPackage[0].Logistic__c];
         if (fetchlogistic[0].To_Address__c != null) toAddressId = fetchlogistic[0].To_Address__c;
         if (fetchlogistic[0].From_Address__c != null) fromAddressId = fetchlogistic[0].From_Address__c;
         wrapper.isSoliPresent = True;
       } else if (wrapper.fetchPackage[0].Return_Merchandise_Authorisation__c != null) {
         fetchRma = [Select Id, Address__c, Site__c, Site__r.Address__c From Return_Merchandise_Authorisation__c where Id =: wrapper.fetchPackage[0].Return_Merchandise_Authorisation__c];
         if (fetchRma[0].Site__c != null) {
           if (fetchRma[0].Site__r.Address__c != null) toAddressId = fetchRma[0].Site__r.Address__c;
         }
         if (fetchRma[0].Address__c != null) fromAddressId = fetchRma[0].Address__c;
         wrapper.isSoliPresent = False;
       }
     }
     if (String.isNotEmpty(fromAddressId)) {
       wrapper.fromaddress = [Select Id, Name, Customer__c, Customer__r.Name, Customer__r.Company__c,Customer__r.Company__r.Name,Customer__r.Company_txt__c, Contact__c, Active__c, Is_Shipping_Address__c, Is_Billing_Address__c, Address_Line1__c, Address_Line2__c, Address_Line3__c, City__c, Country__c, State__c, Postal_Code__c, Contact__r.Company__c,Contact__r.Company__r.Name, Contact__r.Name, Contact__r.phone, Contact__r.Email From Address__c where Id =: fromAddressId];
     }
     /*wrapper.fromaddress : '+wrapper.fromaddress);*/
     if (String.isNotEmpty(toAddressId)) {
       wrapper.toaddress = [Select Id, Name, Customer__c, Customer__r.Name, Customer__r.Company__c,Customer__r.Company__r.Name,Customer__r.Company_txt__c, Contact__c, Active__c, Is_Shipping_Address__c, Is_Billing_Address__c, Address_Line1__c, Address_Line2__c, Address_Line3__c, City__c, Country__c, State__c, Postal_Code__c, Contact__r.Company__c,Contact__r.Company__r.Name, Contact__r.Name, Contact__r.Email, Contact__r.phone From Address__c where Id =: toAddressId];
     }
     /*wrapper.toaddress : '+wrapper.toaddress);*/
     if (shipmentid != null) {
       wrapper.shipment = [Select Id, Name, Shipment_Date__c, Dimension__c, Length__c, Width__c, Height__c, Package_Weight__c, Package_Weight_Unit__c, Status__c, Tax_Number__c, Invoice_Number__c, Bill_Number__c, Shipment_Type__c, Shipment_Delivery_Date__c, Supplier__c,
         Tracking_Number__c, TrackingNumber__c, Shipment_Identification_Number__c, Shipping_Amount__c, Purchase_Orders__r.Name, Purchase_Orders__c,
         Admin_Shipping_Amount__c, Declared_Value__c, Description__c, Received_By__c, Carrier_Forwarder__c, Carrier_Forwarder__r.Name, UPS_Package_Type__c, Product_Unit_Code__c
         From Shipment__c where Id =: shipmentid
       ];
       /*'wrapper.shipment[0].Purchase_Orders__c : '+wrapper.shipment[0].Purchase_Orders__c);*/
       if (wrapper.shipment[0].Purchase_Orders__c != null) {
         wrapper.showPO = false;
       }
       Id pickupRT = RecordTypeUtil.getObjectRecordTypeIds('Shipment_Flow__c', 'Pickup');
       Id DropOffRT = RecordTypeUtil.getObjectRecordTypeIds('Shipment_Flow__c', 'DropOff');
       Id DeliveryRT = RecordTypeUtil.getObjectRecordTypeIds('Shipment_Flow__c', 'Delivery');

       List < Shipment_Flow__c > SFD = new List < Shipment_Flow__c > ();
       if (shipmentid != null && shipmentid != '') {
         SFD = [Select Id From Shipment_Flow__c where Shipment__c =: wrapper.shipment[0].Id and RecordTypeId =: DeliveryRT];
       }
       if (SFD.size() >= 1) {
         wrapper.Delivered = False;
       }
       if (shipmentid != null && shipmentid != '') {
         wrapper.allSF = [Select Id, Name, Time__c, Shipment_Flow_Status__c From Shipment_Flow__c where Shipment__c =: wrapper.shipment[0].Id];
         System.debug('wrapper.allSF : ' + wrapper.allSF.size());
         wrapper.pickupshipmentFlow = [Select Id, Name, Shipment_Flow_Status__c, Shipment__c, Transportation_Allocation__c, Time__c, Shipping_point__c, Description__c
           From Shipment_Flow__c where Shipment__c =: wrapper.shipment[0].Id and RecordTypeId =: pickupRT
         ];
         wrapper.pickupshipmentFlow = null;
         wrapper.deliveryshipmentFlow = [Select Id, Name, Shipment_Flow_Status__c, Shipment__c, Transportation_Allocation__c, Time__c, Shipping_point__c, Description__c
           From Shipment_Flow__c where Shipment__c =: wrapper.shipment[0].Id and RecordTypeId =: DeliveryRT
         ];

         wrapper.dropoffshipmentFlow = [Select Id, Name, Shipment_Flow_Status__c, Shipment__c, Transportation_Allocation__c, Time__c, Shipping_point__c, Description__c
           From Shipment_Flow__c where Shipment__c =: wrapper.shipment[0].Id and RecordTypeId =: DropOffRT
         ];
         String name = 'Signature - ' + wrapper.shipment[0].Name;

         wrapper.Attachments = [Select Id, Name, ParentId, ContentType From Attachment Where ParentId =: wrapper.shipment[0].Id AND Name =: name Order By CreatedDate Asc];

       }
     }

     if (shipmentid == null || shipmentid == '') {
       /*'wrapper.fetchPackage.size() : '+wrapper.fetchPackage.size());*/
       if (wrapper.fetchPackage.size() > 0) {
         Shipment__c ship = new Shipment__c();
         ship.Shipment_Date__c = (System.now()).Date();
         if (wrapper.fetchPackage[0].Order__c != null) {
           ship.Received_By__c = wrapper.fetchPackage[0].Order__r.Customer_Name__c;
           ship.Name = wrapper.fetchPackage[0].Order__r.Name;
           ship.Order__c = wrapper.fetchPackage[0].Order__c;
           ship.Shipment_Delivery_Date__c = wrapper.fetchPackage[0].Order__r.Expected_Date__c;
         } else if (wrapper.fetchPackage[0].Transfer_Order__c != null) {
           ship.Received_By__c = wrapper.fetchPackage[0].Transfer_Order__r.Customer_Name__c;
           ship.Name = wrapper.fetchPackage[0].Transfer_Order__r.Name;
           ship.Shipment_Delivery_Date__c = wrapper.fetchPackage[0].Transfer_Order__r.Expected_Date__c;
           ship.Transfer_Order__c = wrapper.fetchPackage[0].Transfer_Order__c;
         } else if (wrapper.fetchPackage[0].Return_Merchandise_Authorisation__c != null && wrapper.toaddress.size() > 0) {
           if (wrapper.toaddress[0].Contact__c != null) ship.Received_By__c = wrapper.toaddress[0].Contact__r.Name;
         } /*'ship.Purchase_Orders__c : '+ship.Purchase_Orders__c);*/
         ship.Purchase_Orders__c = wrapper.fetchPackage[0].Purchase_Order__c;
         wrapper.shipment.add(ship);
       }
     }
     if (wrapper.fetchPackage.size() > 0) {
       Decimal totalLength = 0;
       Decimal totalWidth = 0;
       Decimal totalheight = 0;
       Decimal totalWeight = 0;
       for (Package__c pack: wrapper.fetchPackage) {
         totalLength += pack.Length__c;
         totalWidth += pack.Width__c;
         totalheight += pack.Height__c;
         totalWeight += pack.Weight__c;
       }
       wrapper.shipment[0].Length__c = totalLength;
       wrapper.shipment[0].Width__c = totalWidth;
       wrapper.shipment[0].Height__c = totalheight;
       wrapper.shipment[0].Package_Weight__c = totalWeight;
       wrapper.shipment[0].Package_Weight_Unit__c = wrapper.fetchPackage[0].Weight_Unit__c;
       wrapper.shipment[0].Dimension__c = wrapper.fetchPackage[0].Dimension__c;
     }
     wrapper.shipmentTypePicklist.add('--None--');
     Schema.DescribeFieldResult fieldResult = Shipment__c.Shipment_Type__c.getDescribe();
     List < Schema.PicklistEntry > ple = fieldResult.getPicklistValues();
     for (Schema.PicklistEntry f: ple) {
       wrapper.shipmentTypePicklist.add(f.getLabel());
     }System.debug('wrapper.shipmentTypePicklist->' + wrapper.shipmentTypePicklist.size());
     wrapper.packageTypePicklist.add('--None--');
     Schema.DescribeFieldResult fieldResult2 = Shipment__c.UPS_Package_Type__c.getDescribe();
     List < Schema.PicklistEntry > packageple = fieldResult2.getPicklistValues();
     for (Schema.PicklistEntry f: packageple) {
       wrapper.packageTypePicklist.add(f.getLabel());
     }
     wrapper.productUnitPicklist.add('--None--');
     Schema.DescribeFieldResult fieldResult3 = Shipment__c.Product_Unit_Code__c.getDescribe();
     List < Schema.PicklistEntry > punitcodeple = fieldResult3.getPicklistValues();
     for (Schema.PicklistEntry f: punitcodeple) {
       wrapper.productUnitPicklist.add(f.getLabel());
     }
     wrapper.SFSPicklist.add('--None--');
     Schema.DescribeFieldResult fieldResult5 = Shipment_Flow__c.Shipment_Flow_Status__c.getDescribe();
     List < Schema.PicklistEntry > sfsple = fieldResult5.getPicklistValues();
     for (Schema.PicklistEntry f: sfsple) {
       wrapper.SFSPicklist.add(f.getLabel());
     }
     wrapper.pckListStatus.add('--None--');
     Schema.DescribeFieldResult fieldResult6 = Package_List__c.Status__c.getDescribe();
     List < Schema.PicklistEntry > pckstatus = fieldResult6.getPicklistValues();
     for (Schema.PicklistEntry f: pckstatus) {
       wrapper.pckListStatus.add(f.getLabel());
     }
     Schema.DescribeFieldResult fieldResult7 = Package_List__c.Status__c.getDescribe();
     List < Schema.PicklistEntry > ple7 = fieldResult7.getPicklistValues();
     for (Schema.PicklistEntry f: ple7) {
       wrapper.pckLstSts.add(new selectOptions(f.getLabel(), f.getValue()));
     }
     wrapper.pckLstStatus.add(new selectOptions('Delivered', 'Delivered'));
     for (integer i = 0; i <= wrapper.pckListStatus.size() - 1; i++) {
       if (wrapper.pckListStatus[i] != 'Delivered') {
         wrapper.pckLstStatus.add(new selectOptions(wrapper.pckListStatus[i], wrapper.pckListStatus[i]));
       }
     }
     wrapper.SSPicklist.add('--None--');
     Schema.DescribeFieldResult fieldResult4 = Shipment__c.Status__c.getDescribe();
     List < Schema.PicklistEntry > ssple = fieldResult4.getPicklistValues();
     wrapper.shipmentStageOption.add(new selectOptions('--None--', ''));
     for (Schema.PicklistEntry f: ssple) {
       wrapper.SSPicklist.add(f.getLabel());
       wrapper.shipmentStageOption.add(new selectOptions(f.getLabel(), f.getValue()));
     }

     for (integer i = 0; i <= wrapper.shipmentTypePicklist.size() - 1; i++) {
       wrapper.STPickList.add(new selectOptions(wrapper.shipmentTypePicklist[i], wrapper.shipmentTypePicklist[i]));
     }
    System.debug('wrapper.SFSPicklist->'+wrapper.SFSPicklist.size());
     for (integer i = 0; i <= wrapper.SFSPicklist.size() - 1; i++) {
       wrapper.SFSPKLST.add(new selectOptions(wrapper.SFSPicklist[i], wrapper.SFSPicklist[i]));
     }
     System.debug('wrapper.SFSPKLST : ' + wrapper.SFSPKLST);
     if (shipmentid != null) {
       wrapper.Notes = [Select Id, Title, ParentId From Note Where ParentId =: shipmentid Order By CreatedDate Asc];
       wrapper.allAttachments = [Select Id, Name, ParentId, ContentType From Attachment Where ParentId =: shipmentid Order By CreatedDate Asc];
     }
     /* 'attach===>'+wrapper.allAttachments);
         'Notes===>'+wrapper.Notes);
         'shipment===>'+wrapper.shipment);
         'wrapper===>'+wrapper);*/
     Wrapper.DT = System.now();
   } catch (Exception e) {
     /*'Error  at : '+e.getLineNumber()+' Message : '+e.getMessage());*/
     System.debug(' Error at : ' + e.getLineNumber() + ' Message : ' + e.getMessage());
     wrapper.errMsg = ' Error at : ' + e.getLineNumber() + ' Message : ' + e.getMessage();
   }
   System.debug('wrapper===>' + wrapper);
   return wrapper;
 }

    @AuraEnabled
    global static wrapper saveTheShipment(String selShp,String toAddress1,String fromaddress1, String Packages1){
        System.debug('Abubakar selShip = ' + selShp + 'Packages1 = ' + Packages1);
        Wrapper wrapper=new Wrapper();
        try{
            List<Address__c> toAddress = new List<Address__c>();
            if(String.isNotEmpty(toAddress1)) toAddress = (List<Address__c>) JSON.deserialize(toAddress1,list<Address__c> .class);
            List<Address__c> fromaddress = new List<Address__c>();
            if(String.isNotEmpty(fromaddress1)) fromaddress = (List<Address__c>) JSON.deserialize(fromaddress1,list<Address__c> .class);
            List<Package__c> Packages = new List<Package__c>();
            if(String.isNotEmpty(Packages1)) Packages = (List<Package__c>) JSON.deserialize(Packages1,list<Package__c> .class);

            List<Shipment__c> selShipment = new List<Shipment__c>();
            if(String.isNotEmpty(selShp)) selShipment = (List<Shipment__c>) JSON.deserialize(selShp,list<Shipment__c> .class);

            Shipment__c Shipment=new Shipment__c();Address__c toAddrss=new Address__c();Address__c fromaddrss=new Address__c();
            if(toAddress.size()>0){ toAddrss=toAddress[0]; if(Schema.sObjectType.Address__c.isUpdateable()) { update toAddrss; } else{ } }
            if(fromaddress.size()>0){ fromaddrss=fromaddress[0]; if(Schema.sObjectType.Address__c.isUpdateable()) {  update fromaddrss; } else{ } }
            /*'selShipment==>'+selShipment+'selShipment[0].TrackingNumber__c;  : '+selShipment[0].TrackingNumber__c);'shipment==>'+shipment);*/
            Id intershippingRTID; intershippingRTID = Schema.SObjectType.Shipment__c.getRecordTypeInfosByDeveloperName().get('Shipping').getRecordTypeId();

            if(selShipment.size()>0){
                if(Schema.sObjectType.Shipment__c.fields.Active__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Active__c.isUpdateable()) { Shipment.Active__c = true; } else{}
                if(toAddress.size()>0){
                    if(Schema.sObjectType.Shipment__c.fields.Billing_Address__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Billing_Address__c.isUpdateable()) { Shipment.Billing_Address__c = toAddress[0].Id; }   else{}
                    if(Schema.sObjectType.Shipment__c.fields.Customer__c.isCreateable() && Shipment.Customer__c == Null) { Shipment.Customer__c = toAddress[0].Customer__c; } else{}
                    if(Schema.sObjectType.Shipment__c.fields.Customer_Contact__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Customer_Contact__c.isUpdateable()) { Shipment.Customer_Contact__c = toAddress[0].Contact__c; } else{}
                    if(Schema.sObjectType.Shipment__c.fields.Shipping_Address__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Shipping_Address__c.isUpdateable()) { Shipment.Shipping_Address__c = toAddress[0].Id; }   else{}
                }
                system.debug('selShipment[0].Status__c : '+selShipment[0].Status__c);
                if(Schema.sObjectType.Shipment__c.fields.Status__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Status__c.isUpdateable()) { Shipment.Status__c = (selShipment[0].Status__c == null) ? 'Shipped' : selShipment[0].Status__c; }             else{}   //Shipment.Status__c = 'Shipped';
                if(intershippingRTID != null){
                    if(Schema.sObjectType.Shipment__c.fields.RecordTypeId.isCreateable() && Schema.sObjectType.Shipment__c.fields.RecordTypeId.isUpdateable()) { Shipment.RecordTypeId = intershippingRTID; } else{}
                }
                if(Schema.sObjectType.Shipment__c.fields.Shipment_Date__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Shipment_Date__c.isUpdateable()) { shipment.Shipment_Date__c=selShipment[0].Shipment_Date__c; } else{}
                if(Schema.sObjectType.Shipment__c.fields.Shipment_Delivery_Date__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Shipment_Delivery_Date__c.isUpdateable()) { shipment.Shipment_Delivery_Date__c=selShipment[0].Shipment_Delivery_Date__c;} else{}
                if(Schema.sObjectType.Shipment__c.fields.TrackingNumber__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.TrackingNumber__c.isUpdateable()) { shipment.TrackingNumber__c=selShipment[0].TrackingNumber__c; } else{ }
                if(Schema.sObjectType.Shipment__c.fields.Shipment_Identification_Number__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Shipment_Identification_Number__c.isUpdateable()) { shipment.Shipment_Identification_Number__c=selShipment[0].Shipment_Identification_Number__c;} else{}
                if(Schema.sObjectType.Shipment__c.fields.Shipping_Amount__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Shipping_Amount__c.isUpdateable()) { shipment.Shipping_Amount__c=selShipment[0].Shipping_Amount__c; } else{ }
                if(Schema.sObjectType.Shipment__c.fields.Admin_Shipping_Amount__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Admin_Shipping_Amount__c.isUpdateable()) { shipment.Admin_Shipping_Amount__c=selShipment[0].Admin_Shipping_Amount__c;} else{ }
                if(Schema.sObjectType.Shipment__c.fields.Declared_Value__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Declared_Value__c.isUpdateable()) {  shipment.Declared_Value__c=selShipment[0].Declared_Value__c; } else{ }
                if(Schema.sObjectType.Shipment__c.fields.Description__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Description__c.isUpdateable()) { shipment.Description__c=selShipment[0].Description__c;} else{}
                if(Schema.sObjectType.Shipment__c.fields.Invoice_Number__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Invoice_Number__c.isUpdateable()) { shipment.Invoice_Number__c=selShipment[0].Invoice_Number__c; } else{ }
                if(Schema.sObjectType.Shipment__c.fields.Tax_Number__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Tax_Number__c.isUpdateable()) { shipment.Tax_Number__c=selShipment[0].Tax_Number__c; } else{ }
                if(Schema.sObjectType.Shipment__c.fields.Bill_Number__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Bill_Number__c.isUpdateable()) { shipment.Bill_Number__c=selShipment[0].Bill_Number__c; } else{}
                if(Schema.sObjectType.Shipment__c.fields.Carrier_Forwarder__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Carrier_Forwarder__c.isUpdateable()) { shipment.Carrier_Forwarder__c = selShipment[0].Carrier_Forwarder__c;} else{}
                if(Schema.sObjectType.Shipment__c.fields.Purchase_Orders__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Purchase_Orders__c.isUpdateable()) { shipment.Purchase_Orders__c = selShipment[0].Purchase_Orders__c;} else{}
                if(Schema.sObjectType.Shipment__c.fields.Shipment_Type__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Shipment_Type__c.isUpdateable()) { shipment.Shipment_Type__c = selShipment[0].Shipment_Type__c; } else{ }
                if(Schema.sObjectType.Shipment__c.fields.UPS_Package_Type__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.UPS_Package_Type__c.isUpdateable()) { shipment.UPS_Package_Type__c = selShipment[0].UPS_Package_Type__c; } else{ }
                if(Schema.sObjectType.Shipment__c.fields.Product_Unit_Code__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Product_Unit_Code__c.isUpdateable()) { shipment.Product_Unit_Code__c = selShipment[0].Product_Unit_Code__c; } else{ }
                if(Schema.sObjectType.Shipment__c.fields.Name.isCreateable() && Schema.sObjectType.Shipment__c.fields.Name.isUpdateable()) { shipment.Name=selShipment[0].Name; } else{ }
                if(selShipment[0].Id!=null){ Shipment.Id=selShipment[0].Id; }
            }
            Decimal totalPackQty = 0;
            if(Packages.size()>0){
                for(Package__c pK : Packages) {
                    system.debug('Package_Quantity__c : '+pK.Package_Quantity__c);
                    totalPackQty += pK.Package_Quantity__c;
                }
                if(Packages[0].Logistic__c!= null) {/*recordIdMap.get('LO') != null */if(Schema.sObjectType.Shipment__c.fields.Logistic__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Logistic__c.isUpdateable()) { Shipment.Logistic__c =Packages[0].Logistic__c;} else{ } // recordIdMap.get('LO');

                    if(Packages[0].Logistic__r.Order_S__c != null){if(Schema.sObjectType.Shipment__c.fields.Order__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Order__c.isUpdateable()) { Shipment.Order__c = Packages[0].Logistic__r.Order_S__c;   } else{ }
                    }
                    if(Schema.sObjectType.Shipment__c.fields.Package__c.isCreateable() && Schema.sObjectType.Package__c.fields.Logistic__c.isUpdateable()){Shipment.Package__c =Packages[0].Id;} else{ }

                } else //if(recordIdMap.get('SR') != null)
                {
                    if(Schema.sObjectType.Shipment__c.fields.Name.isCreateable() && Schema.sObjectType.Shipment__c.fields.Name.isUpdateable()) { Shipment.Name = 'SR-Shipment'; } else{ }if(Packages[0].Return_Merchandise_Authorisation__c != null){if(Schema.sObjectType.Shipment__c.fields.Return_Merchandise_Authorisation__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Return_Merchandise_Authorisation__c.isUpdateable()) { Shipment.Return_Merchandise_Authorisation__c = Packages[0].Return_Merchandise_Authorisation__c;} else{ }//recordIdMap.get('SR');
                    }

                    if(Packages[0].Order__c != null){if(Schema.sObjectType.Shipment__c.fields.Order__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Order__c.isUpdateable()) { Shipment.Order__c = Packages[0].Order__c;    } else{ }
                    }
                }
            }
            if(Schema.sObjectType.Shipment__c.fields.Total_Package_items__c.isCreateable() && Schema.sObjectType.Shipment__c.fields.Total_Package_items__c.isUpdateable())  Shipment.Total_Package_items__c = totalPackQty;if(Schema.sObjectType.Shipment__c.isCreateable() && Schema.sObjectType.Shipment__c.isUpdateable()) { PreventRecursiveLedgerEntry.SOLI_SufficientStockCheck = false; PreventRecursiveLedgerEntry.SOLI_ApplyTaxes = false; PreventRecursiveLedgerEntry.SOLI_CalculateLogisticQuantity = false; PreventRecursiveLedgerEntry.SOLI_AllocateStock = false; PreventRecursiveLedgerEntry.SOLI_CreateMrpsOnExplode = false;  upsert Shipment; }

            wrapper.SSPicklist.add('--None--');Schema.DescribeFieldResult fieldResult4 = Shipment__c.Status__c.getDescribe();List<Schema.PicklistEntry> ssple = fieldResult4.getPicklistValues(); wrapper.shipmentStageOption.add(new selectOptions('--None--',''));for (Schema.PicklistEntry f: ssple) {wrapper.SSPicklist.add(f.getLabel());wrapper.shipmentStageOption.add(new selectOptions(f.getLabel(), f.getValue()));
            }

            String shipmentId = '';if(Shipment.Id!=null) shipmentId=  Shipment.Id;if(String.isNotEmpty(shipmentId)){Shipment =   [Select Id,Name,Shipment_Date__c,Status__c,Shipment_Type__c,Shipment_Delivery_Date__c,Supplier__c,
                              Tracking_Number__c,TrackingNumber__c,Shipment_Identification_Number__c,Shipping_Amount__c,Carrier_Forwarder__c,Purchase_Orders__c,
                              Admin_Shipping_Amount__c,Declared_Value__c,Description__c,UPS_Package_Type__c,Product_Unit_Code__c,Received_By__c
                              From Shipment__c where Id=:shipmentId];

                for(Package__c pac : Packages) { if(Schema.sObjectType.Package__c.fields.Shipment__c.isUpdateable()) pac.Shipment__c = Shipment.Id;if(Schema.sObjectType.Package__c.fields.Status__c.isUpdateable()) pac.Status__c = Shipment.Status__c;
                   // if(Schema.sObjectType.Package__c.fields.Tracking_Number__c.isUpdateable()) pac.Tracking_Number__c = Shipment.Tracking_Number__c;

                }
            }
            if(Packages.size() > 0) { if(Schema.sObjectType.Package__c.isUpdateable()) {  update Packages; } else{ } }

            // Adding below code to assign tracking number in sales order.

            Order Ord = new Order();if(Packages.size()>0){

                // Adding below code to assign tracking number in Standard order.
                if(Packages[0].Order__c!=null){if(Packages[0].Order__r.Id!=null){ Ord = Database.query('select Id, Name, Shipped_Quantity__c,Total_Logistic_Quantity_U__c,Tracking_Number__c,Status from Order where (Id =\'' + String.escapeSingleQuotes(Packages[0].Order__r.Id) + '\') Limit 1'); if(Schema.sObjectType.Order.fields.Tracking_Number__c.isUpdateable()) { Ord.Tracking_Number__c = Shipment.TrackingNumber__c; } else{ }
                                                            system.debug('Shipment.Status__c : '+Shipment.Status__c);
                                                            if(Ord.Total_Logistic_Quantity_U__c == Ord.Shipped_Quantity__c && Schema.sObjectType.Order.fields.Status.isUpdateable()) { Ord.Status= Shipment.Status__c; } else{ }
                                                             system.debug('Ord.Status : '+Ord.Status);
                                                            if(Schema.sObjectType.Order.isUpdateable()) {update Ord;}else{ } }//Ord.Status='Shipped';
                }
                if(Packages[0].Order__c  == null && Packages[0].Logistic__c != null){ List<Logistic_Line_Item__c> loglist = [Select Id,Name,Order_Product__r.OrderId from Logistic_Line_Item__c where Logistic__c = : Packages[0].Logistic__c]; set<Id> standOrder = new set<Id>(); set<Id> SalesOrderIds = new set<Id>(); for(Logistic_Line_Item__c log : loglist){ if(log.Order_Product__r.OrderId != null ) standOrder.add(log.Order_Product__r.OrderId); } if(standOrder.size() > 0){ List<Order> ordList = Database.query('select Id, Name, Shipped_Quantity__c,Total_Logistic_Quantity_U__c,Tracking_Number__c,Status from Order where Id In :standOrder Limit 1'); for(Order so : ordList){ so.Tracking_Number__c = Shipment.TrackingNumber__c; if(so.Total_Logistic_Quantity_U__c == so.Shipped_Quantity__c) so.Status='Shipped'; }
                         //update ordList;
                    	//List<SObject> sObjects = new List<SObject>{bpla};
                        //List<Order> orderToUpsert = (List<Order>)Security.stripInaccessible(AccessType.UPDATABLE, ordList).getRecords();update orderToUpsert;

                        List<SObject> safeOrdList = FLSHelper.getSafeRecords(
                                ordList,
                                'Order',
                                AccessType.UPDATABLE
                            );
                            List<Order> typedOrdList = new List<Order>();
                            for (SObject sO : safeOrdList) {
                                typedOrdList.add((Order)sO);
                            }
                            if (!typedOrdList.isEmpty()) {
                                System.debug('bfr update 2 ');
                                update typedOrdList; // or insert/update as needed
                                System.debug('Afr update 2');
                            }
                    } }
            }
            if(String.isNotEmpty(shipmentId)){system.debug('shipmentidd--'+shipmentId); wrapper.shipment=[Select Id,Name,Shipment_Date__c,Tax_Number__c,Status__c,Bill_Number__c,Invoice_Number__c,Shipment_Type__c,Shipment_Delivery_Date__c,Supplier__c,
                                  Tracking_Number__c,TrackingNumber__c,Shipment_Identification_Number__c,Shipping_Amount__c,Carrier_Forwarder__c,Purchase_Orders__c,
                                  Admin_Shipping_Amount__c,Declared_Value__c,Description__c,Received_By__c,UPS_Package_Type__c,Product_Unit_Code__c
                                  From Shipment__c where Id=:shipmentId];
            }
            if(wrapper.shipment.size()>0){ if(wrapper.shipment[0].Purchase_Orders__c != null) { wrapper.showPO = false;} else{ wrapper.showPO = true; } } else{ wrapper.showPO = true; }
            //if(wrapper.shipment[0].Id != null && wrapper.shipment[0].Id != '')
            if(wrapper.shipment.size()>0 && Packages.size()>0) {

                if(Packages[0].Order__c != null) wrapper.shipment[0].Received_By__c=Packages[0].Order__r.Customer_Name__c;
            }
            Wrapper.DT=system.now();
        }catch (Exception e){ system.debug('Error Occured : '+e.getLineNumber()+ ' Message : '+e.getMessage()); wrapper.errMsg = 'Error Occured : '+e.getLineNumber()+ ' Message : '+e.getMessage();  }
        return wrapper;
    }

    @AuraEnabled
    public static wrapper saveSF(String pupSF,String recordType,String selShipment1,String imageData ,String SelPackage1,Boolean CreateLogistic){
        Wrapper wrapper=new Wrapper();
        try{
            List<Shipment__c> selShipment = new  List<Shipment__c>();
            if(String.isNotEmpty(selShipment1)) selShipment = (List<Shipment__c>) JSON.deserialize(selShipment1, List<Shipment__c>.class);
            List<Package__c> SelPackage = new List<Package__c>();
            if(String.isNotEmpty(SelPackage1)) SelPackage = (List<Package__c>) JSON.deserialize(SelPackage1, List<Package__c>.class);
            set<Id> SelPackageIds = new  set<Id>();
            String pid = '';

            if(SelPackage.size()>0){
                for(Package__c p : SelPackage) SelPackageIds.add(p.id);
                pid = SelPackage[0].Id;
            }

            if(CreateLogistic){
                List<Package_List__c> pckg=[Select Id,Status__c, MRP_Material_Requirement_Planning__c, MRP_Material_Requirement_Planning__r.MRP_Product__c, MRP_Material_Requirement_Planning__r.MRP_Product__r.Name,Logistic_Line_Item__c,Delivered_Quantity__c from Package_List__c where Package__c IN : SelPackageIds];
                Set<String> loloids=new Set<String>();
                for(Package_List__c pkglist : pckg ) loloids.add(pkglist.Logistic_Line_Item__c);

                List<Logistic_Line_Item__c> LOLIS=[Select Id,Packed_Quantity__c,Shipped_Quantity__c,DeliveredQuantity__c From Logistic_Line_Item__c where Id in: loloids ];
                for(integer i=0;i<LOLIS.size();i++ ){
                    if(pckg[i].Status__c=='Item(s) Missing'){ if(Schema.sObjectType.Logistic_Line_Item__c.fields.Packed_Quantity__c.isUpdateable()) LOLIS[i].Packed_Quantity__c   = pckg[i].Delivered_Quantity__c; if(Schema.sObjectType.Logistic_Line_Item__c.fields.DeliveredQuantity__c.isUpdateable()) LOLIS[i].DeliveredQuantity__c = pckg[i].Delivered_Quantity__c; if(Schema.sObjectType.Package_List__c.fields.Quantity__c.isUpdateable()) pckg[i].Quantity__c = pckg[i].Delivered_Quantity__c; }
                    /*if(pckg[i].Status__c=='Delivered' && Schema.sObjectType.Logistic_Line_Item__c.fields.DeliveredQuantity__c.isUpdateable()){
                        if(LOLIS[i].DeliveredQuantity__c==null)LOLIS[i].DeliveredQuantity__c=0;
                        LOLIS[i].DeliveredQuantity__c += pckg[i].Delivered_Quantity__c;
                    }*/
                }
                PreventRecursiveLedgerEntry.SOLI_SufficientStockCheck = false; PreventRecursiveLedgerEntry.SOLI_ApplyTaxes = false; PreventRecursiveLedgerEntry.SOLI_CalculateLogisticQuantity = false; PreventRecursiveLedgerEntry.SOLI_AllocateStock = false; PreventRecursiveLedgerEntry.SOLI_CreateMrpsOnExplode = false;
                if(Schema.sObjectType.Logistic_Line_Item__c.isUpdateable()){ update LOLIS;} else{ wrapper.errMsg = 'User cannot update logistic linitem';}
                if(Schema.sObjectType.Package_List__c.isUpdateable()) { update pckg; } else{ wrapper.errMsg = 'User cannot update packlists';}
            }

            List<Shipment_Flow__c> pickupSF = new List<Shipment_Flow__c>();
            if(String.isNotEmpty(pupSF)) pickupSF = (List<Shipment_Flow__c>) JSON.deserialize(pupSF,list<Shipment_Flow__c> .class);

            Shipment_Flow__c PSF = new Shipment_Flow__c();
            if(pickupSF.size()>0) PSF = pickupSF[0];

            Id RT; if(String.isNotEmpty(recordType)) RT = Schema.SObjectType.Shipment_Flow__c.getRecordTypeInfosByDeveloperName().get(recordType).getRecordTypeId();
            if(RT != null) PSF.RecordTypeId=RT;
            if(PSF.Shipment__c == null){ PSF.Shipment__c=selShipment[0].Id; }


            Order Ord = new Order();
            if(SelPackage.size()>0){

                if(SelPackage[0].Order__r.Id!=null){
                    Ord = Database.query('select Id, Name, Status, Total_Logistic_Quantity_U__c,Shipped_Quantity__c,Tracking_Number__c from Order where (Id =\'' + String.escapeSingleQuotes(SelPackage[0].Order__r.Id) + '\') Limit 1');
                }
                if( SelPackage[0].Order__c  == null && SelPackage[0].Logistic__c != null){
                    List<Logistic_Line_Item__c> loglist = [Select Id,Name,Order_Product__r.OrderId from Logistic_Line_Item__c where Logistic__c = : SelPackage[0].Logistic__c]; set<Id> standOrder = new set<Id>();  for(Logistic_Line_Item__c log : loglist){ if(log.Order_Product__r.OrderId != null ) standOrder.add(log.Order_Product__r.OrderId); }
                    system.debug('standOrder : '+standOrder);
                    system.debug('recordType : '+recordType);
                    if(standOrder.size() > 0){ List<Order> ordList = Database.query('select Id, Name, Shipped_Quantity__c,Total_Logistic_Quantity_U__c,Tracking_Number__c,Status from Order where Id In :standOrder Limit 1'); for(Order so : ordList){ if(so.Total_Logistic_Quantity_U__c == so.Shipped_Quantity__c){ if(recordType=='Delivery') so.Status='Delivered';  else so.Status='Picked Up';
                            }
                        }
                        //update ordList;
                        //List<SObject> sObjects = new List<SObject>{bpla};
                       // List<Order> orderToUpsert = (List<Order>)Security.stripInaccessible(AccessType.UPDATABLE, ordList).getRecords();
                        //update orderToUpsert;
                        List<SObject> safeOrdList = FLSHelper.getSafeRecords(
                                ordList,
                                'Order',
                                AccessType.UPDATABLE
                            );
                            List<Order> typedOrdList = new List<Order>();
                            for (SObject sO : safeOrdList) {
                                typedOrdList.add((Order)sO);
                            }
                            if (!typedOrdList.isEmpty()) {
                                System.debug('bfr update ordList 1');
                                update typedOrdList; // or insert/update as needed
                                System.debug('Afr update orderList 1');
                            }
                    }
                }
            }
            if(recordType=='Delivery'){
                if(Schema.sObjectType.Shipment__c.fields.Status__c.isUpdateable()) selShipment[0].Status__c='Delivered';
                //added by abuzar on 07-10-2025 for updating the delivery date field only the below 1 line
                if(Schema.sObjectType.Shipment__c.fields.Shipment_Delivery_Date__c.isUpdateable()) selShipment[0].Shipment_Delivery_Date__c = System.today();

              
                wrapper.Delivered=False;
                if(Schema.sObjectType.Shipment_Flow__c.fields.Name.isCreateable() && Schema.sObjectType.Shipment_Flow__c.fields.Name.isUpdateable()) PSF.Name=selShipment[0].Name+selShipment[0].Received_By__c;
                if(Schema.sObjectType.Shipment_Flow__c.fields.Shipment_Flow_Status__c.isCreateable() && Schema.sObjectType.Shipment_Flow__c.fields.Shipment_Flow_Status__c.isUpdateable()) PSF.Shipment_Flow_Status__c='Delivered';
                for(Package__c p : SelPackage) if(Schema.sObjectType.Package__c.fields.Status__c.isUpdateable()) p.Status__c='Delivered';
            }
            else{
                if(SelPackage[0].Order__r.Id!=null && (Ord.Total_Logistic_Quantity_U__c == Ord.Shipped_Quantity__c) && Schema.sObjectType.Order.fields.Status.isUpdateable())   Ord.Status='Picked Up';if(Schema.sObjectType.Shipment__c.fields.Status__c.isUpdateable()) selShipment[0].Status__c='Picked Up';for(Package__c p : SelPackage) if(Schema.sObjectType.Package__c.fields.Status__c.isUpdateable()) p.Status__c='Picked Up';
            }
            PreventRecursiveLedgerEntry.SOLI_SufficientStockCheck = false; PreventRecursiveLedgerEntry.SOLI_ApplyTaxes = false; PreventRecursiveLedgerEntry.SOLI_CalculateLogisticQuantity = false; PreventRecursiveLedgerEntry.SOLI_AllocateStock = false; PreventRecursiveLedgerEntry.SOLI_CreateMrpsOnExplode = false;

            if(SelPackage[0].Order__r.Id!=null && Schema.sObjectType.Order.fields.Status.isUpdateable()){ update Ord; } else{ wrapper.errMsg = 'User is not allowed to update order'; }
            if(Schema.sObjectType.Shipment_Flow__c.isCreateable() && Schema.sObjectType.Shipment_Flow__c.isUpdateable()) { upsert PSF; } else{wrapper.errMsg = 'uers cannot update shipment flow';}
            if(Schema.sObjectType.Shipment__c.isUpdateable()) { update selShipment; }  else{ }
            if(Schema.sObjectType.Package__c.isUpdateable()) { update SelPackage; } else{ }

            List<Logistic__c> logistic = new List<Logistic__c>();
            if(SelPackage.size()>0) if(SelPackage[0].Logistic__c != null) logistic=[Select Id from Logistic__c where id=:SelPackage[0].Logistic__c ];
            List<Package__c> allpckgs = new List<Package__c>();
            if(logistic.size()>0) if(logistic[0].Id != null) allpckgs =[Select id,Status__c from Package__c where Logistic__c=:logistic[0].Id];
            integer count=0;
            if(allpckgs.size()>0){
                for(Package__c pck : allpckgs){
                    if(pck.Status__c=='Delivered'){
                        count=count+1;
                    }
                }
            }
            /*'count==>'+count+' ,allpckgs size==>'+allpckgs.size());*/
            if(count==allpckgs.size()){
                PreventRecursiveLedgerEntry.SOLI_SufficientStockCheck = false; PreventRecursiveLedgerEntry.SOLI_ApplyTaxes = false; PreventRecursiveLedgerEntry.SOLI_CalculateLogisticQuantity = false; PreventRecursiveLedgerEntry.SOLI_AllocateStock = false; PreventRecursiveLedgerEntry.SOLI_CreateMrpsOnExplode = false;


                if(SelPackage[0].Order__c != null){
                    Ord=[select Id, Name,Status, Total_Logistic_Quantity_U__c,Shipped_Quantity__c,Tracking_Number__c from Order where Id =: SelPackage[0].Order__c  Limit 1]; if(Ord.Total_Logistic_Quantity_U__c == Ord.Shipped_Quantity__c && Schema.sObjectType.Order.fields.Status.isUpdateable()) Ord.Status='Delivered'; system.debug('Ord.Status : '+Ord.Status); update Ord;
                   // if(Schema.sObjectType.Order.isUpdateable()) { update Ord; }else{}
                }
            }
            wrapper.allSF=[Select Id,Name,Time__c,Shipment_Flow_Status__c From Shipment_Flow__c where Shipment__c=:selShipment[0].Id  Order By createdDate ASC];String name='Signature - '+selShipment[0].Name;try{if(imageData!=null && imageData!=''){
                    system.debug('Inside image data ');
                    captureSignature(imageData,selShipment[0].id,name);

                }
            }catch(Exception e){ system.debug('arshad exception~>'+e.getMessage()+' at line~>'+e.getLineNumber()); /*'Exception occured.');*/}wrapper.shipment=[Select Id,Name,Shipment_Date__c,Status__c,Shipment_Type__c,Shipment_Delivery_Date__c,Supplier__c,
                              Tracking_Number__c,TrackingNumber__c,Shipment_Identification_Number__c,Shipping_Amount__c,
                              Admin_Shipping_Amount__c,Declared_Value__c,Description__c,Received_By__c
                              From Shipment__c where Id=:selShipment[0].Id];

            Id DeliveryRT; DeliveryRT = Schema.SObjectType.Shipment_Flow__c.getRecordTypeInfosByDeveloperName().get('Delivery').getRecordTypeId();

            if(recordType=='Delivery'){wrapper.deliveryshipmentFlow=[Select Id,Name,Shipment_Flow_Status__c,Shipment__c,Transportation_Allocation__c,Time__c,Shipping_point__c,Description__c From Shipment_Flow__c where Shipment__c=:selShipment[0].Id and RecordTypeId=:DeliveryRT];  wrapper.Attachments = [Select Id, Name, ParentId, ContentType From Attachment Where ParentId  =:selShipment[0].Id AND Name=:name Order By CreatedDate Asc];
            }
        }catch(Exception e){ wrapper.errMsg  = ' Error Occured : '+e.getMessage()+' at line : '+e.getLineNumber();
        }
        return wrapper;
    }

    public static void captureSignature(String imageData, String recId, String name) {
        try {
            system.debug('Inside capture signature ');
            system.debug('recId '+recId);
            system.debug('name '+name);
             system.debug('imageData '+imageData);
            String imgSig=imageData;

            if (imageData != null && imageData.contains(',')) {
                imgSig=imgSig.substringAfter(',');}
             Blob decodedImage = EncodingUtil.base64Decode(imgSig);
            system.debug('decodedImage '+decodedImage);

            Attachment a = new Attachment(ParentId = recId, Body =decodedImage, ContentType = 'image/png', Name=name);
            try {
                if(Schema.sObjectType.Attachment.isCreateable()) {insert a;//DMLManager.insertAsUser(a);
                    String attachmentId = a.Id;  // Capture the ID of the newly created attachment
                    System.debug('Attachment created successfully with ID: ' + attachmentId);

                } else{system.debug('Inside else '); }

            } catch(DMLException ex) { system.debug(' Error Occured : '+ex.getMessage()+' at line : '+ex.getLineNumber());/*'FAILURE'+ex)*/ }       } catch(Exception e) {/*'Error==>'+e)*/}

    }

    @AuraEnabled
    public static wrapper DeleteShipF(String currentSFID,String selShipment1){
        Wrapper wrapper=new Wrapper();
        List<Shipment__c> selShipment = (List<Shipment__c>) JSON.deserialize(selShipment1, List<Shipment__c>.class);
        if(currentSFID != null && currentSFID != '' && Shipment_Flow__c.sObjectType.getDescribe().isDeletable()) { delete new Shipment_Flow__c(Id = currentSFID); } else{ }
        wrapper.allSF=[Select Id,Name,Time__c,Shipment_Flow_Status__c From Shipment_Flow__c where Shipment__c=:selShipment[0].Id Order By createdDate ASC ];

        return wrapper;
    }

   @AuraEnabled
    public static wrapper EditShipF(String currentSFID,String selShipment1){
        Wrapper wrapper=new Wrapper();
        List<Shipment__c> selShipment = (List<Shipment__c>) JSON.deserialize(selShipment1, List<Shipment__c>.class);
        wrapper.EdtSF=[ Select Id,Name,RecordTypeId,Shipment_Flow_Status__c,Shipment__c,Transportation_Allocation__c,Time__c,Shipping_point__c,Description__c
                       From Shipment_Flow__c where Id=:currentSFID ];
        RecordType RT=[Select Id,DeveloperName From  RecordType where Id=:wrapper.EdtSF[0].RecordTypeId];
        wrapper.RT=RT.DeveloperName;
        return wrapper;
    }

    @AuraEnabled
    public static wrapper getAddress(String packageID){
        Wrapper wrapper=new Wrapper();
        wrapper.address = [Select Id, Name, Customer__c, Contact__c, Active__c,
                           Is_Shipping_Address__c, Is_Billing_Address__c, Address_Line1__c,
                           Address_Line2__c, Address_Line3__c, City__c, Country__c,
                           State__c, Postal_Code__c, Contact__r.Company__c, Contact__r.Name,
                           Contact__r.Email,Contact__r.phone From Address__c where Id=:packageID];

        return wrapper;
    }

    @AuraEnabled
    public static wrapper updatepackageList(String pacStrId,String packStr,String counts,String quantityValues){Wrapper wrapper=new Wrapper();
        /*('packageId===>'+packageId);
'packList==>'+packList);
('counts==>'+counts);*/
        List<packWrapper> pckList=new List<packWrapper>(); List<integer> c=new List<integer>(); list<Package__c> packageId=(list<Package__c>) JSON.deserialize(pacStrId, list<Package__c> .class);list<packWrapper> packList=(list<packWrapper>) JSON.deserialize(packStr, list<packWrapper> .class); list<Integer> quantityNew=(list<Integer>) JSON.deserialize(quantityValues, list<Integer> .class); list<Integer> countsNew=(list<Integer>) JSON.deserialize(counts, list<Integer> .class); List<Package_List__c> pack2upsert = new List<Package_List__c>();for(integer i=0;i<countsNew.size();i++){ pack2upsert.add(packList[countsNew[i]].pack); system.debug('pack2upsert[i].RemaingQuantity__c : '+pack2upsert[i].RemaingQuantity__c); system.debug('pack2upsert[i].Delivered_Quantity__c : '+pack2upsert[i].Delivered_Quantity__c); /*pckList.add(packList[countsNew[i]]);*/ if(pack2upsert[i].Delivered_Quantity__c==null){pack2upsert[i].Delivered_Quantity__c=0;} if((pack2upsert[i].RemaingQuantity__c+pack2upsert[i].Delivered_Quantity__c)<= pack2upsert[i].Quantity__c) { if(Schema.sObjectType.Package_List__c.fields.Delivered_Quantity__c.isUpdateable())   pack2upsert[i].Delivered_Quantity__c=pack2upsert[i].RemaingQuantity__c+pack2upsert[i].Delivered_Quantity__c; } system.debug('pack2upsert[i].Delivered_Quantity__c after: '+pack2upsert[i].Delivered_Quantity__c); /*if( pack2upsert[i].Delivered_Quantity__c< pack2upsert[i].Quantity__c) { if(Schema.sObjectType.Package_List__c.fields.Status__c.isUpdateable()) pack2upsert[i].Status__c='Item(s) Missing';} else { pack2upsert[i].Status__c='Delivered';}*/ }  PreventRecursiveLedgerEntry.SOLI_SufficientStockCheck = false; PreventRecursiveLedgerEntry.SOLI_ApplyTaxes = false; PreventRecursiveLedgerEntry.SOLI_CalculateLogisticQuantity = false; PreventRecursiveLedgerEntry.SOLI_AllocateStock = false; PreventRecursiveLedgerEntry.SOLI_CreateMrpsOnExplode = false;

        if(Schema.sObjectType.Package_List__c.isUpdateable()){ update pack2upsert; }else{ }List<Package_List__c> pckg=[Select Id,Status__c, MRP_Material_Requirement_Planning__c, MRP_Material_Requirement_Planning__r.MRP_Product__c, MRP_Material_Requirement_Planning__r.MRP_Product__r.Name,Logistic_Line_Item__c,Delivered_Quantity__c from Package_List__c where Id IN : pack2upsert];

        Set<String> loloids=new Set<String>();for(Package_List__c pkglist : pckg) loloids.add(pkglist.Logistic_Line_Item__c);List<Logistic_Line_Item__c> LOLIS=[Select Id,Packed_Quantity__c,Shipped_Quantity__c,DeliveredQuantity__c From Logistic_Line_Item__c where Id in: loloids ];for(Logistic_Line_Item__c loli : LOLIS){ for(Package_List__c pkglist : pckg){ if(loli.Id == pkglist.Logistic_Line_Item__c){ if(loli.DeliveredQuantity__c == null) loli.DeliveredQuantity__c = 0; if(Schema.sObjectType.Logistic_Line_Item__c.fields.DeliveredQuantity__c.isUpdateable())  loli.DeliveredQuantity__c = loli.DeliveredQuantity__c + pkglist.Delivered_Quantity__c; } } }

        if(LOLIS.size() > 0 && Schema.sObjectType.Logistic_Line_Item__c.isUpdateable()) update LOLIS;List<packWrapper> pcwrp = new List<packWrapper>();List<Package_List__c> pklst=[Select Id,Active__c,Order_Product__r.Product2.Name ,Quantity__c, MRP_Material_Requirement_Planning__c, MRP_Material_Requirement_Planning__r.MRP_Product__c, MRP_Material_Requirement_Planning__r.MRP_Product__r.Name, Order_Product__r.Quantity ,Delivered_Quantity__c,Status__c,RemaingQuantity__c, RMA_Line_Item__r.Product__r.Name, RMA_Line_Item__r.Quantity_Return__c,Transfer_Order_Line_Item__c,Transfer_Order_Line_Item__r.Products__r.Name From Package_List__c where Package__c IN : packageId ]; for(Package_List__c pc : pklst){ pcwrp.add(new packWrapper(pc,false)); } wrapper.packageList = pcwrp; Set<String> checkDelivered=new Set<String>(); for(integer i=0;i<wrapper.packageList.size();i++) { if(wrapper.packageList[i].pack.Status__c!=null){ checkDelivered.add(wrapper.packageList[i].pack.Status__c);} } if(checkDelivered.contains('Item(s) Missing')) {wrapper.hideDeliveredTab=False;}   if(checkDelivered.size()==0){wrapper.hideDeliveredTab=false;} return wrapper;
    }

    @AuraEnabled
    public static  List<Attachment> uploadFile(String parent, String fileName, String base64Data, String contentType,String pckgForSoId1) {
        try{
            List<Package__c> pckgForSoId = (List<Package__c>) JSON.deserialize(pckgForSoId1, List<Package__c>.class);
            System.debug('pckgForSoId : '+pckgForSoId.size());
            base64Data = EncodingUtil.urlDecode(base64Data, 'UTF-8');
            Attachment a = new Attachment();
            if(Schema.sObjectType.Attachment.fields.parentId.isCreateable()) a.parentId = parent;
            if(Schema.sObjectType.Attachment.fields.Body.isCreateable()) a.Body = EncodingUtil.base64Decode(base64Data);
            if(Schema.sObjectType.Attachment.fields.Name.isCreateable()) a.Name = fileName;
            if(Schema.sObjectType.Attachment.fields.ContentType.isCreateable()) a.ContentType = contentType;
            if(Schema.sObjectType.Attachment.isCreateable()) { insert a; } else{ }
            if(pckgForSoId.size() > 0){
                Attachment aForSO = new Attachment();
                if(Schema.sObjectType.Attachment.fields.parentId.isCreateable() && pckgForSoId[0].Order__c != null) aForSO.parentId = pckgForSoId[0].Order__c;  else if(Schema.sObjectType.Attachment.fields.parentId.isCreateable() && pckgForSoId[0].Transfer_Order__c != null) aForSO.parentId = pckgForSoId[0].Transfer_Order__c;
                if(Schema.sObjectType.Attachment.fields.Body.isCreateable()) aForSO.Body = EncodingUtil.base64Decode(base64Data);  if(Schema.sObjectType.Attachment.fields.Name.isCreateable()) aForSO.Name = fileName; if(Schema.sObjectType.Attachment.fields.ContentType.isCreateable()) aForSO.ContentType = contentType;
                if(Schema.sObjectType.Attachment.isCreateable() && aForSO.parentId != null) { insert aForSO; } else{ }
            }
            List<Attachment> MYATS = [Select Id, Name, ParentId, ContentType From Attachment Where ParentId  =:parent Order By CreatedDate Asc];
            return MYATS;
        }catch(Exception e){ System.debug('Exception ~> '+ e.getMessage()+'; at line ~> '+e.getStackTraceString()); throw new AuraHandledException(e.getMessage()); }
    }

    @AuraEnabled
    public static List<Note> SaveNotes(String NN, String regID){
        Note myNote = (Note) JSON.deserialize(NN, Note.class); wrapper wrapper=new wrapper();
        try{ if(Schema.sObjectType.Note.isCreateable() && Schema.sObjectType.Note.isUpdateable()){ upsert myNote; } else{ }  } catch(Exception e) { /*Errro=>'+e.getMessage()); */ }
        List<Note> MYATS = [Select Id, Title, ParentId From Note Where ParentId=:regID Order By CreatedDate Asc];
        return MYATS;
    }

    @AuraEnabled
    public static wrapper  DeleteAT(String RAId, String ObjName,String pckgForSoId1,String index){
        List<Package__c> pckgForSoId = (List<Package__c>) JSON.deserialize(pckgForSoId1, List<Package__c>.class);
        String soid=null;//pckgForSoId[0].Logistic__r.Sales_Order__c;
        Integer recIndex=Integer.valueOf(index);
        Wrapper wrapper=new Wrapper();
        try{ String query = 'select Id from ' +String.escapeSingleQuotes(ObjName)+ ' Where Id =:RAId';
            SObject AT = Database.query(query); List<SObject> SoAT=new List<SObject>();
            //if(ObjName=='Attachment'){ SoAT=[Select id from Attachment where ParentId=:soid Order By CreatedDate Asc ]; }else{ SoAT=[Select id from Note where ParentId=:soid  Order By CreatedDate Asc]; } SObjectType sObjType = ((SObject) Type.forName(ObjName).newInstance()).getSObjectType(); if(sObjType.getDescribe().isDeletable()){ delete AT;}else{/*No access*/} if(SoAT.size()>0){ List<SObject> So=new List<SObject>(); So.add(SoAT[recIndex]); if(sObjType.getDescribe().isDeletable()){ delete So;}else{/*No access*/} }
           } catch(Exception e) { /*'Errorr occured...'+e.getMessage());*/  }
        return wrapper;
    }

    public class selectOptions {
        @AuraEnabled public String label     { get; set; } @AuraEnabled public String value     { get; set; } @AuraEnabled public Boolean selected { get; set; }

        public selectOptions(String lab, string val) {
            label = lab;
            value = val;
            //selected = false;
        }
        public selectOptions(String lab, string val, Boolean sel) { label = lab; value = val; selected = sel;
        }
    }

    global class Wrapper{
        @AuraEnabled public String RT {get;set;}
        @AuraEnabled public Boolean Delivered {get;set;}
        @AuraEnabled public Boolean isSoliPresent {get;set;}
        @AuraEnabled public List<Shipment_Flow__c> allSF { get;set;}
        @AuraEnabled public List<Shipment_Flow__c> EdtSF {get;set;}
        @AuraEnabled public List<Selectoptions> shipmentStageOption { get;set;}
        @AuraEnabled public List<Selectoptions> pckLstStatus { get;set;}
        @AuraEnabled public List<Selectoptions> STPickList {get;set;}
        @AuraEnabled public List<Selectoptions> SFSPKLST {get;set;}
        @AuraEnabled public List<Selectoptions> pckLstSts {get;set;}
         @AuraEnabled public List<SelectOptions> WeightUnit                           { get; set; }
         @AuraEnabled public List<SelectOptions> DimensionUnit  { get; set; }
        @AuraEnabled public List<Package__c> fetchPackage    { get; set;}
        @AuraEnabled public List<Address__c> address     { get; set;}
        @AuraEnabled public List<Address__c> fromaddress     { get; set;}
        @AuraEnabled public List<Address__c> toaddress       { get; set;}
        @AuraEnabled public List<Shipment__c> shipment       { get; set; }
        @AuraEnabled  public List<Shipment_Flow__c> pickupshipmentFlow              { get; set; }
        @AuraEnabled  public List<Shipment_Flow__c> deliveryshipmentFlow            { get; set; }
        @AuraEnabled  public List<Shipment_Flow__c> dropoffshipmentFlow             { get; set; }
        @AuraEnabled  public List<String> shipmentTypePicklist      {get;set;}
        @AuraEnabled  public List<String> packageTypePicklist      {get;set;}
        @AuraEnabled  public List<String> productUnitPicklist      {get;set;}
        @AuraEnabled  public List<String> SSPicklist      {get;set;}
        @AuraEnabled  public List<String> SFSPicklist      {get;set;}
        @AuraEnabled  public List<String> pckListStatus      {get;set;}
        @AuraEnabled public List<Attachment> attachments {get;set;}
        @AuraEnabled public List<Boolean> renderFields {get;set;}
        @AuraEnabled public Boolean hideDeliveredTab {get;set;}
        @AuraEnabled public Boolean  showPO {get;set;}
        @AuraEnabled public List<packWrapper> packageList {get;set;}
        @AuraEnabled  public List<Attachment> allAttachments                       {get;set;}
        @AuraEnabled  public List<Note> Notes                                   {get;set;}
        @AuraEnabled  public DateTime DT                                   {get;set;}
        @AuraEnabled  public string errMsg                                   {get;set;}
        @AuraEnabled public Boolean showDimension                       {get;set;}
         @AuraEnabled public Boolean hideShipment                       {get;set;}//Asra 10/4/24
        public Wrapper(){
            hideDeliveredTab=True;
            packageList=new List<packWrapper>();
            attachments=new List<Attachment>();
            Delivered=True;
            isSoliPresent = True;
            allSF=new List<Shipment_Flow__c> ();
            EdtSF=new List<Shipment_Flow__c> ();
            shipmentStageOption = new List<Selectoptions>();
            pckLstStatus   = new List<Selectoptions>();
            STPickList = new List<Selectoptions>();
            SFSPKLST =new List<Selectoptions>();
            pckLstSts =new List<Selectoptions>();
            WeightUnit = new List<Selectoptions>();
            DimensionUnit = new List<Selectoptions>();
            fetchPackage = new List<Package__c>();
            fromaddress  = new List<Address__c>();
            address    = new List<Address__c>();
            toaddress    = new List<Address__c>();
            shipment     = new List<Shipment__c>();
            pickupshipmentFlow   = new List<Shipment_Flow__c>();
            deliveryshipmentFlow = new List<Shipment_Flow__c>();
            dropoffshipmentFlow  = new List<Shipment_Flow__c>();
            shipmentTypePicklist = new List<String>();
            packageTypePicklist = new List<String>();
            productUnitPicklist = new List<String>();
            SSPicklist = new List<String>();
            SFSPicklist = new List<String>();
            pckListStatus = new List<String>();
            renderFields = new List<Boolean>();
            allAttachments=new List<Attachment>();
            Notes=new List<Note>();
            showPO = true;
            errMsg = '';
            showDimension = false;
            hideShipment = false;//Asra 10/4/24

        }
    }

   public class packWrapper{ @AuraEnabled public Package_List__c pack  {get;set;} @AuraEnabled public Boolean selected            {get;set;} public packWrapper(Package_List__c pc,boolean yes){pack = pc; selected = yes;} }

}