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
        expList.unshift({sObjectType :'Axolt__Expense_Line_Item__c'});
        component.set("v.expli", expList);
    },
    
    deleteExpliWp : function(component, event, helper){
        var ind = component.get("v.index");
        var expWrp = component.get("v.expenseWrap1");
       
        try{
            if(expWrp[ind].ExpLI == undefined || expWrp[ind].ExpLI.Id == 'undefined') {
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
        var file = files[0][0];
        var filek = JSON.stringify(file);
        var parentId = event.getSource().get("v.name");
        if (files && files.length > 0) {
            var reader = new FileReader();
            reader.onloadend = function() {
                $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
                var contents = reader.result;
                var base64Mark = 'base64,';
                var dataStart = contents.indexOf(base64Mark) + base64Mark.length;
                var fileContents = contents.substring(dataStart);
                
                var action = cmp.get("c.uploadFileAK");
               
                action.setParams({
                    parent: parentId,
                    fileName: file.name,
                    base64Data: encodeURIComponent(fileContents),
                    contentType: file.type
                });
                action.setCallback(this, function(response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        if(response.getReturnValue().exceptionError == '') {
                            var obj = cmp.get("v.expenseWrap1");
                            for(var x in obj){
                                if(obj[x].ExpLI.Id == parentId){
                                    obj[x].Attach = response.getReturnValue().Attach;
                                    break;
                                }
                            }
                            cmp.set("v.expenseWrap1",obj);
                        }        
                        cmp.set("v.exceptionError",response.getReturnValue().exceptionError); 
                        //$A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                        //var uscroll = document.getElementById(parentId);
                        //uscroll.scrollIntoView();
                    } 
                    $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                });
                $A.enqueueAction(action); 
            }
            reader.readAsDataURL(file);
        }
        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
    },
    
    DeleteRecordAT: function(cmp, event) {
        var result = confirm("Are you sure?");
        var RecordId = event.getSource().get("v.name");
        var ObjName = event.getSource().get("v.title");
        if (result) {
            $A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
            //window.scrollTo(0, 0);
            //$A.util.removeClass(cmp.find('mainSpin'), "slds-hide");
           
            try{
                var action = cmp.get("c.DeleteAT");
                action.setParams({
                    RAId: RecordId,
                    ObjName: ObjName
                });
                action.setCallback(this, function(response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var parentId = '';
                        if(response.getReturnValue().exceptionError == '') {
                            var obj = cmp.get("v.expenseWrap1");
                            for(var x in obj){
                                if(obj[x].Attach.Id == RecordId){
                                    parentId = obj[x].ExpLI.Id;
                                    obj[x].Attach = response.getReturnValue().Attach;
                                    break;
                                }
                            }
                            cmp.set("v.expenseWrap1",obj);
                        }
                        cmp.set("v.exceptionError",response.getReturnValue().exceptionError);
                        $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                        //var uscroll = document.getElementById(parentId);
                        //uscroll.scrollIntoView();
                    } else { 
                        cmp.set("v.exceptionError",response.getReturnValue().exceptionError); 
                    }
                    //$A.util.addClass(cmp.find('mainSpin'), "slds-hide");
                });
                $A.enqueueAction(action);
                $A.util.addClass(cmp.find('mainSpin'), "slds-hide");
            }
            catch(err) {
                //alert("Exception : "+err.message);
                cmp.set("v.exceptionError : ",err.message);
            }
        } 
    },
    
    reRender : function(cmp, event, helper) { },
    
    updateTotalAmount : function(cmp, event, helper) {
        var subTotal = cmp.get("v.aItem.ExpLI.Axolt__Expensed_Submitted__c");
        var Tax = cmp.get("v.aItem.ExpLI.Axolt__VAT_Amount__c");
        var Total = cmp.get("v.aItem.ExpLI.Axolt__Claimed_Amount__c");
        if(!cmp.get("v.aItem.ExpLI.Axolt__Split_Total__c")){
            if(subTotal != null && subTotal != undefined && Tax != null && Tax != undefined && !$A.util.isEmpty(subTotal) && !$A.util.isEmpty(Tax)){
                var Total = parseFloat(subTotal) + parseFloat(Tax);
                cmp.set("v.aItem.ExpLI.Axolt__Claimed_Amount__c",Total);
            }else if((subTotal != null && subTotal != undefined) && (Tax == null || Tax == undefined || $A.util.isEmpty(Tax))){
                cmp.set("v.aItem.ExpLI.Axolt__Claimed_Amount__c",parseFloat(subTotal));
            }else if((subTotal == null || subTotal == undefined || $A.util.isEmpty(subTotal)) && (Tax != null && Tax != undefined)){
                cmp.set("v.aItem.ExpLI.Axolt__Claimed_Amount__c",parseFloat(Tax));
            }else{
                cmp.set("v.aItem.ExpLI.Axolt__Claimed_Amount__c",0);
            }
        }else{
            if(Tax != null && Tax != undefined && !$A.util.isEmpty(Tax)){
                var sTotal = parseFloat(Total) - parseFloat(Tax);
                cmp.set("v.aItem.ExpLI.Axolt__Expensed_Submitted__c", sTotal);
            }else{
                cmp.set("v.aItem.ExpLI.Axolt__Expensed_Submitted__c", parseFloat(Total));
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
        expList.unshift({sObjectType :'Axolt__Expense_Line_Item__c'});
        component.set("v.splittedExpLine", expList);
    },
    
    saveRecords : function(component, event, helper) {
        var expList = component.get("v.splittedExpLine");
        var AmountValidate = true;
        var COAValidate = true;
        
        for(var i=0;i<expList.length;i++){
            if(expList[i].Axolt__Claimed_Amount__c == null || expList[i].Axolt__Claimed_Amount__c == '' || expList[i].Axolt__Claimed_Amount__c == undefined){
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
            var actualAmount = component.get("v.splitExpense.Axolt__Claimed_Amount__c");
            var TotalAmount = 0.00;
            for(var i=0;i<expList.length;i++){
                TotalAmount = parseFloat(TotalAmount) + parseFloat(expList[i].Axolt__Claimed_Amount__c);
                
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