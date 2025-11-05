({
     toggleTabs : function(component, event, helper){
        var tab = event.currentTarget.dataset.tab;
        if(tab != component.get("v.Tab")) component.set("v.Tab", tab);
         if(tab == 'tab4'){
             helper.fetchPaidAmount(component, event);
         }else{
             helper.doInit(component, event);
         }
    },
    
    toggleViews : function(component, event){
        var view = event.currentTarget.dataset.tab;
        if(view != component.get("v.View")) component.set("v.View", view);
    },
    
    doInit: function(component, event, helper) {
        helper.doInit(component, event);
        helper.fetchCurrencyCode(component, event, helper);
        helper.FieldAccess(component, event);
        /*
            if(component.get("v.ftctrl")==true){
                var tab1 = component.find("articleOne").getElement();
                //                $A.util.addClass(tab1,'slds-show');
                $A.util.removeClass(tab1,'slds-hide');
                component.set("v.ftctrl",false);
            }
        */
    },
    
    display : function(component, event, helper) { //displays all expenses of current user.
        helper.doInit(component, event);
        var actionNew = component.get("c.getSheet");
        actionNew.setParams({
            FiscalYear : component.get("v.selectedFY"),
            UserId : component.get("v.UserId")
        });
        actionNew.setCallback(this, function(response) {
            if(response.getState() === "SUCCESS"){
                component.set("v.ExpenseListWP", response.getReturnValue());
                var eXwrap = component.get("v.ExpenseListWP");
                var EXlist = [];
                for(var i in eXwrap){
                    EXlist.push(eXwrap[i].Expense1);
                }
                component.set("v.table", EXlist);
            }
        });
        $A.enqueueAction(actionNew);
    },
    
    displayRefund : function(component, event, helper) { //displays all expenses of current user.
        helper.doInit(component, event);
        var actionNew = component.get("c.getSheetRefund");
        actionNew.setParams({
            FiscalYear : component.get("v.selectedFY"),
            UserId : component.get("v.UserId")
        });
        actionNew.setCallback(this, function(response) {
            if(response.getState() === "SUCCESS"){
                component.set("v.ExpenseListWP", response.getReturnValue());
                var eXwrap = component.get("v.ExpenseListWP");
                var EXlist = [];
                for(var i in eXwrap){
                    EXlist.push(eXwrap[i].Expense1);
                }
                component.set("v.table4", EXlist);
            }
        });
        $A.enqueueAction(actionNew);
    },
    
    
    displayApproved : function(component, event, helper) {
        var actionNew = component.get("c.getSheetApproved");
        actionNew.setParams({
            FiscalYear : component.get("v.selectedFY")
        });
        actionNew.setCallback(this, function(response) {
            if(response.getState() === "SUCCESS"){
                component.set("v.ApprovedExpenseListWP", response.getReturnValue());
                var eXwrap = component.get("v.ApprovedExpenseListWP");
                var EXlist = [];
                for(var i in eXwrap){
                    EXlist.push(eXwrap[i].Expense1);
                }
                component.set("v.table2", EXlist);
            }
        });
        $A.enqueueAction(actionNew);
    },
    
    /*getExpenseDetailsApproved: function(component) {
        $A.util.removeClass(component.find('mainSpin'), "slds-hide");
        var action = component.get("c.getApprovedExpenses");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                cmp.set("v.table2", response.getReturnValue());
            }
            $A.util.addClass(component.find('mainSpin'), "slds-hide");
        });
        $A.enqueueAction(action);
    },*/
    
    doesInit: function(component, event, helper) {
        $A.util.removeClass(component.find('mainSpin'), "slds-hide");
        var action = component.get("c.getEmployeeDetails"); // method in the apex class
        action.setCallback(this, function(a) {
            component.set("v.EmpDetails", a.getReturnValue()); 
            $A.util.addClass(component.find('mainSpin'), "slds-hide");
        });
        $A.enqueueAction(action);
    },
    
    //to delete Expenses
 handleDelClick: function(component, event, helper) {
    var self = this;
    console.log('handleDelClick triggered');
    if (window.confirm("Are you sure you want to delete this expense?")) {
        console.log('Confirmation accepted');
        var recordId = event.currentTarget.dataset.recordId;
        var listIndex = event.currentTarget.dataset.index;
        console.log('Record ID:', recordId);
        console.log('List Index:', listIndex);

        if (!recordId || listIndex === undefined) {
            console.log('Invalid recordId or index');
            helper.showToast(component, "Error", "Invalid record or index.", "error");
            return;
        }

        var spinner = component.find('mainSpin');
        if (spinner) {
            $A.util.removeClass(spinner, "slds-hide");
        } else {
            console.log('Spinner not found');
        }

        var deleteAction = component.get("c.deleteExpense");
        deleteAction.setParams({
            "recordId": recordId
        });

        deleteAction.setCallback(self, function(response) {
            console.log('Callback triggered, state:', response.getState());
            var spinner = component.find('mainSpin');
            if (spinner) {
                $A.util.addClass(spinner, "slds-hide");
            }

            if (response.getState() === "SUCCESS") {
                var deletedRecordId = response.getReturnValue();
                console.log('Return Value:', deletedRecordId);
                if (deletedRecordId) {
                    var deleteEvent = component.getEvent("delete");
                    if (deleteEvent) {
                        deleteEvent.setParams({
                            "listIndex": listIndex,
                            "oldRecord": component.get("v.table")[listIndex]
                        }).fire();
                        console.log('Delete event fired');
                        console.log('Calling showToast with title: Success, message: Expense deleted successfully., type: success');
                        helper.showToast(component, "Success", "Expense deleted successfully.", "success");
                    } else {
                        console.log('Delete event not found');
                        console.log('Calling showToast with title: Error, message: Delete event not registered., type: error');
                        helper.showToast(component, "Error", "Delete event not registered.", "error");
                    }
                } else {
                    console.log('Deletion failed, null return value');
                    console.log('Calling showToast with title: Error, message: Failed to delete expense. Record may not exist or you lack permission., type: error');
                    helper.showToast(component, "Error", "Failed to delete expense. Record may not exist or you lack permission.", "error");
                }
            } else {
                var errors = response.getError();
                var errorMsg = errors && errors[0] && errors[0].message ? errors[0].message : "Unknown error occurred.";
                console.log('Error in callback:', errorMsg);
                console.log('Calling showToast with title: Error, message: Failed to delete expense: ' + errorMsg + ', type: error');
                helper.showToast(component, "Error", "Failed to delete expense: " + errorMsg, "error");
            }
        });

        console.log('Enqueuing action');
        $A.enqueueAction(deleteAction);
    } else {
        console.log('Confirmation canceled');
    }
},


    //to edit Expenses
    EditClick: function(component, event, helper) {
       // $A.util.removeClass(component.find('mainSpin'), "slds-hide");
        var ExpenseId = event.currentTarget.dataset.record;
        helper.Navigate(component, event, ExpenseId);
       // $A.util.addClass(component.find('mainSpin'), "slds-hide");
    },
    
    selectFY : function(component, event, helper) {
        //$A.util.removeClass(component.find('mainSpin'), "slds-hide");
        $A.enqueueAction(component.get("c.display"));
        $A.enqueueAction(component.get("c.displayApproved"));
        helper.doInit(component, event);
    },
    
    CreateExpense: function(component, event, helper) {
        //$A.util.removeClass(component.find('mainSpin'), "slds-hide");
         console.log('Im here in the CreateExpense');
        try {
        var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef : "c:AddExpense"
        });
        evt.fire();
        console.log(evt);
        } catch (error) {
            console.log(error);
        }
        //$A.util.addClass(component.find('mainSpin'), "slds-hide");
    },
    

    handleExpenseDelete: function(component, event, helper) {
        console.log('handleExpenseDelete called, listIndex:', event.getParam('listIndex'));
        var listIndex = event.getParam('listIndex');
        var oldRecord = event.getParam('oldRecord');

        // Update v.table (List View)
        var table = component.get('v.table') || [];
        console.log('Current table:', JSON.stringify(table));
        if (listIndex >= 0 && listIndex < table.length) {
            table.splice(listIndex, 1);
            component.set('v.table', table);
            console.log('Table updated:', JSON.stringify(table));
        } else {
            console.log('Invalid listIndex for v.table:', listIndex);
        }

        // Update v.ExpenseListWP (Grid View)
        var expenseListWP = component.get('v.ExpenseListWP') || [];
        console.log('Current ExpenseListWP:', JSON.stringify(expenseListWP));
        if (listIndex >= 0 && listIndex < expenseListWP.length) {
            expenseListWP.splice(listIndex, 1);
            component.set('v.ExpenseListWP', expenseListWP);
            console.log('ExpenseListWP updated:', JSON.stringify(expenseListWP));
        } else {
            console.log('Invalid listIndex for v.ExpenseListWP:', listIndex);
        }
    },

    // Existing handleDelClick function (unchanged for brevity, but included for reference)
  

   
    
    sortByName: function(component, event, helper) {
        component.set("v.tabSort", "S");
        helper.sortBy(component, "Name");
    },
    
    sortByProject: function(component, event, helper) {
        component.set("v.tabSort", "S");
        helper.sortBy(component, "Project__r.Name");
    },
    
    sortByAmount: function(component, event, helper) {
        component.set("v.tabSort", "S");
        helper.sortBy(component, "Amount_Submitted__c");
    },
    
    sortByVat: function(component, event, helper) {
        component.set("v.tabSort", "S");
        helper.sortBy(component, "VAT_Amount__c");
    },
    
    sortByClaimed: function(component, event, helper) {
        component.set("v.tabSort", "S");
        helper.sortBy(component, "Amount__c");
    },
    
    sortByDate: function(component, event, helper) {
        component.set("v.tabSort", "S");
        helper.sortBy(component, "Date__c");
    },
    
    sortByNameApproved: function(component, event, helper) {
        component.set("v.tabSort", "A");
        helper.sortByApproved(component, "Name");
    },
    
    sortByProjectApproved: function(component, event, helper) {
        component.set("v.tabSort", "A");
        helper.sortByApproved(component, "Project__r.Name");
    },
    
    sortByAmountApproved: function(component, event, helper) {
        component.set("v.tabSort", "A");
        helper.sortByApproved(component, "Amount_Submitted__c");
    },
    
    sortByVatApproved: function(component, event, helper) {
        component.set("v.tabSort", "A");
        helper.sortByApproved(component, "VAT_Amount__c");
    },
    
    sortByClaimedApproved: function(component, event, helper) {
        component.set("v.tabSort", "A");
        helper.sortByApproved(component, "Amount__c");
    }, 
    
    sortByDateApproved: function(component, event, helper) {
        component.set("v.tabSort", "A");
        helper.sortByApproved(component, "Date__c");
    },
    
    sortByNameEmp : function(component, event, helper) {
        component.set("v.tabSort", "E");
        helper.sortByEmp(component, "Name");
    },
    
    sortByEmpNameEmp : function(component, event, helper) {
        component.set("v.tabSort", "E");
        helper.sortByEmp(component, "Employee__r.First_Name__c");
    },
    
    sortByProjectEmp : function(component, event, helper) {
        component.set("v.tabSort", "E");
        helper.sortByEmp(component, "Project__r.Name");
    },
    
    sortBySubmittedEmp : function(component, event, helper) {
        component.set("v.tabSort", "E");
        helper.sortByEmp(component, "Amount_Submitted__c");
    },
    
    sortByVatEmp : function(component, event, helper) {
        component.set("v.tabSort", "E");
        helper.sortByEmp(component, "VAT_Amount__c");
    },
    
    sortByClaimedEmp : function(component, event, helper) {
        component.set("v.tabSort", "E");
        helper.sortByEmp(component, "Amount__c");
    }, 
    
    sortByDateEmp : function(component, event, helper) {
        component.set("v.tabSort", "E");
        helper.sortByEmp(component, "Date__c");
    },
    
/*    expenseManager : function(component, event, helper){
        var operation = event.getParam("value");
        if(operation == "Edit"){
            helper.Navigate(component, event, event.getSource().get("v.value"));
        }
        else if(operation == "Delete"){
            console.log('hey i was called ');
            if (confirm("Are you sure you want to delete this expense?")) {
                var deleteAction = component.get("c.deleteExpense");
                deleteAction.setParams({
                    "recordId": event.getSource().get("v.value")
                });
                deleteAction.setCallback(this, function(response) {
                    if (response.getReturnValue() != null) {
                        var deleteEvent = component.getEvent("delete");
                        deleteEvent.setParams({
                            "listIndex": event.getSource().get("v.name"),
                            "oldRecord": component.get("v.table")[event.getSource().get("v.name")]
                        }).fire();
                    }
                    //$A.util.addClass(component.find('mainSpin'), "slds-hide");
                });
                // Enqueue the action
                $A.enqueueAction(deleteAction);
                return true;
            }
        }
    },*/
 expenseManager: function(component, event, helper) {
    var operation = event.getParam("value");
    console.log('expenseManager triggered, operation:', operation);
    if (operation === "Edit") {
        console.log('Edit operation, navigating with recordId:', event.getSource().get("v.value"));
        helper.Navigate(component, event, event.getSource().get("v.value"));
    } else if (operation === "Delete") {
        console.log('Delete operation triggered');
        if (window.confirm("Are you sure you want to delete this expense?")) {
            console.log('Confirmation accepted');

            // Get recordId and listIndex from event source
            var source = event.getSource();
            var recordId = source.get("v.value");
            var listIndex = source.get("v.name");
            console.log('Record ID:', recordId);
            console.log('List Index:', listIndex);

            // Validate attributes
            if (!recordId || listIndex === undefined) {
                console.log('Invalid recordId or index');
                helper.showToast(component, "Error", "Invalid record or index.", "error");
                return;
            }

            // Show spinner
            var spinner = component.find('mainSpin');
            if (spinner) {
                $A.util.removeClass(spinner, "slds-hide");
                console.log('Spinner shown');
            } else {
                console.log('Spinner not found');
            }

            var deleteAction = component.get("c.deleteExpense");
            deleteAction.setParams({
                "recordId": recordId
            });

            deleteAction.setCallback(this, function(response) {
                console.log('Callback triggered, state:', response.getState());
                // Hide spinner
                if (spinner) {
                    $A.util.addClass(spinner, "slds-hide");
                    console.log('Spinner hidden');
                }

                if (response.getState() === "SUCCESS") {
                    var deletedRecordId = response.getReturnValue();
                    console.log('Return Value:', deletedRecordId);
                    if (deletedRecordId) {
                        var deleteEvent = component.getEvent("delete");
                        var parsedIndex = parseInt(listIndex); // Ensure index is a number
                        if (deleteEvent) {
                            var table = component.get("v.table");
                            console.log('Table before event:', JSON.stringify(table));
                            console.log('Firing delete event with index:', parsedIndex);
                            deleteEvent.setParams({
                                "listIndex": parsedIndex,
                                "oldRecord": table[parsedIndex]
                            }).fire();
                            console.log('Delete event fired');
                        } else {
                            console.log('Delete event not found, updating table directly');
                            // Fallback: Update table directly
                            var table = component.get("v.table");
                            if (table && parsedIndex >= 0 && parsedIndex < table.length) {
                                table.splice(parsedIndex, 1);
                                component.set("v.table", table);
                                console.log('Table updated directly:', JSON.stringify(table));
                            } else {
                                console.log('Invalid table or index for direct update');
                                helper.showToast(component, "Error", "Failed to update table.", "error");
                            }
                        }
                        helper.showToast(component, "Success", "Expense deleted successfully.", "success");
                    } else {
                        console.log('Deletion failed, null return value');
                        helper.showToast(component, "Error", "Failed to delete expense. Record may not exist or you lack permission.", "error");
                    }
                } else {
                    var errors = response.getError();
                    var errorMsg = errors && errors[0] && errors[0].message ? errors[0].message : "Unknown error occurred.";
                    console.log('Error in callback:', errorMsg);
                    helper.showToast(component, "Error", "Failed to delete expense: " + errorMsg, "error");
                }
            });

            console.log('Enqueuing action');
            $A.enqueueAction(deleteAction);
        } else {
            console.log('Confirmation canceled');
        }
    }
},
    
    EMPleaveManager : function(component, event, helper){
        var operation = event.getParam("value");
        if(operation == "Approve"){
            component.set("v.empExpenseId", event.getSource().get("v.value"));
            component.set("v.empARIndex", event.getSource().get("v.name"));
            $A.util.addClass(component.find("approveExpenseModal"), 'slds-fade-in-open');
            $A.util.addClass(component.find("newExpenseModalBackdrop"), 'slds-backdrop_open');
        }
        else if(operation == "Reject"){
            component.set("v.empExpenseId", event.getSource().get("v.value"));
            component.set("v.empARIndex", event.getSource().get("v.name"));
            $A.util.addClass(component.find("rejectExpenseModal"), 'slds-fade-in-open');
            $A.util.addClass(component.find("newExpenseModalBackdrop"), 'slds-backdrop_open');
        }
    },
    
    getExpDetailsEmp : function(component, event, helper) {
        var actionNew = component.get("c.getApproval");
        actionNew.setCallback(this, function(response) {
            if(response.getState() === "SUCCESS"){
                component.set("v.EmpExpenseListWP", response.getReturnValue());
                var eXwrap = component.get("v.EmpExpenseListWP");
                var EXlist = [];
                for(var i in eXwrap){
                    EXlist.push(eXwrap[i].Expense1);
                }
                component.set("v.empExpenses", EXlist);
            }
        });
        $A.enqueueAction(actionNew);
    },
    
    openApproveModal : function(component, event, helper){
        component.set("v.empExpenseId", event.currentTarget.dataset.recordId);
        component.set("v.empARIndex", event.currentTarget.dataset.index);
        $A.util.addClass(component.find("approveExpenseModal"), 'slds-fade-in-open');
        $A.util.addClass(component.find("newExpenseModalBackdrop"), 'slds-backdrop_open');
    },
    
    closeApproveModal : function(component, event, helper){
        component.set("v.empExpenseId", "");
        component.set("v.empARIndex", 0);
        component.set("v.A_Rcomment", "");
        $A.util.removeClass(component.find("approveExpenseModal"), 'slds-fade-in-open');
        $A.util.removeClass(component.find("newExpenseModalBackdrop"), 'slds-backdrop_open');
    },
    
    openRejectModal : function(component, event, helper){
        component.set("v.empExpenseId", event.currentTarget.dataset.recordId);
        component.set("v.empARIndex", event.currentTarget.dataset.index);
        $A.util.addClass(component.find("rejectExpenseModal"), 'slds-fade-in-open');
        $A.util.addClass(component.find("newExpenseModalBackdrop"), 'slds-backdrop_open');
    },
    
    closeRejectModal : function(component, event, helper){
        component.set("v.empExpenseId", "");
        component.set("v.empARIndex", 0);
        component.set("v.A_Rcomment", "");
        $A.util.removeClass(component.find("rejectExpenseModal"), 'slds-fade-in-open');
        $A.util.removeClass(component.find("newExpenseModalBackdrop"), 'slds-backdrop_open');
    },
    
    Approve : function(component, event, helper) {
        var action = component.get("c.saveApprovedExpense");
        action.setParams({
            reason: component.get("v.A_Rcomment"),
            tid   : component.get("v.empExpenseId"),
            sts: "Approved"
        })
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (component.isValid() && state === "SUCCESS") {
                $A.enqueueAction(component.get("c.getExpDetailsEmp"));
                $A.enqueueAction(component.get("c.closeApproveModal"));
                component.set("v.serverSuccess", "Expense Approved.");
                setTimeout(
                    $A.getCallback(function() {
                        component.set("v.serverSuccess","");                      
                    }), 5000
                );

            }
        });
        $A.enqueueAction(action);
    },
    
    Reject : function(component, event, helper) {
        var action = component.get("c.saveApprovedExpense");
        action.setParams({
            reason: component.get("v.A_Rcomment"),
            tid   : component.get("v.empExpenseId"),
            sts   : "Rejected"
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (component.isValid() && state === "SUCCESS") {
                $A.enqueueAction(component.get("c.getExpDetailsEmp"));
                $A.enqueueAction(component.get("c.closeRejectModal"));
                component.set("v.serverSuccess", "Expense Rejected.");
                setTimeout(
                    $A.getCallback(function() {
                        component.set("v.serverSuccess","");                      
                    }), 5000
                );

            }
        });
        $A.enqueueAction(action);
    }
    
})