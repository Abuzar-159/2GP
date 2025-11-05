({
    showToast : function(title, type, message) {

        var toastEvent = $A.get("e.force:showToast");
        if(toastEvent != undefined){
            toastEvent.setParams({
                "mode":"dismissible",
                "title": title,
                "type": type,
                "message": message
            });
            toastEvent.fire();
        }
    },

    validateExpenseLines: function(component) {
        var exList = component.get("v.expenseWrap");
        console.log('exp '+JSON.stringify(exList));
        // var expense = component.get("v.expenseObj"); // to get Status__c

        var accList = component.get("v.accList") || [];
        var errors = [];
        var missingVendor = 0, missingCOA = 0, missingAttachment = 0;
        var missingAttachmentLines = [];
        var accMap = {};
        var expense = component.get("v.Expense"); // to get Status__c

        console.log('AZ expense -->', JSON.stringify(expense));
        console.log('AZ expense id -->', expense.Id);
        console.log('AZ expense Status__c -->', expense.Status__c);
        

        for (var j = 0; j < accList.length; j++) {
            var att = accList[j];
            if (att && att.ParentId) {
                accMap[att.ParentId] = att;
            }
        }
        console.log('AZ accMap -->', +JSON.stringify(accMap));

        for (var i = 0; i < exList.length; i++) {
            var line = exList[i].ExpLI || exList[i];
                    var attachments = exList[i].Attachments || [];

            console.log('AZ line --> ', line);

            if (!line) continue;
            // Vendor__c required
            if (!line.Vendor__c) {
                missingVendor++;
            }
            // Chart_of_Account__c required unless Bill Payment or Interim payment
            if (
                (!line.Chart_Of_Account__c) &&
                (line.Expense_Type__c !== 'Bill Payment' && line.Expense_Type__c !== 'Interim payment')

            ) {
                console.log('AZ line.Expense_Type__c --> ', line.Expense_Type__c!== 'Interim payment');
                console.log('AZ line.Chart_of_Account__c -->', line.Chart_Of_Account__c);
                console.log('AZ line.Expense_Type__c --> ', line.Expense_Type__c!== 'Bill Payment');



                missingCOA++;
            }
            // Attachment required unless Bill Payment or Interim payment
            if (
                (line.Expense_Type__c !== 'Bill Payment' && line.Expense_Type__c !== 'Interim payment') &&
                ((exList[i].Attachments == null))
            ) {
                console.log('AZ line.Expense_Type__c --> ', line.Expense_Type__c !== 'Interim payment');
                console.log('AZ line.Expense_Type__c -->', line.Expense_Type__c !== 'Bill Payment');
                // console.log('AZ accMap[line.Id] -->', accMap[line.Id]);
                console.log('AZ Attachments  -->', exList[i].Attachments);



                missingAttachment++;
            }
             // ✅ Handle missing attachment for Submitted
        if (
            
            expense.Status__c  === 'Submitted' &&
            attachments.length === 0 &&
            line.Expense_Type__c !== 'Bill Payment' &&
            line.Expense_Type__c !== 'Interim payment'
        ) { 
            console.log('AZ - Missing attachment for submitted line:', line.Name);            
            missingAttachmentLines.push(line.Name || 'Unknown');
        }
        }
        if (missingVendor > 0) {
            errors.push("Vendor is required for " + missingVendor + " line item(s)");
        }
        else if (missingCOA > 0) {
            errors.push("Expense Account is required for " + missingCOA + " line item(s)");
        }
        else if (missingAttachment > 0) {
            // errors.push("Attachment is required for " + missingAttachment + " line item(s)");
              errors.push(
                "Line item '" + (line.Name || 'Unknown') + "' is submitted but missing a receipt. " +
                "Please change the status to Draft, save the expense, then edit it and attach the receipt."
            );
        }
        else if(missingAttachmentLines.length > 0){
            errors.push("Please add attachments for  "+ (line.Name || 'Unknown'));
        }
        return errors;
    },

//     validateExpenseLines: function(component) {
//     var exList = component.get("v.expenseWrap");
//     var accList = component.get("v.accList") || [];
//         var expense = JSON.stringify(component.get("v.Expense")); // to get Status__c
//         console.log('AZ expense id -->', expense.Id);
        
//         // console.log('AZ expense -->', expense[0].Status__c);
        
//     var status = 'submitted'; 

//     var errors = [];
//     var missingVendor = 0, missingCOA = 0, missingNotSavedAttachment = 0, missingSavedAttachment = 0;
//     var accMap = {};

//     // Build attachment map
//     for (var j = 0; j < accList.length; j++) {
//         var att = accList[j];
//         if (att && att.ParentId) {
//             accMap[att.ParentId] = att;
//         }
//     }

//     console.log('AZ accMap -->', JSON.stringify(accMap));

//     for (var i = 0; i < exList.length; i++) {
//         var line = exList[i].ExpLI || exList[i];
//         var attachments = exList[i].Attachments || [];

//         console.log('AZ line --> ', line);

//         if (!line) continue;

//         // ✅ Vendor__c required
//         if (!line.Vendor__c) {
//             missingVendor++;
//         }

//         // ✅ Chart_of_Account__c required unless Bill Payment or Interim payment
//         if (
//             (!line.Chart_Of_Account__c) &&
//             (line.Expense_Type__c !== 'Bill Payment' && line.Expense_Type__c !== 'Interim payment')
//         ) {
//             missingCOA++;
//         }

//         // ✅ Attachment check only when status is Submitted
//         if (status === 'Submitted') {
//             let hasAttachment = accMap[line.Id] || (attachments.length > 0);

//             if (!line.Id) {
//                 // Not saved yet, can't attach
//                 missingNotSavedAttachment++;
//             } else if (!hasAttachment) {
//                 // Saved but no attachment
//                 missingSavedAttachment++;
//             }
//         }
//     }

//     // ✅ Add error messages *outside* the loop
//     if (missingVendor > 0) {
//         errors.push("Vendor is required for " + missingVendor + " line item(s)");
//     }

//     else if (missingCOA > 0) {
//         errors.push("Expense Account is required for " + missingCOA + " line item(s)");
//     }

//     else if (missingNotSavedAttachment > 0) {
//         errors.push(
//             "One or more line items are submitted but missing a receipt. " +
//             "Please change the status to Draft, save the expense, then edit and attach the receipts."
//         );
//     }

//    else  if (missingSavedAttachment > 0) {
//         errors.push("Please add attachments for " + missingSavedAttachment + " submitted line item(s).");
//     }

//     return errors;
// },


expli2expliWP: function(component, event, helper) {
    var expli1 = component.get("v.expli"); // List of Expense Line Items
    var accList1 = component.get("v.accList"); // List of Attachments from Apex
    var expList = component.get("v.expenseWrap");

    // Create a map to group attachments by their parent ID
    var attachmentMap = {};
    if (accList1) {
        for (var j = 0; j < accList1.length; j++) {
            var attachment = accList1[j];
            var parentId = attachment.ParentId;

            // If the parentId doesn't exist in the map, create a new empty array for it
            if (!attachmentMap[parentId]) {
                attachmentMap[parentId] = [];
            }
            // Push the current attachment to the corresponding parentId array
            attachmentMap[parentId].push(attachment);
        }
    }

    // Now, iterate through the expense line items and assign the list of attachments from the map
    for (var i = 0; i < expli1.length; i++) {
        var expenseLineItem = expli1[i];

        // Push a new wrapper object for the current line item
        expList.push({sObjectType: 'ExpenseWrapper'});
        expList[i].ExpLI = expenseLineItem;
        expList[i].isSelected = true;

        // Assign the list of attachments from the map to the wrapper
        // Use the logical OR operator to handle cases where a line item has no attachments
        expList[i].Attachments = attachmentMap[expenseLineItem.Id] || [];
    }

    component.set("v.expenseWrap", expList);
},

    validationCheckName : function (component, event) {
        var NOerrors = true;
        var exName = component.find("exName1");
        if(!$A.util.isUndefined(exName))
            NOerrors =  this.checkValidationField(exName);

        return NOerrors;
    },

    validationCheckexpliName : function (component, event, helper) {

        var NOerrors = true;
        var expliNameEle = [];
        expliNameEle = component.get("v.expenseWrap");

        try{
            for(var i in expliNameEle){
                if(expliNameEle[i].ExpLI.Name == null || expliNameEle[i].ExpLI.Name == '' ||  expliNameEle[i].ExpLI.Name == undefined) {

                    NOerrors = false;
                    return NOerrors;
                }
                else{
                    NOerrors = true;

                }
            }
        }catch(ex){}

        return NOerrors;
    },

    checkvalidationLookup : function(poli_List){
        if($A.util.isEmpty(poli_List.get("v.selectedRecord.Id"))){
            poli_List.set("v.inputStyleclass","hasError");
            return false;
        }else{
            poli_List.set("v.inputStyleclass","");
            return true;
        }
    },

    checkValidationField : function(cmp){
        if($A.util.isEmpty(cmp.get("v.value"))){
            cmp.set("v.class","hasError");
            return false;
        }else{
            cmp.set("v.class","");
            return true;
        }

    },

    FieldAccess:function (component, event) {

        var action=component.get("c.AddExpenseCheckFLS");
        action.setCallback(this,function(response){
            if(response.getState() === "SUCCESS"){
                component.set('v.AddExpenseFLSCheck',response.getReturnValue());
            }
            else{
                var errors = response.getError();
                console.log("err -> ", errors);
            }
        });
        $A.enqueueAction(action);
    },

})