({

    newRecord : function(cmp, event, helper) {
      // Reset BankRecon_obj2 to a fresh object
      cmp.set("v.BankRecon_obj2", {
        'sobjectType': 'Bank_Reconciliation__c',
        'Name': '',
        'Status__c': 'Draft',
        'Start_Date__c': '',
        'End_Date__c': '',
        'Company__c': '',
        'Bank_Account__c' : '',
        'Beginning_Balance__c' : '',
        'Ending_Balance__c' : '',
      });
        cmp.set("v.NoSlotsMessage", '');
        cmp.set("v.showNewPopup", true);
        var ReconciliationStatus2 = cmp.get("c.getBankReconciliationStatus");
        ReconciliationStatus2.setCallback(this, function(response) {
            var result = response.getReturnValue();
            console.log('[newRecord] getBankReconciliationStatus response:', result);
            cmp.set("v.stStatus2Options", result);
            if (Array.isArray(result) && result.length > 0) {
                var bankReconObj2 = cmp.get("v.BankRecon_obj2");
                if (bankReconObj2) {
                    bankReconObj2.Status__c = result[0].value;
                    cmp.set("v.BankRecon_obj2", bankReconObj2);
                    console.log('[newRecord] Set BankRecon_obj2.Status__c to', result[0].value);
                } else {
                    console.warn('[newRecord] BankRecon_obj2 is null or undefined, cannot set Status__c');
                }
            } else {
                console.warn('[newRecord] stStatus2Options is not a non-empty array:', result);
            }
        });
        $A.enqueueAction(ReconciliationStatus2);
    },

    editRecord : function(cmp, event, helper) {
        cmp.set("v.ItemToEdit",event.getSource().get("v.name"));
        var selectedId = cmp.get("v.ItemToEdit");
        var action = cmp.get("c.getReconciliationTakeRec");
        action.setParams({brId:selectedId});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(state === "SUCCESS"){
                cmp.set("v.showEditPopup",true);
                cmp.set("v.BankRecon_obj",response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
        var ReconciliationStatus = cmp.get("c.getBankReconciliationStatus");
        ReconciliationStatus.setCallback(this,function(response){
            //cmp.find("stStatus").set("v.options", response.getReturnValue());
            cmp.set("v.stStatusOptions",response.getReturnValue());
        });
        $A.enqueueAction(ReconciliationStatus);
    },

    doInit : function(cmp, event, helper) {
        console.log('[doInit] called');
        cmp.set("v.showMmainSpin", true);
        var action = cmp.get("c.getDefaultOrganisation");
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('[doInit] getDefaultOrganisation response state:', state);
            if (state === 'SUCCESS') {
                var org = response.getReturnValue();
                console.log('[doInit] getDefaultOrganisation returned:', org);
                var fetchRecordsBool = cmp.get("v.fetchRecordsBool");
                console.log('[doInit] fetchRecordsBool:', fetchRecordsBool);
                if (fetchRecordsBool === true) {
                    cmp.set("v.Organisation", org);
                    cmp.set("v.showMmainSpin", false);
                    console.log('[doInit] Organisation set and spinner hidden');
                }
            } else {
                console.warn('[doInit] getDefaultOrganisation failed with state:', state, 'response:', response);
            }
        });
        $A.enqueueAction(action);
    },

    onClick:function(component, event, helper) {
        component.set("v.SaveErrorMsg",'');
        component.set("v.SaveErrorMsg2",'');
        component.set("v.SaveErrorMsg3",'');
    },

    getOrganisedRecords : function(cmp, event, helper){
        helper.fetchReconciliation(cmp, event);
    },

    searchUserRecord : function(cmp,event,helper){
        try{
            cmp.set("v.NoSlotsMessage",'');
            var SearchString = cmp.get("v.SearchString");
            if(SearchString!='' && SearchString!=undefined){
                SearchString=SearchString.toString();
                var bankStmtlist =[]; bankStmtlist=cmp.get("v.BRListDum");
                bankStmtlist = bankStmtlist.filter(function (el) {
                    return ((el.Name).toString().toLowerCase().indexOf(SearchString.toLowerCase()) != -1);
                });
                cmp.set("v.BRList",bankStmtlist);  if(bankStmtlist.length<=0)  cmp.set("v.NoSlotsMessage",'No Data available');
            }else{  cmp.set("v.BRList",cmp.get("v.BRListDum"));
                 }

        }catch(ex){
            console.log('searchUser exception=>'+ex);
        }
    },

    callToBankReconciliation : function (component, event) {
        var selectedId = event.currentTarget.getAttribute('id');
        $A.createComponent("c:BankReconciliation", {
            "Bank_Reconciliation_Id":selectedId,
            "OrganisationId":component.get("v.Organisation.Id"),
            FromSP:true
        }, function(newCmp) {
            if (component.isValid()) {
                var body = component.find("body");
                body.set("v.body", newCmp);
            }
        });
    },

    searchUser : function(component,event,helper){
        try{
            var searchString = event.getParam("searchString").toString();
            if(searchString!='' && searchString.length>0){
                var UserList =[];
                UserList=component.get("v.BRListDum");
                UserList = UserList.filter(function (el) {
                    return (el.Name.toLowerCase().indexOf(searchString.toLowerCase()) != -1);
                });
                component.set("v.BRList",UserList);
            }
            else component.set("v.BRList",component.get("v.BRListDum"));
        }catch(ex){console.log('searchUser exception=>'+ex);}
    },

    CancelDelete :function(cmp, event, helper) {
        cmp.set("v.ItemTOdelete",'');
        cmp.set("v.showPOPUp",false);
        //cmp.set("v.BankRecon_obj2",'');
    },

    CancelDelete2 :function(cmp, event, helper) {
        cmp.set("v.ItemTOdelete",'');
        cmp.set("v.showNewPopup",false);
        cmp.set("v.BankRecon_obj2",null);
    },

    removeItem : function(cmp, event) {
        cmp.set("v.ItemTOdelete",event.getSource().get("v.name"));
        cmp.set("v.showPOPUp",true);
    },

    DeleteRecordById : function(cmp, event, helper){
        var action = cmp.get("c.deleteReconciliation");
        action.setParams({"brId":cmp.get("v.ItemTOdelete")});
        action.setCallback(this,function(response){
            var state= response.getState();
            if(state ==='SUCCESS'){
                if(response.getReturnValue() != ''){
                    cmp.set("v.exceptionError",response.getReturnValue());
                } else{
                    cmp.set("v.ItemTOdelete",'');
                    cmp.set("v.showPOPUp", false);
                    //this.showToast('Success!','success','Bank Reconciliation was deleted Successfully');
                    //cmp.set("v.SaveErrorMsg",'Successfully Deleted Record');

                     helper.showToast('Success','success', 'Bank Reconciliation was deleted Successfully' );
                    cmp.doInit();
                }
            }
        });
        $A.enqueueAction(action);
    },

    CancelEdit :function(cmp, event, helper) {
        cmp.set("v.ItemToEdit",'');
        cmp.set("v.showEditPopup",false);
    },

    saveEditBankRecon_obj :function(cmp, event, helper) {
        if(cmp.get("v.BankRecon_obj.Name")=="" || null) cmp.set("v.SaveErrorMsg3",'Please Enter the Name');
        else if(cmp.get("v.BankRecon_obj.Start_Date__c")== null) cmp.set("v.SaveErrorMsg3",'Please Enter the Start Date');
            else if(cmp.get("v.BankRecon_obj.End_Date__c")== null) cmp.set("v.SaveErrorMsg3",'Please Enter the End Date');
                else if (cmp.get("v.BankRecon_obj.Start_Date__c")>cmp.get("v.BankRecon_obj.End_Date__c")) cmp.set("v.SaveErrorMsg3",'End Date should be greater then Start Date');
                    else{
                        cmp.set("v.showMmainSpin",true);
                        var action = cmp.get("c.updateBankReconciliation");
                        action.setParams({"BRRec":JSON.stringify(cmp.get("v.BankRecon_obj"))});
                        action.setCallback(this,function(response){
                            var state= response.getState();
                            if(state ==='SUCCESS'){
                                if(response.getReturnValue() != ''){
                                    cmp.set("v.exceptionError",response.getReturnValue());
                                } else{
                                    cmp.set("v.ItemToEdit",'');
                                    cmp.set("v.showEditPopup",false);
                                    cmp.set("v.showMmainSpin",false);
                                    //cmp.set("v.exceptionError",'Updated Successfully');
                                    cmp.set("v.SaveErrorMsg2",'Successfully Updated Record');
                                    cmp.doInit();

                                }
                            }
                        });
                        $A.enqueueAction(action);
                    }
    },

    closeError : function(cmp,event, helper){
        cmp.set("v.exceptionError",'');
        cmp.set("v.showNewPopup",false);
    },

    saveNewBankRecon_obj :function(cmp, event, helper) {
        if(cmp.get("v.BankRecon_obj2.Name")=="") cmp.set("v.SaveErrorMsg3",'Please Enter the Name');
        else if(cmp.get("v.BankRecon_obj2.Start_Date__c")=="") cmp.set("v.SaveErrorMsg3",'Please Enter the Start Date');
            else if(cmp.get("v.BankRecon_obj2.End_Date__c")=="") cmp.set("v.SaveErrorMsg3",'Please Enter the End Date');
                else if(cmp.get("v.BankRecon_obj2.Start_Date__c")>cmp.get("v.BankRecon_obj2.End_Date__c")) cmp.set("v.SaveErrorMsg3",'End Date should be greater then Start Date');
        //else if(cmp.get("v.BankRecon_obj.Organisation__c")==null) cmp.set("v.SaveErrorMsg3",'Please select the Organisation');
        //else if(cmp.get("v.BankRecon_obj.Bank_Account__c")==null) cmp.set("v.SaveErrorMsg3",'Please select the Bank Account');
                    else{

                        cmp.set("v.showMmainSpin",true);
                        var action = cmp.get("c.updateBankReconciliation");
                        action.setParams({"BRRec":JSON.stringify(cmp.get("v.BankRecon_obj2"))});
                        action.setCallback(this,function(response){
                            var state= response.getState();
                            if(state ==='SUCCESS'){
                                console.log('response.getReturnValue()'+response.getReturnValue());
                                if(response.getReturnValue() != ''){
                                    cmp.set("v.exceptionError",'Please Enter the Valid Amount');
                                } else{
                                    cmp.set("v.showNewPopup",false);
                                    cmp.set("v.showMmainSpin",false);

                                    helper.showToast('Success!','success','Record Created Successfully');
                                    //cmp.set("v.BankRecon_obj2",null);
                                    //cmp.set("v.SaveErrorMsg2",'Successfully Created Record');
                                    cmp.doInit();
                                }
                            }
                        });
                        $A.enqueueAction(action);

                    }
    },

    handleStartDateChange: function(component, event, helper) {
    var newDate = event.getSource().get("v.value");
    component.set("v.BankRecon_obj2.Start_Date__c", newDate);

    console.log("✅ Updated component value: ", component.get("v.BankRecon_obj2.Start_Date__c"));

},

    handleEndDateChange: function(component, event, helper) {
    var newDate = event.getSource().get("v.value");
    component.set("v.BankRecon_obj2.End_Date__c", newDate);
        console.log('End Date',component.get("v.BankRecon_obj2.End_Date__c") );
},

    setShow : function(cmp,event,helper){
        cmp.set("v.startCount", 0);
        cmp.set("v.endCount", 0);
        cmp.set("v.Offset", 0);
        cmp.set("v.PageNum", 1);
        helper.fetchReconciliation(cmp, event);

    },

    Next : function(component,event,helper){
        if(component.get("v.endCount") != component.get("v.recSize")){
            var Offsetval = component.get("v.Offset") + parseInt(component.get('v.show'));
            //alert(Offsetval);
            component.set("v.Offset", Offsetval);
            //component.set("v.CheckOffset",true);
            component.set("v.PageNum",(component.get("v.PageNum")+1));
            helper.fetchReconciliation(component, event);
        }
    },
    NextLast : function(component,event,helper){
        var show = parseInt(component.get("v.show"));
        if(component.get("v.endCount") != component.get("v.recSize")){
            var Offsetval = (component.get("v.PNS").length-1)*show;
            //alert(Offsetval);
            component.set("v.Offset", Offsetval);
            //component.set("v.CheckOffset",true);
            component.set("v.PageNum",((component.get("v.Offset")+show)/show));
            //var currentTab = component.get("v.selectedTab");
            helper.fetchReconciliation(component, event);
        }
    },
    Previous : function(component,event,helper){
        if(component.get("v.startCount") > 1){
            var Offsetval = component.get("v.Offset") - parseInt(component.get('v.show'));
            //alert(Offsetval);
            component.set("v.Offset", Offsetval);
            //component.set("v.CheckOffset",true);
            component.set("v.PageNum",(component.get("v.PageNum")-1));
            helper.fetchReconciliation(component, event);}
    },
    PreviousFirst : function(component,event,helper){
        var show = parseInt(component.get("v.show"));
        if(component.get("v.startCount") > 1){
            var Offsetval = 0;
            //alert(Offsetval);
            component.set("v.Offset", Offsetval);
            //component.set("v.CheckOffset",true);
            component.set("v.PageNum",((component.get("v.Offset")+show)/show));
            helper.fetchReconciliation(component, event);}
    },

    yodleeCalled : function(component,event,helper){
        var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef : "c:YodleeTransaction",
            componentAttributes: {
            }
        });
        evt.fire();
    },

    navigateToClosingComponent : function(component, event, helper) {
        var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef : "c:ManageClosingOfBooksCheckList",
            componentAttributes: {
                AP:component.get("v.AccoutingPeriod"),
                OrgId :component.get("v.COBOrgId")
            }
        });
        evt.fire();
    }, 
    OfsetChange: function(component, event, helper) {
    var pageNum = parseInt(component.get("v.PageNum")); // Get the user-entered page number
    var show = parseInt(component.get("v.show")); // Number of records per page
    var totalPages = component.get("v.PNS").length; // Total number of pages

    // Validate the page number
    if (pageNum < 1 || isNaN(pageNum)) {
        pageNum = 1; // Default to first page if invalid
    } else if (pageNum > totalPages) {
        pageNum = totalPages; // Cap at the last page
    }

    // Calculate the new offset based on the page number
    var newOffset = (pageNum - 1) * show;

    // Update component attributes
    component.set("v.PageNum", pageNum);
    component.set("v.Offset", newOffset);

    // Fetch records for the new offset
    helper.fetchReconciliation(component, event);
}
})