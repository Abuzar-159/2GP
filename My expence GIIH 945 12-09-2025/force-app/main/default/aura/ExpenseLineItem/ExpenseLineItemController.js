({
    doInit: function(component, event, helper) {
        console.log('called Expense Line Items');
        $A.util.removeClass(component.find('mainSpin'), "slds-hide");
        helper.setExpenseCategory(component, event);
        if(component.get("v.isSetCategory"))
            helper.setExpenseType(component, event);
        /*var controllingFieldAPI = component.get("v.controllingFieldAPI");
        var dependingFieldAPI = component.get("v.dependingFieldAPI");
        var objDetails = component.get("v.objDetail");
        // call the helper function
        helper.fetchPicklistValues(component,objDetails,controllingFieldAPI, dependingFieldAPI);*/
        $A.util.addClass(component.find('mainSpin'), "slds-hide");

        var expli1 = component.get("v.expli");
        for(var i=0; i<expli1.length; i++){
            if((component.get("v.aItem.ExpLI.Chart_Of_Account__c")==undefined || component.get("v.aItem.ExpLI.Chart_Of_Account__c")==null) && expli1[i].Id == component.get("v.aItem.ExpLI.Id")){
                var actionNew = component.get("c.getCOA");
                actionNew.setParams({
                    ExplineId : expli1[i].Id
                });
                actionNew.setCallback(this, function(response) {
                    if(response.getState() === "SUCCESS"){
                        component.set("v.aItem.ExpLI.Chart_Of_Account__c", response.getReturnValue());
                    }
                });
                $A.enqueueAction(actionNew);
            }
        }
    },

    onControllerFieldChange: function(component, event, helper) {
        var controllerValueKey = event.getSource().get("v.value"); // get selected controller field value
        var depnedentFieldMap = component.get("v.depnedentFieldMap");

        if (controllerValueKey != '--- None ---') {
            var ListOfDependentFields = depnedentFieldMap[controllerValueKey];

            if(ListOfDependentFields.length > 0){
                component.set("v.bDisabledDependentFld" , false);
                helper.fetchDepValues(component, ListOfDependentFields);
            }else{
                component.set("v.bDisabledDependentFld" , true);
                component.set("v.listDependingValues", ['--- None ---']);
            }

        } else {
            component.set("v.listDependingValues", ['--- None ---']);
            component.set("v.bDisabledDependentFld" , true);
        }
    },

    addNew : function(component, event, helper) {
        var expList = component.get("v.expli");
        expList.unshift({sObjectType :'Expense_Line_Item__c'});
        component.set("v.expli", expList);
    },

    deleteExpliWp : function(component, event, helper){
        var ind = component.get("v.index");
        var expWrp = component.get("v.expenseWrap1");

        try{
            if(expWrp[ind].ExpLI == undefined || expWrp[ind].ExpLI.Id == undefined || expWrp[ind].ExpLI.Id==null) {
           //  if(expWrp[ind].ExpLI == null) {

                var e = $A.get("e.c:IndexingEvent");
                e.setParams({
                    "Index" : component.get("v.index")
                })
                e.fire();
            }
            else {

                helper.deleteCurExpli(component, event, expWrp[ind].ExpLI);
            }

        } catch (ex) {}
    },

    closeError : function (cmp, event) {
        cmp.set("v.exceptionError",'');
    },

    onFileUploadedAK : function(cmp, event, helper) {
        var files = cmp.get("v.FileList");
        console.log('[onFileUploadedAK] FileList:', files);
       var file = files[0][0];
       console.log('[onFileUploadedAK] Selected file:', file);


        var filek = JSON.stringify(file);
        var parentId = event.getSource().get("v.name");
        console.log('[onFileUploadedAK] parentId (should be ExpLI.Id):', parentId);
        if (files && files.length > 0) {
            var reader = new FileReader();
            reader.onloadend = $A.getCallback(function() {
                $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
                var contents = reader.result;
                console.log('[onFileUploadedAK] FileReader result:', contents ? contents.substring(0, 100) + '...' : contents);
                var base64Mark = 'base64,';
                var dataStart = contents.indexOf(base64Mark) + base64Mark.length;
                var fileContents = contents.substring(dataStart);
                console.log('[onFileUploadedAK] Extracted base64 data length:', fileContents.length);

                var action = cmp.get("c.uploadFileAK");
                console.log('[onFileUploadedAK] Calling Apex uploadFileAK with params:', {
                    parent: parentId,
                    fileName: file.name,
                    base64Data: '[base64 omitted]',
                    contentType: file.type
                });

                action.setParams({
                    parent: parentId,
                    fileName: file.name,
                    base64Data: encodeURIComponent(fileContents),
                    contentType: file.type
                });
                action.setCallback(this, $A.getCallback(function(response) {
                    var state = response.getState();
                    console.log('[onFileUploadedAK] Apex response state:', state);
                    if (state === "SUCCESS") {
                        var retVal = response.getReturnValue();
                        console.log('[onFileUploadedAK] Apex return value:', retVal);
                        if(retVal.exceptionError == '') {
                            var obj = cmp.get("v.expenseWrap1");
                            console.log('[onFileUploadedAK] expenseWrap1 before update:', JSON.stringify(obj));
                            var found = false;
                            for(var x in obj){
                                console.log('s1');
                                if(obj[x].ExpLI.Id == parentId){
                                    console.log('s2');
                                    if (!obj[x].Attachments) {
                                        obj[x].Attachments = [];
                                    }
                                    // Add the new attachment to the list
                                    for(let i=0;i<retVal.Attachments.length;i++){
                                        console.log('push attachments here');
                                        let newAtt = retVal.Attachments[i];
    									console.log('Checking attachment:', newAtt);
                                        let alreadyExists =false;
                                        if(obj[x].Attachments.length>0){
                                            alreadyExists = obj[x].Attachments.some(att => att.Id === newAtt.Id);
                                        }
                                        if (!alreadyExists) {
                                            obj[x].Attachments.push(newAtt);
                                        }
                                    }
                                   // obj[x].Attachments.push(retVal.Attachments);
                                    found = true;
                                    console.log('Added new attachment to list:', JSON.stringify(obj[x].Attachments));
                                    $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                                    break;
                                }
                            }
                            if(!found) {
                                console.warn('[onFileUploadedAK] No matching line item found for parentId:', parentId);
                            }
                            cmp.set("v.expenseWrap1",obj);
                            console.log('[onFileUploadedAK] expenseWrap1 after update:', obj);
                        }
                        cmp.set("v.exceptionError",response.getReturnValue().exceptionError);
                        //var uscroll = document.getElementById(parentId);
                        //uscroll.scrollIntoView();
                    }
                    $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                }));
                $A.enqueueAction(action);
            });
            reader.readAsDataURL(file);
        } else {
            console.warn('[onFileUploadedAK] No files found in FileList.');
        }
        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
    },

   DeleteRecordAT: function(cmp, event) {
    // Get the ID and object name from the button
console.log('in DELETE RECORD AT Line item');
    var RecordId = event.getSource().get("v.name");
       console.log('RECORF id: '+RecordId);
    var ObjName = event.getSource().get("v.title");
       console.log('Objname: '+ObjName);
    // Exit early if the RecordId is invalid
    if (RecordId == null || RecordId == undefined) {
        return;
    }

    // Use a confirmation dialog for user experience
    var result = confirm("Are you sure?");
    if (!result) {
        return; // Exit if the user cancels
    }

    // Show the spinner while the action is in progress
    $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");

    // Call the Apex controller to delete the attachment
    var action = cmp.get("c.DeleteAT");
    action.setParams({
        RAId: RecordId,
        ObjName: ObjName
    });

    // Set the callback function to handle the response
    action.setCallback(this, function(response) {
        var state = response.getState();
        if (state === "SUCCESS") {
            var retVal = response.getReturnValue();
            console.log('retVal: ',JSON.stringify(retVal));
            if (retVal.exceptionError == '') {
                // Get the main data object from the component
                var obj = cmp.get("v.expenseWrap1");
                console.log('obj: ',JSON.stringify(obj));
                
                // Find the specific expense line item to update
                for (var x in obj) {
                    // Check if the current line item has the deleted attachment's parentId
                    if (obj[x].ExpLI.Id === retVal.expLineId) {
                        // The Apex method now returns a list of *remaining* attachments.
                        // We directly set this list on the component's attribute.
                        obj[x].Attachments = retVal.Attachments;
                        break;
                    }
                }
                
                // Set the updated object back to the component to trigger a UI re-render
                cmp.set("v.expenseWrap1", obj);
            }
            // Display any exceptions from Apex
            cmp.set("v.exceptionError", retVal.exceptionError);
        } else {
            // Handle any Apex call failures
            var errors = response.getError();
            if (errors) {
                cmp.set("v.exceptionError", errors[0].message);
            } else {
                cmp.set("v.exceptionError", "Unknown error occurred.");
            }
        }
        // Hide the spinner regardless of success or failure
        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
    });

    // Enqueue the action to send it to the server
    $A.enqueueAction(action);
},

    reRender : function(cmp, event, helper) { },

    updateTotalAmount : function(cmp, event, helper) {
        var subTotal = cmp.get("v.aItem.ExpLI.Expensed_Submitted__c");
        var Tax = cmp.get("v.aItem.ExpLI.VAT_Amount__c");
        var Total = cmp.get("v.aItem.ExpLI.Claimed_Amount__c");
        if(!cmp.get("v.aItem.ExpLI.Split_Total__c")){
            if(subTotal != null && subTotal != undefined && Tax != null && Tax != undefined && !$A.util.isEmpty(subTotal) && !$A.util.isEmpty(Tax)){
                var Total = parseFloat(subTotal) + parseFloat(Tax);
                cmp.set("v.aItem.ExpLI.Claimed_Amount__c",Total);
            }else if((subTotal != null && subTotal != undefined) && (Tax == null || Tax == undefined || $A.util.isEmpty(Tax))){
                cmp.set("v.aItem.ExpLI.Claimed_Amount__c",parseFloat(subTotal));
            }else if((subTotal == null || subTotal == undefined || $A.util.isEmpty(subTotal)) && (Tax != null && Tax != undefined)){
                cmp.set("v.aItem.ExpLI.Claimed_Amount__c",parseFloat(Tax));
            }else{
                cmp.set("v.aItem.ExpLI.Claimed_Amount__c",0);
            }
        }else{
            if(Tax != null && Tax != undefined && !$A.util.isEmpty(Tax)){
                var sTotal = parseFloat(Total) - parseFloat(Tax);
                cmp.set("v.aItem.ExpLI.Expensed_Submitted__c", sTotal);
            }else{
                cmp.set("v.aItem.ExpLI.Expensed_Submitted__c", parseFloat(Total));
            }

        }
    },

    addLineItem : function(component, event) {
        var ExpType = event.getSource().get("v.value");
        if(ExpType == "Split"){
            //var expList = component.get("v.expenseWrap1");
            //expList.unshift({sObjectType :'ExpenseWrapper'});
            //component.set("v.expenseWrap1", expList);
        }
    },

    deleteSplitExpense : function(component, event, helper) {
        var splitExpense = event.currentTarget.dataset.record;
        var expli1 = component.get("v.splittedExpLine");
        for(var i=0; i<expli1.length; i++){
            if(expli1[i].Id == splitExpense){
                helper.deleteSplitExpli(component, event, expli1[i]);
            }
        }
    },

    openPopup : function(component, event, helper) {
        var splitExpense = event.currentTarget.dataset.record;
        var expli1 = component.get("v.expli");
        for(var i=0; i<expli1.length; i++){
            if(expli1[i].Id == splitExpense){
                component.set("v.splitExpense",expli1[i]);
                helper.fetchExistingExpense(component, event);

                component.set("v.SplitExpensePopup", true);
            }
        }
    },

    CancelCalled : function(component, event, helper) {
        component.set("v.SplitExpensePopup", false);
    },

    addSplit : function(component, event, helper) {
        var expList = component.get("v.splittedExpLine");
        expList.unshift({sObjectType :'Expense_Line_Item__c'});
        component.set("v.splittedExpLine", expList);
    },

    saveRecords : function(component, event, helper) {
        var expList = component.get("v.splittedExpLine");
        var AmountValidate = true;
        var COAValidate = true;

        for(var i=0;i<expList.length;i++){
            if(expList[i].Claimed_Amount__c == null || expList[i].Claimed_Amount__c == '' || expList[i].Claimed_Amount__c == undefined){
                AmountValidate = false;
                helper.showToast('Error!','error','Please Enter the Amount');
            }
        }
        if(AmountValidate){
            for(var i=0;i<expList.length;i++){
                if(expList[i].Chart_Of_Account__c == null || expList[i].Chart_Of_Account__c == '' || expList[i].Chart_Of_Account__c == undefined){
                    COAValidate = false;
                    helper.showToast('Error!','error','Please Select the Chart of Account');
                }
            }
        }
        if(AmountValidate && COAValidate){
            var actualAmount = component.get("v.splitExpense.Claimed_Amount__c");
            var TotalAmount = 0.00;
            for(var i=0;i<expList.length;i++){
                TotalAmount = parseFloat(TotalAmount) + parseFloat(expList[i].Claimed_Amount__c);

            }
            if(actualAmount != TotalAmount){
                helper.showToast('Error!','error','Split Amount does not match the Total Amount');
            }else{
                var action=component.get("c.CreateSplitItem");
                action.setParams({'Expline':JSON.stringify(component.get("v.splittedExpLine")), 'ExpRecord':JSON.stringify(component.get("v.splitExpense"))})
                action.setCallback(this,function(response){
                    if(response.getState() === "SUCCESS"){
                        helper.showToast('Success!','success','Expense Split Successfully');
                        component.set("v.SplitExpensePopup", false);
                    }
                    else{
                        var errors = response.getError();
                        console.log("err -> ", errors);
                    }
                });
                $A.enqueueAction(action);
            }
        }
    },



})