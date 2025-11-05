({
        getAllDetails : function(cmp, event, helper) {
            var logIds = cmp.get("v.logisticIds");
            var logisticIds = logIds.split(",");
            var LIds = JSON.stringify(logisticIds);
            //alert('logisticIds : '+LIds);
            $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");

            var action = cmp.get("c.redirect2NextTab");
            action.setParams({LogisticIds:LIds});
            action.setCallback(this, function(response) {
                if (response.getState() === "SUCCESS") {

                    if(response.getReturnValue().soliWrapperList.length == 0 && cmp.get("v.navToPack")) {
                        cmp.createPacks();
                    }

                    console.log('success getAllDetails Pick : ',response.getReturnValue());
                    cmp.set("v.PreventChange", true);
                    //cmp.set("v.Container", response.getReturnValue());
                    cmp.set("v.SiteName", response.getReturnValue().SiteName);
                    cmp.set("v.Scanflow", response.getReturnValue().Allowscanning);
                    console.log('Scanflow : ',cmp.get("v.Scanflow"));
                    cmp.set('v.showStockAddress',response.getReturnValue().displayStockAddress);
                    cmp.set("v.ChannelName", response.getReturnValue().ChannelName);
                    cmp.set("v.ChannelId", response.getReturnValue().ChannelId);
                    cmp.set("v.Logistics", response.getReturnValue().LogisticRecs);
                    console.log('soliWrapperList~>'+JSON.stringify(response.getReturnValue().soliWrapperList));
                   // console.log('sorliwrapperlist.inventorystock~>'+JSON.stringify(response.getReturnValue().soliWrapperList[0].InventoryStock));
                    cmp.set("v.soliWrapperList", response.getReturnValue().soliWrapperList);
                    cmp.set("v.SerialIds2Exempt", response.getReturnValue().SerialIds2Exempt);
                    if(response.getReturnValue().SerialIds2Exempt!==null && response.getReturnValue().SerialIds2Exempt!==undefined){
                        var serials=response.getReturnValue().SerialIds2Exempt;
                        console.log('serList '+serials);
                        try{
                            if(serials){
                                    var formattedSerials2=serials.map(function(id) { return "'" + id.trim() + "'"; });
                                    console.log('formattedSerials2 ',formattedSerials2);
                                    if(formattedSerials2){
                                        var formattedSerials3=formattedSerials2.join(',');
                                        console.log('formattedSerials3',formattedSerials3);
                                        cmp.set("v.serialList",formattedSerials3);
                                        console.log('formattedSerials ',formattedSerials3);
                                    }
                                }                          
                            
                        }catch(e){
                            console.log('error-- ',JSON.stringify(e));
                        }
                        
                    }
                    cmp.set("v.stockMap", response.getReturnValue().stockMap);
                    console.log('stockMap~>'+JSON.stringify(response.getReturnValue().stockMap));
                    cmp.set("v.currentEmployee", response.getReturnValue().Employee);
                    cmp.set("v.selectedSite", response.getReturnValue().selectedSite);
                    //cmp.find("Site").set("v.options", response.getReturnValue().channelSites);
                    cmp.set("v.showSN", response.getReturnValue().showSN);
                    cmp.set("v.showBatch", response.getReturnValue().showBatch);
                    cmp.set("v.barcodeLocMsg", response.getReturnValue().barcodeLocMsg);
                    cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
                    cmp.set("v.PreventChange", false);
                    cmp.set("v.initialSTOLISerial", "");

                    cmp.set('v.BarcodeLabelhidden',response.getReturnValue().hideBarcodeLabel);
                    cmp.set('v.ShowLangOptionForPickSlip',response.getReturnValue().ShowLangOptionForPickSlip);
                    console.log('ShowLangOptionForPickSlip:',cmp.get('v.ShowLangOptionForPickSlip'));
                    cmp.set('v.ReplacePickSlipOrgURL',response.getReturnValue().ReplacePickSlipOrgURL);

                    //New code added by Arshad 18 Sep 2023 - to avoid heap size
                    try{
                        console.log('commitedSOLIIdsList ~>',response.getReturnValue().commitedSOLIIdsList);
                        var commitedSOLIIdsList = [];
                        commitedSOLIIdsList = response.getReturnValue().commitedSOLIIdsList;

                        console.log('commitedSOLIIdsList typeof~>'+typeof commitedSOLIIdsList);
                        console.log('commitedSOLIIdsList legnth~>'+commitedSOLIIdsList.length);
                        console.log('soliIds->'+ JSON.stringify(commitedSOLIIdsList));

                        if(commitedSOLIIdsList.length > 0){
                            console.log('inhere commitedSOLIIdsList');

                            var myaction = cmp.get("c.getcommitedSOLIs");
                            myaction.setParams({
                                "soliIds": JSON.stringify(commitedSOLIIdsList),
                            });
                            myaction.setCallback(this, function(resp){
                                if(resp.getState() === "SUCCESS"){
                                    console.log("doInit getcommitedSOLIs: ",resp.getReturnValue());
                                    console.log("doInit getcommitedSOLIs length: ",resp.getReturnValue().length);
                                    cmp.set('v.soliExistingList',resp.getReturnValue());
                                    console.log('inhere after setting soliExistingList');
                                    $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                                }else{
                                    var errors = resp.getError();
                                    console.log("server error in getcommitedSOLIs : ", JSON.stringify(errors));
                                    $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                                }
                            });
                            $A.enqueueAction(myaction);
                        }else{
                            console.log('inelse commitedSOLIIdsList');
                            $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                        }
                    }catch(e){
                        console.log('err~>'+e);
                        console.log('err occured commitedSOLIIdsList~>'+JSON.stringify(e));
                        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                    }

                    //$A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                }else{
                    var errors = response.getError();
                    console.log("redirect2NextTab server error : ", errors);
                    $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                }
            });
            $A.enqueueAction(action);
        },

        //added by Arshad 18 Sep 2023
        PreviousCommittedSOLI : function (component, event, helper) {
            try{
                console.log('PreviousCommittedSOLI called');
                var startIndexCommittedSOLI = component.get("v.startIndexCommittedSOLI");
                console.log('before start~>'+startIndexCommittedSOLI);
                startIndexCommittedSOLI -= 100;
                console.log('after start~>'+startIndexCommittedSOLI+' typeof~>'+typeof startIndexCommittedSOLI);
                component.set("v.startIndexCommittedSOLI",startIndexCommittedSOLI);

                var endIndexCommittedSOLI = component.get("v.endIndexCommittedSOLI");
                console.log('before end~>'+endIndexCommittedSOLI);
                endIndexCommittedSOLI -= 100;
                console.log('after end~>'+endIndexCommittedSOLI+' typeof~>'+typeof endIndexCommittedSOLI);
                component.set("v.endIndexCommittedSOLI",endIndexCommittedSOLI);
            }catch(e){
                console.log('err PreviousCommittedSOLI~>'+e);
            }

        },

        //added by Arshad 18 Sep 2023
        NextCommittedSOLI : function (component, event, helper) {
            try{
                console.log('NextCommittedSOLI called');
                var startIndexCommittedSOLI = component.get("v.startIndexCommittedSOLI");
                console.log('before start~>'+startIndexCommittedSOLI);
                startIndexCommittedSOLI += 100;
                console.log('after start~>'+startIndexCommittedSOLI+' typeof~>'+typeof startIndexCommittedSOLI);
                component.set("v.startIndexCommittedSOLI",startIndexCommittedSOLI);

                var endIndexCommittedSOLI = component.get("v.endIndexCommittedSOLI");
                console.log('before end~>'+endIndexCommittedSOLI);
                endIndexCommittedSOLI += 100;
                console.log('after end~>'+endIndexCommittedSOLI+' typeof~>'+typeof endIndexCommittedSOLI);
                component.set("v.endIndexCommittedSOLI",endIndexCommittedSOLI);
            }catch(e){
                console.log('err NextCommittedSOLI~>'+e);
            }
        },

        closeWarning : function (cmp, event, helper) {
            cmp.set('v.warningMSgError','');
        },

        // verifyScanCode : function (cmp, event, helper) {
        //     //  var scanedfield = cmp.get("v.scanValue");
        //     //  console.log('verifyScanCodes scanedfield : ',scanedfield);
        //     //  var editedFieldId = event.getSource().getLocalId();
        //     //console.log('verifyScanCodes editedFieldId : ',editedFieldId);
        //     console.log('Scanflow : ',cmp.get("v.Scanflow"));
        //     if(cmp.get("v.Scanflow")){
        //         var scan_Code = cmp.get("v.scanValue");
        //         cmp.set("v.exceptionError", "");
        //         cmp.set('v.warningMSgError','');
        //         console.log('scan_Code bfr: ',scan_Code);
        //         var mybarcode = scan_Code;
        //         console.log('PickMultiScreenInUse : ',cmp.get('v.PickMultiScreenInUse'));
        //         if(mybarcode != ''){
        //             cmp.set("v.exceptionError", '');
        //             //alert(mybarcode);
        //             if(mybarcode == 'ORDER') { cmp.Back2Outbound(); }
        //             else if(mybarcode == 'PICK') {
        //                 if(cmp.get('v.PickMultiScreenInUse')) cmp.PickMultiSerials();
        //                 else cmp.createPicks();
        //             }
        //                 else if(mybarcode == 'SAVE') { cmp.saveSOLI(); }
        //                     else if(mybarcode == 'PACK') { cmp.createPacks(); }
        //                         else if(mybarcode == 'SHIP') { cmp.createShips(); }
        //                             else if(cmp.get('v.PickMultiScreenInUse')){
        //                                 if(mybarcode == 'ADDALL'){
        //                                     cmp.AddAllSerials();
        //                                 }
        //                                 else if(mybarcode == 'REMOVEALL'){
        //                                     cmp.RemoveAllSerials();
        //                                 }
        //                                     else{
        //                                         var selectedSeriallength = (cmp.get('v.PickSelectedSerialNos') != undefined) ? cmp.get('v.PickSelectedSerialNos').length : 0;
        //                                         console.log('selectedSeriallength :',selectedSeriallength);
        //                                         console.log('RemainingQty :',cmp.get('v.RemainingQty'));
        //                                         if(selectedSeriallength < cmp.get('v.RemainingQty')){
        //                                             var serialNos = cmp.get('v.PickSerialNos');
        //                                             var selectedCount = 0;
        //                                             var serialAvailable = false;
        //                                             for(var x in serialNos){
        //                                                 if(mybarcode == serialNos[x].SerialNo.Barcode__c || mybarcode == serialNos[x].SerialNo.Name){
        //                                                     serialNos[x].isSelected = true;
        //                                                     if(serialNos[x].isSelected) selectedCount++;
        //                                                     serialAvailable = true;
        //                                                 }
        //                                             }
        //                                             if(!serialAvailable){
        //                                                 cmp.set('v.SearchSerialNos',mybarcode);
        //                                                 cmp.FindSerials();
        //                                                 var serialNos = cmp.get('v.PickSerialNos');
        //                                                 console.log('serialNos : ',serialNos);
        //                                                 if(serialNos.length == 0) { cmp.set('v.exceptionError','Invalid Barcode scanned'); }
        //                                                 else cmp.AddSerials();
        //                                             }
        //                                             else  {
        //                                                 cmp.set("v.PickSerialNos", serialNos);
        //                                                 cmp.AddSerials();
        //                                             }

        //                                         }
        //                                         else {
        //                                             let error = "The required serial numbers are selected";
        //                                             cmp.set('v.warningMSgError', error);
        //                                             console.log(' warningMSgError : ',cmp.get('v.warningMSgError'));
        //                                         }
        //                                         //cmp.set("v.disableAdd", (selectedCount == 0 || selectedCount > (cmp.get("v.RemainingQty") - cmp.get("v.PickSelectedSerialNos").length)));

        //                                     }

        //                             }
        //                                 else{
        //                                     window.scrollTo(0,0);

        //                                     var SWLR = cmp.get("v.soliWrapperList");
        //                                     console.log('SWLR here~>',JSON.stringify(SWLR));

        //                                     for(var x in SWLR){
        //                                         console.log('*** SWLR[x].include : ',SWLR[x].include);
        //                                         console.log('*** soliVerified : ',SWLR[x].soliVerified);
        //                                         var addressname = '';
        //                                         var batchCode = '';
        //                                         for(var y in SWLR[x].Address){
        //                                             if(SWLR[x].Address[y].value == SWLR[x].AddressName) addressname = SWLR[x].Address[y].label;
        //                                         }
        //                                         for(var y in SWLR[x].BatchLotCodes){
        //                                             if(SWLR[x].BatchLotCodes[y].value == SWLR[x].batchLotCode) batchCode = SWLR[x].BatchLotCodes[y].label;
        //                                         }

        //                                         try{
        //                                             console.log('addressname: ',addressname);
        //                                             console.log('mybarcode : ',mybarcode);
        //                                             console.log('SWLR[x].requiredQty : ',SWLR[x].requiredQty);
        //                                             console.log('SWLR[x]: ',SWLR[x]);
        //                                             if(!$A.util.isEmpty(SWLR[x].LOLI) && !$A.util.isUndefinedOrNull(SWLR[x].LOLI)){
        //                                                 if(!$A.util.isEmpty(SWLR[x].LOLI.Quantity__c) && !$A.util.isUndefinedOrNull(SWLR[x].LOLI.Quantity__c)){
        //                                                     console.log('SWLR[x].LOLI.Quantity__c: ',SWLR[x].LOLI.Quantity__c);
        //                                                 }
        //                                             }
        //                                             console.log('SWLR[x].AddressName: ',SWLR[x].AddressName);
        //                                             console.log('batchCode : ',batchCode);
        //                                         }catch(e){
        //                                             console.log('err trycatch~>'+e);
        //                                         }

        //                                         if((SWLR[x].soliVerified || SWLR[x].include) && addressname == mybarcode){
        //                                             console.log('1 In IF');
        //                                             cmp.set('v.warningMSgError',$A.get('$Label.c.Inventory_location_is_already_scanned_Please_scan_Product_Lot_serial'));
        //                                             return;
        //                                         }
        //                                         if((SWLR[x].soliVerified || SWLR[x].include) && SWLR[x].AddressName != '' && SWLR[x].Product.Lot_Tracked__c == true && batchCode == mybarcode && !$A.util.isEmpty(SWLR[x].LOLI) && !$A.util.isUndefinedOrNull(SWLR[x].LOLI) && !$A.util.isEmpty(SWLR[x].LOLI.Quantity__c) && !$A.util.isUndefinedOrNull(SWLR[x].LOLI.Quantity__c) && SWLR[x].LOLI.Quantity__c == SWLR[x].requiredQty){
        //                                             console.log('2 In IF');
        //                                             cmp.set('v.warningMSgError',$A.get('$Label.c.The_pick_quantity_cannot_be_greater_than')+SWLR[x].LOLI.Quantity__c+'');
        //                                             return;
        //                                         }
        //                                         //console.log('SWLR[x].SerialNumbers.Serial__r.Name : ',SWLR[x].SerialNumbers.Serial__);
        //                                         if(SWLR[x].soliVerified && SWLR[x].AddressName != '' && SWLR[x].serialized == true && SWLR[x].SerialNumbers.Serial__r.Name == mybarcode){
        //                                             console.log('3 In IF');
        //                                             cmp.set('v.warningMSgError',$A.get('$Label.c.Serial_number_is_already_scanned'));
        //                                             return;
        //                                         }
        //                                         if(SWLR[x].soliVerified && SWLR[x].AddressName != '' && SWLR[x].serialized == false && SWLR[x].Product.Lot_Tracked__c == false && SWLR[x].LOLI.Product__r.Barcode__c == mybarcode && SWLR[x].requiredQty == SWLR[x].LOLI.Remaining_Quantity__c){
        //                                             console.log('4 In IF');
        //                                             cmp.set('v.warningMSgError',$A.get('$Label.c.Pick_quantity_cannot_be_greater_than_total_quantity'));
        //                                             return;
        //                                         }
        //                                     }
        //                                     $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
        //                                     var SWLI = JSON.stringify(SWLR);
        //                                     var action = cmp.get("c.scanLines");
        //                                     var scanNo = cmp.get("v.ScanNo");
        //                                     console.log('scanNo : ',scanNo);
        //                                     action.setParams({barcode:mybarcode,ScanNo:scanNo,SWL:SWLI});
        //                                     action.setCallback(this, function(response) {
        //                                         var state = response.getState();
        //                                         console.log('state : ',state);
        //                                         if (state === "SUCCESS") {
        //                                             console.log('response : ',response.getReturnValue());
        //                                             cmp.set("v.PreventChange", true);
        //                                             console.log('exceptionError~>'+response.getReturnValue().exceptionError);
        //                                             cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
        //                                             if(response.getReturnValue().barcodeLocMsg != undefined && response.getReturnValue().barcodeLocMsg != null && response.getReturnValue().barcodeLocMsg != ''){
        //                                                 var text = response.getReturnValue().barcodeLocMsg;
        //                                                 if(text.includes("Invalid")){
        //                                                     cmp.set("v.exceptionError", text);
        //                                                 }else{
        //                                                     cmp.set("v.barcodeLocMsg", response.getReturnValue().barcodeLocMsg);
        //                                                     //cmp.set("v.warningMSgError", response.getReturnValue().barcodeLocMsg);
        //                                                 }
        //                                             }
        //                                             cmp.set("v.soliWrapperList", response.getReturnValue().soliWrapperList);
        //                                             console.log('soliWrapperList~>'+JSON.stringify(response.getReturnValue().soliWrapperList));
        //                                             cmp.set("v.ScanNo", response.getReturnValue().ScanNo);
        //                                             cmp.set("v.PreventChange", false);
        //                                             $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
        //                                             var obj = response.getReturnValue().soliWrapperList;
        //                                             try{
        //                                                 for(var x in obj){
        //                                                     if(obj[x].include && obj[x].LOLI.Id != null && obj[x].LOLI.Id != undefined && obj[x].LOLI.Id != ''){
        //                                                         if(document.getElementById(obj[x].LOLI.Id) != undefined && document.getElementById(obj[x].LOLI.Id) != null){
        //                                                             var uscroll = document.getElementById(obj[x].LOLI.Id);
        //                                                             if(uscroll != null && uscroll != undefined){
        //                                                                 uscroll.scrollIntoView();
        //                                                                 break;
        //                                                             }
        //                                                         }

        //                                                     }
        //                                                 }
        //                                             }catch(e){
        //                                                 console.log('error~>'+e);
        //                                             }
        //                                         }
        //                                     });
        //                                     $A.enqueueAction(action);
        //                                 }
        //             cmp.set("v.scanValue",'');
        //         }
        //     }
        // },
//next
    //     verifyScanCode : function (cmp, event, helper) {
    // try {
    //     console.log('verifyScanCode - start');
    //     console.log('Scanflow : ', cmp.get("v.Scanflow"));
    //     // if (!cmp.get("v.Scanflow")) return;

    //     var scanedfield = cmp.get("v.scanValue");
    //     console.log('verifyScanCode scanedfield : ', scanedfield);
    //     if (!scanedfield) return;

    //     cmp.set("v.exceptionError", "");
    //     cmp.set('v.warningMSgError','');

    //     var scan_Code = scanedfield;
    //     var mybarcode = ('' + scan_Code).trim();
    //     console.log('scan_Code bfr: ', mybarcode);
    //     if (mybarcode == '') { cmp.set("v.scanValue", ''); return; }

    //     // ---- quick outbound commands ----
    //     if (mybarcode == 'ORDER') { cmp.Back2Outbound(); cmp.set("v.scanValue",''); return; }
    //     if (mybarcode == 'PICK') { console.log('my barcode PICK');
    //         if (cmp.get('v.PickMultiScreenInUse')) cmp.PickMultiSerials();
    //         else cmp.createPicks();
    //         cmp.set("v.scanValue",''); return;
    //     }
    //     if (mybarcode == 'SAVE') { cmp.saveSOLI(); cmp.set("v.scanValue",''); return; }
    //     if (mybarcode == 'PACK') { cmp.createPacks(); cmp.set("v.scanValue",''); return; }
    //     if (mybarcode == 'SHIP') { cmp.createShips(); cmp.set("v.scanValue",''); return; }

    //     // ---- If Pick Multi-Serial UI is active, keep existing multi-serial flow ----
    //     if (cmp.get('v.PickMultiScreenInUse')) {
    //         var selectedSeriallength = (cmp.get('v.PickSelectedSerialNos') != undefined) ? cmp.get('v.PickSelectedSerialNos').length : 0;
    //         console.log('PickMultiScreenInUse selectedSeriallength :', selectedSeriallength);
    //         console.log('RemainingQty :', cmp.get('v.RemainingQty'));

    //         if (mybarcode == 'ADDALL') { cmp.AddAllSerials(); cmp.set("v.scanValue",''); return; }
    //         if (mybarcode == 'REMOVEALL') { cmp.RemoveAllSerials(); cmp.set("v.scanValue",''); return; }

    //         if (mybarcode !== '') {
    //             if (selectedSeriallength < cmp.get('v.RemainingQty')) {
    //                 var serialNos = cmp.get('v.PickSerialNos') || [];
    //                 var selectedCount = 0;
    //                 var serialAvailable = false;
    //                 for (var x in serialNos) {
    //                     var s = serialNos[x];
    //                     if ((s.SerialNo && s.SerialNo.Barcode__c && s.SerialNo.Barcode__c == mybarcode) ||
    //                         (s.SerialNo && s.SerialNo.Name && s.SerialNo.Name == mybarcode)) {
    //                         serialNos[x].isSelected = true;
    //                         if (serialNos[x].isSelected) selectedCount++;
    //                         serialAvailable = true;
    //                     }
    //                 }
    //                 if (!serialAvailable) {
    //                     cmp.set('v.SearchSerialNos', mybarcode);
    //                     cmp.FindSerials();
    //                     var refreshed = cmp.get('v.PickSerialNos') || [];
    //                     console.log('serialNos (after FindSerials): ', refreshed);
    //                     if (refreshed.length == 0) { cmp.set('v.exceptionError','Invalid Barcode scanned'); }
    //                     else cmp.AddSerials();
    //                 } else {
    //                     cmp.set("v.PickSerialNos", serialNos);
    //                     cmp.AddSerials();
    //                 }
    //             } else {
    //                 let error = "The required serial numbers are selected";
    //                 cmp.set('v.warningMSgError', error);
    //                 console.log(' warningMSgError : ',cmp.get('v.warningMSgError'));
    //             }
    //         }
    //         cmp.set("v.scanValue", '');
    //         return;
    //     }

    //     window.scrollTo(0,0);

    //     var SWLR = cmp.get("v.soliWrapperList") || [];
    //     console.log('SWLR here~>', JSON.stringify(SWLR));

    //     var itemfound = false;
    //     var itemFoundforSerials = false;
    //     var serialProduct = [];
    //     var batchProduct = [];
    //     var counter = 0;
    //     var msg = '';

    //     // Trying to match product barcode locally (auto select product)
    //     for (var x = 0; x < SWLR.length; x++) {
    //         try {
    //             var wrapper = SWLR[x];
    //             console.log('--- wrapper ~> ' + JSON.stringify(wrapper));
    //             // build address name and batch label for checks (same pattern as your original)
    //             var addressname = '';
    //             var batchCode = '';
    //             if (wrapper.Address && wrapper.Address.length > 0) {
    //                 for (var y = 0; y < wrapper.Address.length; y++) {
    //                     if (wrapper.Address[y].value == wrapper.AddressName) addressname = wrapper.Address[y].label;
    //                 }
    //             }
    //             if (wrapper.BatchLotCodes && wrapper.BatchLotCodes.length > 0) {
    //                 for (var y = 0; y < wrapper.BatchLotCodes.length; y++) {
    //                     if (wrapper.BatchLotCodes[y].value == wrapper.batchLotCode) batchCode = wrapper.BatchLotCodes[y].label;
    //                 }
    //             }

    //             // If this wrapper has a Product (preferred) or fallback to LOLI.Product__r
    //             var prod = wrapper.LOLI.Product__r; console.log('wrapper.Product~> 1' + JSON.stringify(wrapper.LOLI.Product__r));
    //             console.log('prod~> 1' + JSON.stringify(prod));
    //             if ((!prod || prod.Id == null) && wrapper.LOLI && wrapper.LOLI.Product__r) prod = wrapper.LOLI.Product__r;
    //             console.log('prod after fallback~> 2' + JSON.stringify(prod));
    //             // --- PRODUCT BARCODE MATCH (auto-select product) ---
    //             if (prod && prod.Barcode__c == mybarcode) {
    //                 console.log('Product found for barcode~>' + mybarcode);
    //                 console.log('Product found for barcode prod~>' + JSON.stringify(prod));
    //                 counter = x;

    //                 // batch-only product (Lot tracked but not serialized)
    //                 if (prod.Lot_Tracked__c && prod.Serialise__c == false) {
    //                     cmp.set("v.SerialNoScan", false);
    //                     productID = (wrapper.LOLI && wrapper.LOLI.Product__c) || (prod && prod.Id) || '';
    //                     console.log('batch product scanned~>' + prod.Name);
    //                     var localmsg = '';
    //                     if (wrapper.soliVerified) {
    //                         if (!wrapper.soliSelected || (wrapper.LOLI && (!wrapper.LOLI.Material_Batch_Lot__c || wrapper.LOLI.Material_Batch_Lot__c == ''))) {
    //                             localmsg = (prod.Name || '') + $A.get('$Label.c.Product_is_already_scanned_please_scan_the_Lot');
    //                             wrapper.soliSelected = true;
    //                         } else {
    //                             localmsg = (prod.Name || '') + $A.get('$Label.c.Product_is_already_scanned');
    //                             wrapper.soliSelected = true;
    //                         }
    //                     } else {
    //                         localmsg = (prod.Name || '') + $A.get('$Label.c.Product_is_scanned_please_scan_the_Lot');
    //                         wrapper.soliVerified = true;
    //                         wrapper.soliSelected = true;
    //                     }
    //                     cmp.set("v.scannedProd", productID); console.log('product scanned set v.scannedProd: 5', cmp.get("v.scannedProd"));
    //                     cmp.set("v.scannedIndx", x);
    //                     batchProduct.push(wrapper);
    //                     itemfound = true;
    //                     cmp.set('v.hideSave', false);
    //                     msg = localmsg;
    //                     // break - inbound breaks after first match for batch-only
    //                     break;
    //                 }

    //                 // serial-only product
    //                 else if (prod.Serialise__c && prod.Lot_Tracked__c == false) {
    //                     productID = (wrapper.LOLI && wrapper.LOLI.Product__c) || (prod && prod.Id) || '';
    //                     console.log('serial product scanned~>' + prod.Name);
    //                     if (!itemFoundforSerials) {
    //                         if (cmp.get("v.scannedProd") == productID) {
    //                             msg = (prod.Name || '') + $A.get('$Label.c.Product_is_already_scanned');
    //                         } else {
    //                             msg = (prod.Name || '') + $A.get('$Label.c.Product_is_scanned');
    //                         }
    //                     }
    //                     wrapper.soliSelected = true;
    //                     cmp.set("v.scannedProd", productID); console.log('product scanned set v.scannedProd: 2', cmp.get("v.scannedProd"));
    //                     serialProduct.push(wrapper);
    //                     itemfound = true; console.log('itemfound true for serial only');
    //                     itemFoundforSerials = true;console.log('itemFoundforSerials true for serial only');
    //                     cmp.set('v.hideSave', false);
    //                     // do NOT break so we can detect other serial lines of same product in loop
    //                 }

    //                 // both serial + lot
    //                 else if (prod.Serialise__c && prod.Lot_Tracked__c) {
    //                     productID = (wrapper.LOLI && wrapper.LOLI.Product__c) || (prod && prod.Id) || '';
    //                     console.log('serial+batch product scanned~>' + prod.Name);
    //                     if (!itemFoundforSerials) {
    //                         if (cmp.get("v.scannedProd") == productID) {
    //                             msg = (prod.Name || '') + $A.get('$Label.c.Product_is_already_scanned');
    //                         } else {
    //                             msg = (prod.Name || '') + $A.get('$Label.c.Product_is_scanned');
    //                         }
    //                     }
    //                     wrapper.soliSelected = true;
    //                     cmp.set("v.scannedProd", productID);    console.log('product scanned set v.scannedProd: 3', cmp.get("v.scannedProd"));
    //                     serialProduct.push(wrapper);
    //                     batchProduct.push(wrapper);
    //                     itemfound = true;
    //                     itemFoundforSerials = true;
    //                     cmp.set('v.hideSave', false);
    //                     // continue loop so we can detect further serial slots for this product
    //                 }

    //                 // neither serial nor lot tracked a normal product-> auto select and proceed
    //                 else if (!prod.Serialise__c && !prod.Lot_Tracked__c && cmp.get("v.SerialNoScan") == false) {
    //                     productID = (wrapper.LOLI && wrapper.LOLI.Product__c) || (prod && prod.Id) || '';
    //                     if (!wrapper.LOLI || wrapper.LOLI.Location__c == '' || wrapper.LOLI.Location__c == null || wrapper.LOLI.Location__c == undefined) {
    //                         msg = (prod.Name || '') + $A.get('$Label.c.Product_is_selected_please_proceed_further');
    //                         wrapper.soliVerified = true;
    //                         wrapper.soliSelected = true;
    //                         itemfound = true;
    //                     } else {
    //                         wrapper.soliVerified = true;
    //                         wrapper.soliSelected = true;
    //                         itemfound = true;
    //                     }
    //                     cmp.set("v.scannedIndx", x);
    //                     cmp.set('v.hideSave', false);
    //                     break;
    //                 }
    //             } // end product barcode match

    //             // --- pre-scan checks from original pick method (location, batch duplicate, serial duplicate, qty checks) ---
    //             // location scanned already for an included/verified wrapper
    //             if ((wrapper.soliVerified || wrapper.include) && addressname == mybarcode) {
    //                 console.log('1 In IF - location already scanned');
    //                 cmp.set('v.warningMSgError',$A.get('$Label.c.Inventory_location_is_already_scanned_Please_scan_Product_Lot_serial'));
    //                 // stop processing and return
    //                 cmp.set("v.scanValue", '');
    //                 return;
    //             }

    //             // batch scanned but pick qty equals total qty - prevent over-pick
    //             if ((wrapper.soliVerified || wrapper.include) && wrapper.AddressName != '' && prod && prod.Lot_Tracked__c == true && batchCode == mybarcode && wrapper.LOLI && !$A.util.isEmpty(wrapper.LOLI.Quantity__c) && wrapper.LOLI.Quantity__c == wrapper.requiredQty) {
    //                 console.log('2 In IF - batch qty cannot be greater than total');
    //                 cmp.set('v.warningMSgError',$A.get('$Label.c.The_pick_quantity_cannot_be_greater_than') + wrapper.LOLI.Quantity__c);
    //                 cmp.set("v.scanValue", '');
    //                 return;
    //             }

    //             // serial already scanned check for wrapper
    //             try {
    //                 var existingSerialName = wrapper.SerialNumbers && wrapper.SerialNumbers.Serial__r && wrapper.SerialNumbers.Serial__r.Name;
    //                 if (wrapper.soliVerified && wrapper.AddressName != '' && wrapper.serialized == true && existingSerialName == mybarcode) {
    //                     console.log('3 In IF - serial already scanned');
    //                     cmp.set('v.warningMSgError',$A.get('$Label.c.Serial_number_is_already_scanned'));
    //                     cmp.set("v.scanValue", '');
    //                     return;
    //                 }
    //             } catch (e) {
    //                 // ignore read errors
    //             }

    //             // simple barcode match for non-serialized & non-lot products by comparing LOLI.Product__r.Barcode__c and remaining quantity
    //             if (wrapper.soliVerified && wrapper.AddressName != '' && wrapper.serialized == false && prod && prod.Lot_Tracked__c == false && wrapper.LOLI && wrapper.LOLI.Product__r && wrapper.LOLI.Product__r.Barcode__c == mybarcode && wrapper.requiredQty == wrapper.LOLI.Remaining_Quantity__c) {
    //                 console.log('4 In IF - pick quantity cannot be greater than total quantity');
    //                 cmp.set('v.warningMSgError',$A.get('$Label.c.Pick_quantity_cannot_be_greater_than_total_quantity'));
    //                 cmp.set("v.scanValue", '');
    //                 return;
    //             }

    //         } catch (e) {
    //             console.log('err trycatch~>' + e);
    //         }
    //     } // end for loop SWLR

    //     // If we detected serial-product(s), figure out if more serials are needed (same as inbound)
    //     if (itemFoundforSerials) {
    //         var moreserialsTodo = false;
    //         if (!$A.util.isEmpty(cmp.get("v.scannedProd")) && !$A.util.isUndefinedOrNull(cmp.get("v.scannedProd"))) {
    //             for (var x = 0; x < SWLR.length; x++) {
    //                 try {
    //                     var w = SWLR[x];
    //                     var wProdId = (w.LOLI && w.LOLI.Product__c) || (w.Product && w.Product.Id);
    //                     var wProdRef = (w.LOLI && w.LOLI.Product__r) || (w.Product);
    //                     if (wProdId == cmp.get("v.scannedProd")) {
    //                         if (wProdRef && wProdRef.Serialise__c && (w.LOLI && (w.LOLI.Serial_Number__c == null || w.LOLI.Serial_Number__c == undefined || w.LOLI.Serial_Number__c == ''))) {
    //                             moreserialsTodo = true;
    //                             w.soliVerified = true;
    //                             var productID = w.LOLI && w.LOLI.Product__c;
    //                             cmp.set("v.scannedProd", productID); console.log('product scanned set v.scannedProd (more serials): ', cmp.get("v.scannedProd"));
    //                             cmp.set("v.scannedIndx", x);
    //                             cmp.set("v.SerialNoScan", true);
    //                             if (wProdRef.Lot_Tracked__c) msg += $A.get('$Label.c.Please_scan_the_Lot_and_Serial_Numbers'); else msg += $A.get('$Label.c.Please_scan_the_Serial_Numbers');
    //                             console.log('serial next slot at index~>' + x);
    //                             cmp.set('v.hideSave', false);
    //                             break;
    //                         }
    //                     }
    //                 } catch (e) { console.log('moreserials loop err~>' + e); }
    //             }
    //         }
    //         if (!moreserialsTodo) {
    //             cmp.set("v.SerialNoScan", false);
    //         }
    //     } else {
    //         console.log('itemFoundforSerials false or none found locally 11');
    //     }

    //     // set message and update wrapper list locally before possibly calling server
    //     if (msg && msg != '') cmp.set('v.warningMSgError', msg);
    //     cmp.set("v.soliWrapperList", SWLR);

    //    // Handle serial scan locally
    //    console.log('itemfound:', itemfound, 'SerialNoScan:', cmp.get("v.SerialNoScan"), 'scannedProd:', cmp.get("v.scannedProd"));
    //     if (!itemfound && cmp.get("v.scannedProd")) { console.log('handling serial scan locally');
    //         var scannedProdId = cmp.get("v.scannedProd");
    //         var assigned = false;
    //         for (var x = 0; x < SWLR.length; x++) {
    //             var w = SWLR[x]; console.log('checking wrapper index~>' + JSON.stringify(w));
    //             var wProdId = (w.LOLI && w.LOLI.Product__c) || (w.Product && w.Product.Id);
    //             console.log('comparing wProdId~>' + wProdId + ' to scannedProdId~>' + scannedProdId);
    //             if (wProdId == scannedProdId) {
    //                 console.log('w.serialNumbers~>' + JSON.stringify(w.SerialNumbers));
    //                 console.log('w.SerialNumbers.Serial_Number__c',w.SerialNumbers.Serial_Number__c);
    //                 console.log('mybarcode : ',mybarcode);
    //                 console.log('comparsion ',(w.SerialNumbers.Serial_Number__c == mybarcode));
    //                 if (!w.SerialNumbers) w.SerialNumbers = {};
    //                 if (w.SerialNumbers.Serial_Number__c == mybarcode) {
    //                 //     cmp.set("v.warningMSgError","Duplicate serial scanned");
    //                 //     assigned = true;
    //                 //     break;
    //                 // } else if (!w.SerialNumbers.Serial_Number__c) {
    //                     w.SerialNumbers.Serial_Number__c = mybarcode;
    //                     w.soliVerified = true;
    //                     assigned = true;
    //                     cmp.set("v.soliWrapperList", SWLR);
    //                     cmp.set("v.SerialNoScan", false); 
    //                     cmp.set('v.hideSave', false);
    //                     console.log('finsih here');
    //                     break;
    //                 }
    //             }
    //         }
    //         if (!assigned) cmp.set("v.exceptionError", "Invalid barcode");
    //         cmp.set("v.scanValue", '');
    //         return;
    //     }

    //     // If nothing matched locally -> call server scanLines for location/batch/serial detection & assignment
    //     if (!itemfound) {
    //         $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
    //         var SWLI = JSON.stringify(SWLR);
    //         var action = cmp.get("c.scanLines");
    //         var scanNo = cmp.get("v.ScanNo");
    //         console.log('calling scanLines apex with barcode:', mybarcode, 'scanNo:', scanNo);
    //         action.setParams({ barcode: mybarcode, ScanNo: scanNo, SWL: SWLI });
    //         action.setCallback(this, function(response) {
    //             var state = response.getState();
    //             console.log('scanLines state : ', state);
    //             if (state === "SUCCESS") {
    //                 var ret = response.getReturnValue();
    //                 console.log('scanLines return : ', ret);
    //                 cmp.set("v.PreventChange", true);
    //                 cmp.set("v.exceptionError", ret.exceptionError);
    //                 if (ret.barcodeLocMsg != undefined && ret.barcodeLocMsg != null && ret.barcodeLocMsg != '') {
    //                     var text = ret.barcodeLocMsg;
    //                     if (text.includes("Invalid")) {
    //                         cmp.set("v.exceptionError", text);
    //                     } else {
    //                         cmp.set("v.barcodeLocMsg", ret.barcodeLocMsg);
    //                     }
    //                 }
    //                 if (ret.soliWrapperList) cmp.set("v.soliWrapperList", ret.soliWrapperList);
    //                 if (ret.ScanNo) cmp.set("v.ScanNo", ret.ScanNo);
    //                 cmp.set("v.PreventChange", false);
    //                 $A.util.addClass(cmp.find('mainSpin'), "slds-hide");

    //                 // try to scroll into view the first included/verified line (same as original)
    //                 try {
    //                     var obj = ret.soliWrapperList || [];
    //                     for (var xi = 0; xi < obj.length; xi++) {
    //                         if (obj[xi].include && obj[xi].LOLI && obj[xi].LOLI.Id) {
    //                             var uscroll = document.getElementById(obj[xi].LOLI.Id);
    //                             if (uscroll != null && uscroll != undefined) {
    //                                 uscroll.scrollIntoView();
    //                                 break;
    //                             }
    //                         }
    //                     }
    //                 } catch (e) { console.log('scroll catch:', e); }
    //             } else {
    //                 var errors = response.getError();
    //                 console.log("server error scanLines: ", errors);
    //                 $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
    //                 cmp.set("v.exceptionError", (errors && errors[0] && errors[0].message) || 'Server error');
    //             }
    //             cmp.set("v.scanValue", '');
    //         });
    //         $A.enqueueAction(action);
    //     } else {
    //         // itemfound true => we already updated SWLR locally
    //         cmp.set("v.scanValue", '');
    //     }

    // } catch (e) {
    //     console.log('error verifyScanCode~>' + e);
    //     cmp.set("v.scanValue", '');
    //     cmp.set("v.exceptionError", 'Unexpected error: ' + e);
    // }
    //     },
// new 
verifyScanCode: function (cmp, event, helper) {
    console.log('verifyScanCode - start');
    var barcode = cmp.get("v.scanValue");
    console.log('barcode scanned:', barcode);
    cmp.set("v.errorMsg", null);

    var soliWrapperList = cmp.get("v.soliWrapperList");
    var scannedProd = cmp.get("v.scannedProd");
    var scannedIndx = cmp.get("v.scannedIndx");
    var siliverified = cmp.get("v.siliverified");
    var siliverifiedBatch = cmp.get("v.siliverifiedBatch");
    var locationScan = cmp.get("v.locationScan");
    var SerialNoScan = cmp.get("v.SerialNoScan");

    var found = false;
console.log('scannedProd:', scannedProd, 'scannedIndx:', scannedIndx, 'siliverified:', siliverified, 'siliverifiedBatch:', siliverifiedBatch, 'locationScan:', locationScan, 'SerialNoScan:', SerialNoScan);
    // --- Special Commands ---
    if (['ORDER', 'PICK', 'SAVE', 'PACK', 'SHIP'].includes(barcode)) {
        console.log('Special command scanned:', barcode);
        // TODO: implement command logic
        cmp.find("barcodeScanner").set("v.value", "");
        return;
    }
    console.log('soliWrapperList length:', soliWrapperList.length);
    console.log('soliWrapperList:', JSON.stringify(soliWrapperList));
    // console.log('soliWrapperList[loli ',soliWrapperList[0].LOLI);
    // --- STEP 1: Product Scan ---
     if (!scannedProd) {
        for (var i = 0; i < soliWrapperList.length; i++) {
           console.log('now comparing');
            var prod = soliWrapperList[i].LOLI.Product__r || {};
            console.log('now barcode scanned:', barcode);
            console.log('product barcode:', prod.Barcode__c, 'product name:', prod.Name);

            if (prod.Barcode__c === barcode || prod.Name === barcode) {
                cmp.set("v.scannedProd", soliWrapperList[i]);
                cmp.set("v.scannedIndx", i);
                cmp.set("v.siliverified", true);
                soliWrapperList[i].soliSelected = true;
                found = true;
                console.log('product matched locally', soliWrapperList[i]);
                break;
            }

        }
    }

    // --- STEP 2: Batch Scan (if product requires batch) ---
    else if (scannedProd && !siliverifiedBatch && scannedProd.BatchLotCodes) {
        var prod = soliWrapperList[scannedIndx];
        for (var j = 0; j < prod.BatchLotCodes.length; j++) {
            if (prod.BatchLotCodes[j].BatchNumber === barcode) {
                if (prod.BatchLotCodes[j].isScanned) {
                    cmp.set("v.errorMsg", "Batch already scanned!");
                } else {
                    prod.BatchLotCodes[j].isScanned = true;
                    cmp.set("v.siliverifiedBatch", true);
                    found = true;
                }
                break;
            }
        }
    }

    // --- STEP 3: Serial Scan (if product requires serial) ---
    else if (scannedProd && (!scannedProd.BatchLotCodes || siliverifiedBatch) && !SerialNoScan) {
        var prod = soliWrapperList[scannedIndx];
        if (prod.SerialNumbers) {
            for (var k = 0; k < prod.SerialNumbers.length; k++) {
                if (prod.SerialNumbers[k].SerialNumber === barcode) {
                    if (prod.SerialNumbers[k].isScanned) {
                        cmp.set("v.errorMsg", "Serial already scanned!");
                    } else {
                        prod.SerialNumbers[k].isScanned = true;
                        cmp.set("v.SerialNoScan", true);
                        found = true;
                    }
                    break;
                }
            }
        }
    }

    // --- STEP 4: Location Scan ---
    else if (scannedProd && SerialNoScan && !locationScan) {
        var prod = soliWrapperList[scannedIndx];
        if (prod.Locations) {
            for (var l = 0; l < prod.Locations.length; l++) {
                if (prod.Locations[l].LocationCode === barcode) {
                    if (prod.Locations[l].isScanned) {
                        cmp.set("v.errorMsg", "Location already scanned!");
                    } else {
                        prod.Locations[l].isScanned = true;
                        cmp.set("v.locationScan", true);
                        found = true;
                    }
                    break;
                }
            }
        }
    }

    // --- Apex Fallback ---
    if (!found) {
        console.log('not found locally, calling apex');
        var action = cmp.get("c.scanLines");
        action.setParams({
            orderId: cmp.get("v.recordId"),
            barcode: barcode
        });
        action.setCallback(this, function (response) {
            if (response.getState() === "SUCCESS") {
                var result = response.getReturnValue();
                // safer: merge results instead of overwriting
                if (result && result.length) {
                    cmp.set("v.soliWrapperList", result);
                }
            } else {
                cmp.set("v.errorMsg", "Invalid barcode scanned");
            }
        });
        $A.enqueueAction(action);
    }

    cmp.set("v.soliWrapperList", soliWrapperList);
    cmp.find("barcodeScanner").set("v.value", "");
}
,
        CreateBarcodes : function(cmp, event, helper) {
            var logIds = cmp.get("v.logisticIds");
            var Pick_Barcode = $A.get("$Label.c.Pick_Barcode");
            var RecUrl = "/apex/"+Pick_Barcode+"?loIds=" + logIds;
            window.open(RecUrl,'_blank');
        },

        createPickingSlips : function(cmp, event, helper) {
            var logIds = cmp.get("v.logisticIds");
            var PickSlip = $A.get("$Label.c.Pick_Slip");

            if(cmp.get("v.ShowLangOptionForPickSlip")){
                cmp.set("v.ShowLangOptionForPicksliptModal",true);
            }
            else{

                //Changes made by Parveez 06/07/2023
                if(cmp.get("v.ReplacePickSlipOrgURL")){
                    var customOrgUrl =  $A.get("$Label.c.ORGURL_New");
                    console.log('customOrgUrl : ',customOrgUrl);
                    // var RecUrl = customOrgUrl+"/apex/"+PickSlip+"?loIds=" + logIds; // commented by matheen
                     var RecUrl = "/apex/"+PickSlip+"?loIds=" + logIds;
                    console.log('RecUrl~>'+RecUrl);
                    window.open(RecUrl,'_blank');
                }
                else{
                    var RecUrl = "/apex/"+PickSlip+"?loIds=" + logIds;
                    console.log('RecUrl~>'+RecUrl);
                    window.open(RecUrl,'_blank');

                }
            }
        },

        //Added by Parveez for multi lang doc options 06/07/2023
        PackListNext : function(component, event, helper) {
            var logIds = component.get("v.logisticIds");
            var PickSlip = $A.get("$Label.c.Pick_Slip");
            var SelectedLang = component.get("v.SelectedLang");
            console.log('Inside PackListNext~>');
            if(SelectedLang == "English"){
                PickSlip = $A.get("$Label.c.Pick_Slip");
            }else if(SelectedLang == "French"){
                PickSlip = $A.get("$Label.c.Pick_Slip_FR");
            }
            if(component.get("v.ReplacePickSlipOrgURL")){
                var customOrgUrl =  $A.get("$Label.c.ORGURL_New");
                console.log('customOrgUrl : ',customOrgUrl);
                var RecUrl = customOrgUrl+"/apex/"+PickSlip+"?loIds=" + logIds;
                console.log('RecUrl~>'+RecUrl);
                window.open(RecUrl,'_blank');
            }else{
                var RecUrl = "/apex/"+PickSlip+"?loIds=" + logIds;
                console.log('RecUrl~>'+RecUrl);
                window.open(RecUrl,'_blank');
            }
        },

        goBackPackList : function(component, event, helper) {
            component.set("v.ShowLangOptionForPicksliptModal",false);
        },


        checkAll : function(cmp, event, helper) {
            var obj = cmp.get("v.soliWrapperList");
            var val = cmp.get("v.checkAll");
            for(var x in obj){
                obj[x].soliSelected = val;
            }
            cmp.set("v.soliWrapperList",obj);
        },

        fetchBatchStock : function(cmp, event, helper) {
            $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
            var SWLR = cmp.get("v.soliWrapperList");
            var SMR = cmp.get("v.stockMap");
            var count = event.getSource().get("v.name");
            //alert(count);
            if(count >= 0){
                $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
                var SWLI = JSON.stringify(SWLR[count]);
                console.log('SWLI : ',SWLI);
                var SMI = JSON.stringify(SMR);
                console.log('SMI : ',SMI);
                var action = cmp.get("c.fetchBatchStocks");
                action.setParams({SWL:SWLI,SM:SMI});
                action.setCallback(this, function(response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        if(response.getReturnValue().exceptionError == ''){
                            SWLR[count] = response.getReturnValue().soliWrapperList[0];
                            console.log('SWLR[count] : '+JSON.stringify(SWLR[count]));
                            cmp.set("v.soliWrapperList", SWLR);
                            cmp.set("v.stockMap", response.getReturnValue().stockMap);
                        }
                        else{
                            console.log('fetchBatchStocks exceptionError~>'+response.getReturnValue().exceptionError);
                            cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
                            setTimeout(function(){cmp.set("v.exceptionError", "");}, 9000);
                        }
                        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                    }else{
                        var errors = response.getError();
                        console.log("server error in fetchBatchStocks : ", JSON.stringify(errors));
                        cmp.set("v.exceptionError", errors[0].message);
                        setTimeout(function(){cmp.set("v.exceptionError", "");}, 9000);
                        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                    }
                });
                $A.enqueueAction(action);
            }

        },

        fetchSerialStock : function(cmp, event, helper) {
            console.log('fetchSerialStock called');
            
            try{
                let serialId = event.currentTarget.dataset.recordId;
                console.log('serialId : ',serialId);
                if(serialId != '' && serialId != null && serialId != undefined){
                   let index = event.currentTarget.closest("tr").getAttribute("id"); 
                        let wrapperList = cmp.get("v.soliWrapperList");
                        let count = wrapperList.findIndex(item => item.LOLI.Id === index);
                console.log('count',count);
                        if (count !== -1) {
                            console.log('bfr call');
                            helper.fetchStocks(cmp, event, helper, count); 
                            console.log('after call');
                        }
                console.log('after call');
                 
                }
                 
                if(serialId != '' && serialId != null && serialId != undefined){
					
                }
            }catch(e){
                console.log('err~>'+e);
            }
        },

        fetchStocks : function(cmp, event, helper,passedCount) {
            helper.fetchStocks(cmp, event, helper);
        },

        saveSOLI : function(cmp, event, helper) {
            console.log('saveSOLI called');

            window.scrollTo(0,0);
            cmp.set("v.exceptionError", "");
            var SWLR = cmp.get("v.soliWrapperList");
            var SER = cmp.get("v.SerialIds2Exempt");
            var SMR = cmp.get("v.stockMap");
            var logIds = cmp.get("v.logisticIds");
            var sel = false;
            for(var x in SWLR){
                if(SWLR[x].soliSelected == true && SWLR[x].LOLI.Product__r.Serialise__c && (SWLR[x].SerialNumbers.Serial__c == null || SWLR[x].SerialNumbers.Serial__c == undefined || SWLR[x].SerialNumbers.Serial__c == '')){
                    cmp.set("v.exceptionError",$A.get('$Label.c.Required_field_missing_Serial_Number'));
                    break;
                }
                else if(SWLR[x].soliSelected == true && !SWLR[x].LOLI.Product__r.Serialise__c &&  SWLR[x].LOLI.Product__r.Lot_Tracked__c && (SWLR[x].batchLotCode == null || SWLR[x].batchLotCode == '' || SWLR[x].batchLotCode == undefined || SWLR[x].batchLotCode == '--None--')){
                    cmp.set("v.exceptionError",'Please select the Lot number');
                    return;
                }
                if(SWLR[x].soliSelected == true && (SWLR[x].requiredQty != null && SWLR[x].requiredQty != '' && SWLR[x].requiredQty != undefined)){
                    if(SWLR[x].requiredQty <= 0) cmp.set("v.exceptionError",$A.get('$Label.c.Enter_Qty_greater_than_zero_to_pick'));
                    else { sel = true; }
                    break;
                }
                else if(SWLR[x].soliSelected == true && (SWLR[x].requiredQty == null || SWLR[x].requiredQty == '' || SWLR[x].requiredQty == undefined)){
                    cmp.set("v.exceptionError",$A.get('$Label.c.Enter_Qty_to_pick'));
                }
            }

            console.log('exceptionError if any: ',cmp.get("v.exceptionError"));
            if(sel){
                //alert('picking');
                $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
                var logisticIds = logIds.split(",");
                var LIds = JSON.stringify(logisticIds);
                var SWLI = JSON.stringify(SWLR);
                var SEI = JSON.stringify(SER);
                var SMI = JSON.stringify(SMR);
                var action = cmp.get("c.saveSOLIs");

                console.log('SWLI~>',SWLI);
                console.log('SEI~>',SEI);
                console.log('SMI~>',SMI);
                console.log('LIds~>',LIds);

                action.setParams({SWL:SWLI,SE:SEI,SM:SMI,LogisticIds:LIds});
                action.setCallback(this, function(response) {
                    var state = response.getState();
                    //alert(state);
                    if (state === "SUCCESS") {
                        if(cmp.get("v.checkAll"))cmp.set("v.checkAll",false);
                        console.log('success inhere');

                        //alert(response.getReturnValue().exceptionError);
                        cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
                        if(response.getReturnValue().exceptionError == ''){

                            cmp.set("v.navToPack",true);
                            cmp.getAllDetailsInit();
                            //alert(response.getReturnValue().soliWrapperList.length);
                            /*
                            if(response.getReturnValue().soliWrapperList.length == 0) {
                               cmp.createPacks();
                            }
                            else{
                                cmp.set("v.PreventChange", true);
                                //cmp.set("v.Container", response.getReturnValue());
                                cmp.set("v.SiteName", response.getReturnValue().SiteName);
                                cmp.set("v.Logistics", response.getReturnValue().LogisticRecs);
                                cmp.set("v.soliWrapperList", []);
                                cmp.set("v.soliWrapperList", response.getReturnValue().soliWrapperList);
                                cmp.set("v.SerialIds2Exempt", response.getReturnValue().SerialIds2Exempt);
                                cmp.set("v.stockMap", response.getReturnValue().stockMap);
                                cmp.set("v.currentEmployee", response.getReturnValue().Employee);
                                cmp.set("v.selectedSite", response.getReturnValue().selectedSite);
                                //cmp.find("Site").set("v.options", response.getReturnValue().channelSites);
                                cmp.set("v.showSN", response.getReturnValue().showSN);
                                cmp.set("v.showBatch", response.getReturnValue().showBatch);
                                cmp.set("v.barcodeLocMsg", response.getReturnValue().barcodeLocMsg);
                                cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
                                cmp.set("v.PreventChange", false);
                                //cmp.createPicks();
                                var toastEvent = $A.get("e.force:showToast");
                                toastEvent.setParams({
                                    "title": $A.get('$Label.c.Success'),
                                    "message": $A.get('$Label.c.Picked_successfully'),
                                    "type": "success",
                                });
                                toastEvent.fire();

                                $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                            }
                            cmp.set("v.initialSTOLISerial", "");
                            */
                        }
                        else{
                            console.log("error --> ", response.getReturnValue().exceptionError);
                            cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
                            $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                        }
                    }
                    else{
                        var errors = response.getError();
                        console.log("server error : ", errors);
                        cmp.set("v.exceptionError", errors[0].message);
                        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                    }
                });
                $A.enqueueAction(action);
            }
            else if(cmp.get("v.exceptionError") != '')  cmp.set("v.exceptionError", cmp.get('v.exceptionError'));
                else cmp.set("v.exceptionError", $A.get('$Label.c.Please_select_a_line_item_to_pick'));
        },

        setScriptLoaded : function(cmp, event, helper) {
            //alert();
            //$j('[data-toggle="popover"]').popover();
        },

        Back2Outbound : function(cmp, event, helper) {
            $A.createComponent("c:OutboundLogistics",{
            },function(newCmp, status, errorMessage){
                if (status === "SUCCESS") {
                    var body = cmp.find("body");
                    body.set("v.body", newCmp);
                }
            });
        },

        createPicks : function(cmp, event, helper) {
            console.log('in create Picks');
            var logIds = cmp.get("v.logisticIds");
            //var RecUrl = "/apex/PickLC?core.apexpages.devmode.url=1&loId=" + logId;
            //window.open(RecUrl,'_self');
            $A.createComponent("c:Pick",{
                "logisticIds":logIds
            },function(newCmp, status, errorMessage){
                if (status === "SUCCESS") {
                    var body = cmp.find("body");
                    body.set("v.body", newCmp);
                }
            });
        },

        createPacks : function(cmp, event, helper) {
            console.log('in create Packs');
            var logIds = cmp.get("v.logisticIds");
            //var RecUrl = "/apex/PickLC?core.apexpages.devmode.url=1&loId=" + logId;
            //window.open(RecUrl,'_self');
            console.log("Log Ids : ->", logIds)
            $A.createComponent("c:Pack",{
                "logisticIds":logIds
            },function(newCmp, status, errorMessage){
                if (status === "SUCCESS") {
                    var body = cmp.find("body");
                    body.set("v.body", newCmp);
                }
            });

        },

        createShips : function(cmp, event, helper) {
            console.log('in create Ships');
            var logIds = cmp.get("v.logisticIds");
            //var RecUrl = "/apex/PickLC?core.apexpages.devmode.url=1&loId=" + logId;
            //window.open(RecUrl,'_self');
            $A.createComponent("c:Ship",{
                "logisticIds":logIds
            },function(newCmp, status, errorMessage){
                if (status === "SUCCESS") {
                    var body = cmp.find("body");
                    body.set("v.body", newCmp);
                }
            });
        },

        focusTOscan : function (component, event,helper) {
            component.set("v.scanValue",'');
            helper.focusTOscan(component, event);

        },

     changeInitialSerial : function(cmp, event){
        // Set the initial STOLI Serial if not already set
        if(cmp.get("v.initialSTOLISerial") == ""){
            cmp.set("v.initialSTOLISerial", event.currentTarget.dataset.recordId);
        }

        var prodIndex = event.currentTarget.dataset.index;
        console.log('prodIndex : ', prodIndex);

        if(prodIndex != null && prodIndex != '' && prodIndex != undefined){
            var solilist = cmp.get('v.soliWrapperList');
            var prodId = '';
            var batchId = '';

            // Loop through soliWrapperList to find the product and batch
            for(var x in solilist){
                if(x === prodIndex){
                    prodId = solilist[x].LOLI.Product__c;
                    batchId = solilist[x].batchLotCode;
                }
            }

            var siteId = cmp.get('v.selectedSite');
            var serials2exclude = [];
            var action1 = cmp.get("c.getAllreservedSerials");

            // Pass the product ID to Apex to fetch reserved serials
            action1.setParams({ "productId": prodId });

            // Callback to process the response after reserved serials are fetched
            action1.setCallback(this, function(response1) {
                var state = response1.getState();

                if (state === "SUCCESS") {
                    console.log('reserve response1: ', response1.getReturnValue());

                    if (response1.getReturnValue() != null) {
                        serials2exclude = response1.getReturnValue();
                        console.log('serials2exclude in callback: ', serials2exclude);
                    } else {
                        console.log('No reserved serials');
                    }

                    // Construct the query inside the callback after fetching reserved serials
                    var qry = '';

                    if (prodId != undefined) {
                        qry += ' AND Product__c = \'' + prodId + '\' ';
                    }

                    //qry += ' AND (Available__c = true OR Id = \'' + cmp.get("v.initialSTOLISerial") + '\') ';
                    qry += ' AND Available__c = true';
                    qry += ' AND Scrap__c = false ';

                    if (siteId != '') {
                        qry += ' AND Warehouse__c = \'' + siteId + '\' ';
                    }

                    if (batchId != '') {
                        qry += ' AND Material_Batch_Lot__c = \'' + batchId + '\' ';
                    }

                    if (serials2exclude.length > 0) {
                        qry += ' AND Id NOT IN (\'' + serials2exclude.join("','") + '\') ';
                    }

                    console.log('final serial qry~>' + qry);
                    cmp.set("v.SerialLookUpQry", qry);  // Set the query in the component after constructing it
                } else {
                    console.log('Error fetching reserved serials');
                }
            });

            // Enqueue the action to run the server-side method
            $A.enqueueAction(action1);
        }
    },
        closeError : function (cmp, event) {
            cmp.set("v.exceptionError",'');
        },

        StillToFulfill : function (component, event) {
            var logIds = component.get("v.logisticIds");
            //var RecUrl = "/apex/PickLC?core.apexpages.devmode.url=1&loId=" + logId;
            //window.open(RecUrl,'_self');
            $A.createComponent("ERP7:StillToFulfillLightning",{
                "logisticIds":logIds
            },function(newCmp, status, errorMessage){

                if (status === "SUCCESS") {
                    // $A.util.removeClass(component.find('mainSpin'), "slds-hide");
                    var body = component.find("body");
                    body.set("v.body", newCmp);
                }
            });
        },

        inlineEditSerial : function (component, event) {
            var index = event.target.dataset.id;
            console.log('index : ',index);
            if(index != null && index != '' && index != undefined){
                let lst = component.get('v.soliExistingList');
                for(var x in lst){
                    if(x == index){
                        lst[x].editserial = true;
                    }
                }
                component.set('v.soliExistingList',lst);
            }
        },

        inlineEditbatch : function (component, event) {
            var index = event.target.dataset.id;
            console.log('index : ',index);
            if(index != null && index != '' && index != undefined){
                let lst = component.get('v.soliExistingList');
                for(var x in lst){
                    if(x == index){
                        lst[x].editbatch = true;
                    }
                }
                component.set('v.soliExistingList',lst);
            }

        },

        checkbatchStock : function (component, event) {
            var index = event.currentTarget.name;
            console.log('index : ',index);
            if(index != null && index != undefined){
                $A.util.removeClass(component.find('mainSpin'), "slds-hide");
                let lst = component.get('v.soliExistingList');
                var selectedBatch = '';
                var soli2updateID = '';
                var solqty = 0;
                console.log('in');
                for(var x in lst){
                    if((x == index || lst[x].editbatch == true ) && (lst[x].soli.Material_Batch_Lot__c != null && lst[x].soli.Material_Batch_Lot__c != '' && lst[x].soli.Material_Batch_Lot__c != undefined)){
                        console.log('value matched');
                        selectedBatch = lst[x].soli.Material_Batch_Lot__c;
                        console.log('selectedBatch :  ',selectedBatch);
                        soli2updateID = lst[x].soli.Id;
                        console.log('soli2updateID : ',soli2updateID);
                        solqty = lst[x].soli.Quantity__c;
                        console.log('solqty : ',solqty);
                        $A.util.addClass(component.find('mainSpin'), "slds-hide");
                    }
                    //else { console.log('else 1'); $A.util.addClass(component.find('mainSpin'), "slds-hide"); return;}
                }

                if(selectedBatch != null && selectedBatch != '' && selectedBatch != undefined && soli2updateID != null && soli2updateID != '' && soli2updateID != undefined && solqty != null && solqty != undefined){
                    console.log('in 2 qty : ',solqty);
                    $A.util.removeClass(component.find('mainSpin'), "slds-hide");
                    var action = component.get('c.getBatchStocks');
                    action.setParams({
                        batchId : selectedBatch,
                        soli : soli2updateID
                    });
                    action.setCallback(this,function(response){
                        var state = response.getState();
                        console.log('state : ',state);
                        console.log('response.getReturnValue() : ',response.getReturnValue());
                        if(state==='SUCCESS'){
                            var result = response.getReturnValue();
                            console.log('result : ',result);
                            if(result == 'Selected batch doesn\'t have enough quantity'){
                                component.set('v.editErrMsg',result);
                            }
                            else if(result != null){
                                var res = JSON.parse(result);
                                console.log('res : ',res);
                                for(var x in lst){
                                    if(x == index && lst[x].soli.Id == res.Id){
                                        lst[x].soli.Material_Batch_Lot__c = res.Material_Batch_Lot__c;
                                        lst[x].editbatch = false;
                                    }
                                }
                                component.set('v.soliExistingList',lst);
                            }
                        }
                        $A.util.addClass(component.find('mainSpin'), "slds-hide");
                    });
                    $A.enqueueAction(action);
                }
                else{
                    console.log('else :  ',selectedBatch);
                    $A.util.addClass(component.find('mainSpin'), "slds-hide");
                    return;
                }
            }
        },

        checkserial : function (component, event) {
            var index = event.currentTarget.name;
            console.log('index : ',index);
            if(index != null && index != undefined){
                $A.util.removeClass(component.find('mainSpin'), "slds-hide");
                let lst = component.get('v.soliExistingList');
                var selectedserial = '';
                var soli2updateID = '';
                var solqty = 0;
                console.log('in');
                for(var x in lst){
                    console.log(lst[x].editserial);
                    console.log(x);
                    console.log(lst[x].soli.Serial__c);
                    if((x == index || lst[x].editserial == true) && (lst[x].soli.Serial__c != null && lst[x].soli.Serial__c != '' && lst[x].soli.Serial__c != undefined)){
                        console.log('value matched');
                        selectedserial = lst[x].soli.Serial__c;
                        console.log('selectedserial :  ',selectedserial);
                        soli2updateID = lst[x].soli.Id;
                        console.log('soli2updateID : ',soli2updateID);

                    }
                    //else { console.log('else 1'); $A.util.addClass(component.find('mainSpin'), "slds-hide"); return;}
                }

                $A.util.addClass(component.find('mainSpin'), "slds-hide");
                if(selectedserial != null && selectedserial != '' && selectedserial != undefined && soli2updateID != null && soli2updateID != '' && soli2updateID != undefined){
                    console.log('in 2  ');
                    $A.util.removeClass(component.find('mainSpin'), "slds-hide");
                    var action = component.get('c.updateSerial');
                    action.setParams({
                        serId : selectedserial,
                        soli : soli2updateID
                    });
                    action.setCallback(this,function(response){
                        var state = response.getState();
                        console.log('state : ',state);
                        console.log('response.getReturnValue() : ',response.getReturnValue());
                        if(state==='SUCCESS'){
                            var result = response.getReturnValue();
                            console.log('result : ',result);
                            if(result == 'Selected serial is not avialable'){
                                component.set('v.editErrMsg',result);
                            }
                            else if(result != null){
                                var res = JSON.parse(result);
                                console.log('res : ',res);
                                for(var x in lst){
                                    if(x == index){
                                        lst[x].soli= res;
                                        console.log('lst[x].soli : ',lst[x].soli);
                                        lst[x].editserial = false;
                                    }
                                }
                                component.set('v.soliExistingList',lst);
                            }
                        }
                        $A.util.addClass(component.find('mainSpin'), "slds-hide");
                    });
                    $A.enqueueAction(action);
                }
                else{
                    console.log('else :  ',selectedserial);
                    $A.util.addClass(component.find('mainSpin'), "slds-hide");
                    return;
                }
            }
        },

        removeeditserial : function (component, event) {
            var index = event.target.dataset.id;
            console.log('index : ',index);
            if(index != null && index != '' && index != undefined){
                let lst = component.get('v.soliExistingList');
                for(var x in lst){
                    if(x == index){
                        lst[x].editserial = false;
                    }
                }
                component.set('v.soliExistingList',lst);
            }
        },

        removeeditbatch : function (component, event) {
            var index = event.target.dataset.id;
            console.log('index : ',index);
            if(index != null && index != '' && index != undefined){
                let lst = component.get('v.soliExistingList');
                for(var x in lst){
                    if(x == index){
                        lst[x].editbatch = false;
                    }
                }
                component.set('v.soliExistingList',lst);
            }
        },

        DeleteRecordSOLI: function(cmp, event) {
            var result = confirm("Are you sure?");
            var RecordId = event.getSource().get("v.name");
            //alert(RecordId);
            if (result) {
                $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
                try{
                    var action = cmp.get("c.unCommitSOLI");
                    action.setParams({
                        SoliId: RecordId
                    });
                    action.setCallback(this, function(response) {
                        var state = response.getState();
                        //alert(state);
                        if (state === "SUCCESS") {
                            //alert(response.getReturnValue().exceptionError);
                            if(response.getReturnValue().exceptionError != ''){
                                cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
                                $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                            } else{
                                //alert('pick');
                                cmp.createPicks();
                                $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                            }
                        }
                    });
                    $A.enqueueAction(action);
                }
                catch(err) {
                    //alert("Exception : "+err.message);
                }
            }
        },

        OpenMyModalPickSerial: function (cmp, event) {
            $A.util.addClass(cmp.find("myModalPickSerial"), 'slds-fade-in-open');
            $A.util.addClass(cmp.find("myModalMOSerialBackDrop"),"slds-backdrop_open");
            cmp.set('v.PickMultiScreenInUse',true);
            $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");

            var loglineId = event.getSource().get("v.name");
            var RemainingQty = event.getSource().get("v.value");
            console.log('outboind pick item RemainingQty~>',RemainingQty);
            cmp.set("v.pickloglineId", loglineId);
            cmp.set("v.RemainingQty", RemainingQty);
            var action = cmp.get("c.PreparePickSerialNos");
            action.setParams({
                logisticLineId: loglineId,
                searchString: "",
                reservedSelectedSerials: []
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                //alert(state);
                if (state === "SUCCESS") {
                    console.log(response.getReturnValue());
                    if(response.getReturnValue().exceptionError != ''){
                        cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
                        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                    } else{
                        //alert('PickSerialNos : '+response.getReturnValue().PickSerialNos.length);
                        //alert('PickSelectedSerialNos : '+response.getReturnValue().PickSelectedSerialNos.length);
                        cmp.set("v.PickSerialNos", response.getReturnValue().PickSerialNos);
                        cmp.set("v.PickSelectedSerialNos", response.getReturnValue().PickSelectedSerialNos);
                        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                    }
                }
            });
            $A.enqueueAction(action);
        },

        CloseMyModalPickSerial: function (cmp, event) {
            cmp.set("v.pickloglineId", "");
            $A.util.removeClass(cmp.find("myModalPickSerial"), 'slds-fade-in-open');
            $A.util.removeClass(cmp.find("myModalMOSerialBackDrop"),"slds-backdrop_open");
            cmp.set('v.PickMultiScreenInUse',false);
        },

        PickSerialNosDiv: function(cmp, event) {
            $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
            var SId = event.currentTarget.getAttribute('data-serialId');
            var obj = cmp.get("v.PickSerialNos");
            var selectedCount = 0;
            for(var x in obj){
                if(SId == obj[x].SerialNo.Id) obj[x].isSelected = !obj[x].isSelected;
                if(obj[x].isSelected) selectedCount++;
            }
            cmp.set("v.disableAdd", (selectedCount == 0 || selectedCount > (cmp.get("v.RemainingQty") - cmp.get("v.PickSelectedSerialNos").length)));
            cmp.set("v.PickSerialNos", obj);
            $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
        },

        PickSelectedSerialNosDiv: function(cmp, event) {
            $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
            var SId = event.currentTarget.getAttribute('data-serialId');
            var obj = cmp.get("v.PickSelectedSerialNos");
            var selectedCount = 0;
            for(var x in obj){
                if(SId == obj[x].SerialNo.Id) obj[x].isSelected = !obj[x].isSelected;
                if(obj[x].isSelected) selectedCount++;
            }
            cmp.set("v.disableRemove", !(selectedCount > 0));
            cmp.set("v.PickSelectedSerialNos", obj);
            $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
        },

        FindSerials: function (cmp, event) {
            $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
            cmp.set("v.disableAdd", true);
            var loglineId = cmp.get("v.pickloglineId");
            var srcStr = cmp.get("v.SearchSerialNos");
            var obj = cmp.get("v.PickSelectedSerialNos");
            var RSSerials = [];
            for(var x in obj){
                RSSerials.push(obj[x].SerialNo.Id)
            }
            var action = cmp.get("c.PreparePickSerialNos");
            action.setParams({
                logisticLineId: loglineId,
                searchString: srcStr,
                reservedSelectedSerials: RSSerials
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                //alert(state);
                if (state === "SUCCESS") {
                    //alert(response.getReturnValue().exceptionError);
                    if(response.getReturnValue().exceptionError != ''){
                        cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
                        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                    } else{
                        //alert('PickSerialNos : '+response.getReturnValue().PickSerialNos.length);

                        var objSource = response.getReturnValue().PickSerialNos;
                        console.log('objSource.length : ',objSource.length);
                        var destObj = (cmp.get("v.PickSelectedSerialNos") != undefined) ? cmp.get("v.PickSelectedSerialNos") : [];
                        console.log('destObj.length : ',destObj.length);
                        if(objSource.length > 0){
                            if(objSource[0].isSelected && destObj.length < cmp.get("v.RemainingQty")) cmp.set("v.disableAdd", false);
                            else objSource[0].isSelected = false;
                        }
                        cmp.set("v.PickSerialNos", objSource);
                        console.log('PickSerialNos : ',cmp.get('v.PickSerialNos'));
                        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                    }
                }
            });
            $A.enqueueAction(action);
        },

        AddSerials: function (cmp, event) {
            cmp.set("v.disableAdd", true);
            var objSource = cmp.get("v.PickSerialNos");
            var objDestn = cmp.get("v.PickSelectedSerialNos");
            var i = 0;
            while (i < objSource.length) {
                if (objSource[i].isSelected) {
                    objSource[i].isSelected = false;
                    objDestn.unshift(objSource[i]);
                    objSource.splice(i, 1);
                } else {
                    ++i;
                }
            }
            cmp.set("v.PickSerialNos",objSource);
            cmp.set("v.PickSelectedSerialNos",objDestn);
            cmp.set('v.selectAllSerials', false);
        },

        RemoveSerials: function (cmp, event) {
            cmp.set("v.disableRemove", true);
            var objSource = cmp.get("v.PickSelectedSerialNos");
            var objDestn = cmp.get("v.PickSerialNos");
            var i = 0;
            while (i < objSource.length) {
                if (objSource[i].isSelected) {
                    objSource[i].isSelected = false;
                    objDestn.unshift(objSource[i]);
                    objSource.splice(i, 1);
                } else {
                    ++i;
                }
            }
            cmp.set("v.PickSerialNos",objDestn);
            cmp.set("v.PickSelectedSerialNos",objSource);
            cmp.set('v.selectAllSerials', false);
        },

        AddAllSerials: function (cmp, event) {
            console.log('AddAllSerials called');
            var objSource = cmp.get("v.PickSerialNos");
            var objDestn = cmp.get("v.PickSelectedSerialNos");
            var RemainingQty = cmp.get("v.RemainingQty");
            var i = 0;
            while (i < objSource.length && objDestn.length < RemainingQty && objDestn.length < 500) {
                objSource[i].isSelected = false;
                objDestn.unshift(objSource[i]);
                objSource.splice(i, 1);
            }
            cmp.set("v.PickSerialNos",objSource);
            cmp.set("v.PickSelectedSerialNos",objDestn);
            cmp.set('v.selectAllSerials', false);
        },

        RemoveAllSerials: function (cmp, event) {
            var objSource = cmp.get("v.PickSelectedSerialNos");
            var objDestn = cmp.get("v.PickSerialNos");
            var i = 0;
            while (i < objSource.length) {
                objSource[i].isSelected = false;
                objDestn.unshift(objSource[i]);
                objSource.splice(i, 1);
            }
            cmp.set("v.PickSerialNos",objDestn);
            cmp.set("v.PickSelectedSerialNos",objSource);
            cmp.set('v.selectAllSerials', false);
        },

        PickMultiSerials: function (cmp, event) {
            console.log('PickMultiSerials called');

            $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");

            var loglineId = cmp.get("v.pickloglineId");
            var RemainingQty = cmp.get("v.RemainingQty");
            var selectedSerials = cmp.get("v.PickSelectedSerialNos");
            var selectedSerialIds = [];
            var i = 0;
            while (i < selectedSerials.length) { //
                if(i < RemainingQty){
                    console.log(selectedSerials[i].SerialNo.Name);
                    selectedSerialIds.push(selectedSerials[i].SerialNo.Id);
                    i++;
                } else selectedSerials.splice(i, 1);
            }
            //  alert(selectedSerialIds.length);
            // return;
            window.scrollTo(0,0);
            cmp.set("v.exceptionError", "");
            var SWLR = cmp.get("v.soliWrapperList");
            var SER = cmp.get("v.SerialIds2Exempt");
            var SMR = cmp.get("v.stockMap");
            var logIds = cmp.get("v.logisticIds");
            var sel = true;
            //alert(loglineId);
            for(var x in SWLR){
                //alert(SWLR[x].requiredQty);
                if(SWLR[x].LOLI.Id == loglineId){
                    SWLR[x].soliSelected = true;
                    SWLR[x].MultiSerialIds = selectedSerialIds;
                    console.log(SWLR[x].SerialNumbers.Serial__c);
                    //alert(SWLR[x].MultiSerialIds.length);
                }else{
                    SWLR[x].soliSelected = false;
                }
            }

            if(sel){
                console.log('picking after sel');
                var logisticIds = logIds.split(",");
                var LIds = JSON.stringify(logisticIds);
                var SWLI = JSON.stringify(SWLR);
                var SEI = JSON.stringify(SER);
                var SMI = JSON.stringify(SMR);
                //alert(LIds);
                var action = cmp.get("c.saveSOLIs");
                action.setParams({SWL:SWLI,SE:SEI,SM:SMI,LogisticIds:LIds});
                action.setCallback(this, function(response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        console.log('PickMultiSerials success inhere');

                        //alert(response.getReturnValue().exceptionError);
                        cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
                        if(response.getReturnValue().exceptionError == ''){
                            //alert(response.getReturnValue().soliWrapperList.length);
                            cmp.set("v.navToPack",true);
                            cmp.getAllDetailsInit();

                            $A.util.removeClass(cmp.find("myModalPickSerial"), 'slds-fade-in-open');
                            $A.util.removeClass(cmp.find("myModalMOSerialBackDrop"),"slds-backdrop_open");
                            cmp.set('v.PickMultiScreenInUse',false);

                            /*
                            if(response.getReturnValue().soliWrapperList.length == 0) {
                                cmp.createPacks();
                            }
                            else{
                                cmp.set("v.pickloglineId", "");
                                $A.util.removeClass(cmp.find("myModalPickSerial"), 'slds-fade-in-open');
                                $A.util.removeClass(cmp.find("myModalMOSerialBackDrop"),"slds-backdrop_open");
                                cmp.set('v.PickMultiScreenInUse',false);
                                cmp.set("v.PreventChange", true);
                                //cmp.set("v.Container", response.getReturnValue());
                                cmp.set("v.SiteName", response.getReturnValue().SiteName);
                                cmp.set("v.Logistics", response.getReturnValue().LogisticRecs);
                                cmp.set("v.soliWrapperList", []);
                                cmp.set("v.soliWrapperList", response.getReturnValue().soliWrapperList);
                                cmp.set("v.SerialIds2Exempt", response.getReturnValue().SerialIds2Exempt);
                                cmp.set("v.stockMap", response.getReturnValue().stockMap);
                                cmp.set("v.currentEmployee", response.getReturnValue().Employee);
                                cmp.set("v.selectedSite", response.getReturnValue().selectedSite);
                                //cmp.find("Site").set("v.options", response.getReturnValue().channelSites);
                                cmp.set("v.showSN", response.getReturnValue().showSN);
                                cmp.set("v.showBatch", response.getReturnValue().showBatch);
                                cmp.set("v.barcodeLocMsg", response.getReturnValue().barcodeLocMsg);
                                cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
                                cmp.set("v.PreventChange", false);
                                //cmp.createPicks();

                                var toastEvent = $A.get("e.force:showToast");
                                toastEvent.setParams({
                                    "title": $A.get('$Label.c.Success'),
                                    "message": $A.get('$Label.c.Picked_successfully'),
                                    "type": "success",
                                });
                                toastEvent.fire();

                                $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                            }
                            cmp.set("v.initialSTOLISerial", "");
                            */
                        }
                        else{
                            console.log("error --> ", response.getReturnValue().exceptionError);
                            cmp.set("v.exceptionError", response.getReturnValue().exceptionError);
                            $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                        }
                    }
                    else{
                        var errors = response.getError();
                        console.log("server error : ", errors);
                        cmp.set("v.exceptionError", errors[0].message);
                        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                    }
                });
                $A.enqueueAction(action);
            }
            else if(cmp.get("v.exceptionError") != '') {
                cmp.set("v.exceptionError", cmp.get('v.exceptionError'));
                $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
            }

        },

        selectAllSerials : function (cmp,event) {
            var checkedval = event.getSource().get('v.checked');
            cmp.set('v.selectAllSerials', checkedval);
            var obj = cmp.get("v.PickSerialNos");
            var showSerialsCount = cmp.get("v.showSerials");
            //alert(showSerialsCount);
            var i = 0;
            for(var x in obj){
                if(i < showSerialsCount){
                    obj[x].isSelected = checkedval;
                    i++;
                }
            }
            //alert(showSerialsCount);
            cmp.set("v.PickSerialNos", obj);
            cmp.set("v.disableAdd",!checkedval);
        },
        SetShowSerial : function(cmp, event, helper) {
            var obj = cmp.get("v.PickSerialNos");
            for(var x in obj){
                obj[x].isSelected = false;
            }
            cmp.set("v.PickSerialNos", obj);
            cmp.set('v.selectAllSerials', false);
        },



    })