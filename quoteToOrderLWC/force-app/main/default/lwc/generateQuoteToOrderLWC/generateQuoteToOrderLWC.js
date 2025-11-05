import { LightningElement, api, track, wire } from 'lwc';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import QUOTE_OBJECT from '@salesforce/schema/Quotes__c';
import STATUS_FIELD from '@salesforce/schema/Quotes__c.Status__c';
import QuoToOrd_Order_Type from '@salesforce/label/c.QuoToOrd_Order_Type';
import Bill_To_Address_LookUp from '@salesforce/label/c.Bill_To_Address_LookUp';
import Ship_To_Address_LookUp from '@salesforce/label/c.Ship_To_Address_LookUp';
import Description from '@salesforce/label/c.Description';
import ORDER_OBJECT from '@salesforce/schema/Order';
import TYPE_FIELD from '@salesforce/schema/Order.Type';

import ORDER_LABEL from '@salesforce/label/c.Order';
import QUOTE_LOOKUP from '@salesforce/label/c.Quotelookup';
import CONVERT_TO_ORDER from '@salesforce/label/c.QuoToOrd_Convert_to_Order';
import labelOrderName from '@salesforce/label/c.QuoToOrd_Order_Name';
import labelCustomerLookup from '@salesforce/label/c.Customer_lookup';
import labelOrderProfile from '@salesforce/label/c.Order_Profile';
import labelEmployee from '@salesforce/label/c.Employee_LookUp';
import labelStatus from '@salesforce/label/c.Status';
import EPOS_Product_Code from '@salesforce/label/c.EPOS_Product_Code';
import QuoToOrd_Product from '@salesforce/label/c.QuoToOrd_Product';
import QuoToOrd_Availability from '@salesforce/label/c.QuoToOrd_Availability';
import QuoToOrd_Price from '@salesforce/label/c.QuoToOrd_Price';
import Cost_Card_Quantity from '@salesforce/label/c.Cost_Card_Quantity';
import Discount_Plan from '@salesforce/label/c.Discount_Plan';
import Discount_Unit from '@salesforce/label/c.Discount_Unit';
import Tax from '@salesforce/label/c.Tax';
import NET from '@salesforce/label/c.NET';
import Gross from '@salesforce/label/c.Gross';
import QuoToOrd_Line_Description from '@salesforce/label/c.QuoToOrd_Line_Description';
import QuoToOrd_Line_items_not_available from '@salesforce/label/c.QuoToOrd_Line_items_not_available';
import SaveBtn from '@salesforce/label/c.SaveBtn';
import Cancel from '@salesforce/label/c.Cancel';




import saveOrderAndLine from '@salesforce/apex/ConvertQuoteToOrder.saveOrderAndLine';
import checkOrdStatus from '@salesforce/apex/ConvertQuoteToOrder.checkOrdStatus';
import getQuoteAndLine from '@salesforce/apex/ConvertQuoteToOrder.getQuoteAndLine';
import getDiscountPlan from '@salesforce/apex/ConvertQuoteToOrder.getDiscountPlan';



export default class generateQuoteToOrderLWC extends LightningElement {
    @api recordId;

    @api quoteId;
    // @track order = {};
    @track quote = {}; // initialized as empty
    @track orderStatusOptions = [];
    @track quoteName;
    @track errorMsg;
    @track listOfQuoteLine = [];
    @track orderTypeoptions = [];
    @track recType;
    @track orderAlreadyCreated = false;
    @track orderAlreadyCreatedMessage;
    @track contactFilter = '123';
    @track profileFilter = '';
    @track billToFilter = '';
    @track shipToFilter = '';
    @track qtpro = {
        qtLine: {
            Description__c: ''
        }
    };
    @track order = {
        sObjectType: 'Order',
        Name: '',
        AccountId: '',
        Contact__c: '',
        Contact__r: {
            Id: '',
            Name: ''
        },
        Order_Profile__c: '',
        Order_Profile__r: {
            Id: '',
            Name: ''
        },
        Employee__c: '',
        Employee__r: {
            Id: '',
            Name: ''
        },
        Status: '',
        Bill_To_Address__c: '',
        Bill_To_Address__r: {
            Id: '',
            Name: ''
        },
        Ship_To_Address__c: '',
        Ship_To_Address__r: {
            Id: '',
            Name: ''
        },
        Description: '',
        Type: ''
    };
    @track order = {
        Status: ''
    };
    @track orderTypeOptions = [];
    label = {
        QuoToOrd_Order_Type,
        Bill_To_Address_LookUp,
        Ship_To_Address_LookUp,
        Description,
        eposProductCode: EPOS_Product_Code,
        product: QuoToOrd_Product,
        availability: QuoToOrd_Availability,
        price: QuoToOrd_Price,
        costCardQuantity: Cost_Card_Quantity,
        discountPlan: Discount_Plan,
        discountUnit: Discount_Unit,
        tax: Tax,
        net: NET,
        gross: Gross,
        lineDescription: QuoToOrd_Line_Description,
        QuoToOrd_Line_items_not_available
    };
    @track Description = '';
    // Make this accessible externally if needed

    errorMsg = '';
    orderLabel = ORDER_LABEL;
    quoteLookupLabel = QUOTE_LOOKUP;
    convertToOrderLabel = CONVERT_TO_ORDER;
    labelOrderName = labelOrderName;
    labelCustomerLookup = labelCustomerLookup;
    labelOrderProfile = labelOrderProfile;
    labelEmployee = labelEmployee;
    labelStatus = labelStatus;
    quoteId = '';
    quoteName = '';
    recType = '';
    errorMsg = '';
    nameError = '';
    priceError = '';
    quanError = '';
    discError = '';
    dragIndex = '';
    orderAlreadyCreated = '';
    labelSaveBtn = SaveBtn;
    labelCancel = Cancel;


    // Get default recordTypeId for Quotes__c
    @wire(getObjectInfo, { objectApiName: QUOTE_OBJECT })
    objectInfo;

    // Fetch picklist values for Status__c
    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: STATUS_FIELD
    })
    wiredStatusValues({ data, error }) {
        if (data) {
            this.statusOptions = data.values.map(item => ({
                label: item.label,
                value: item.value
            }));
        } else if (error) {
            console.error('Error loading Status picklist values', error);
        }
    }

    //for the picklist values of the order type
    @wire(getObjectInfo, { objectApiName: ORDER_OBJECT })
    objectInfo;

    // Get Picklist Values based on default recordTypeId
    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: TYPE_FIELD
    })
    wiredPicklistValues({ data, error }) {
        if (data) {
            this.orderTypeOptions = data.values;
        } else if (error) {
            console.error('Error fetching order type picklist values', error);
        }
    }

    handleDiscountPercent() {
        // Implement logic if needed for discount processing
    }

    handleCancel() {
        // Equivalent to c.backToQuote
        // You can redirect to the quote record or previous screen
        if (this.quoteId) {
            window.location.href = '/' + this.quoteId;
        } else {
            window.history.back();
        }
    }


// Save handler
    handleSave() {
        console.log('🚀 In handleSave');

        try {
            console.log('📦 Current Order:', JSON.stringify(this.order));
            console.log('📝 Current Quote Lines:', JSON.stringify(this.listOfQuoteLine));

            // Validation checks
            if (!this.validationCheck()) {
                console.warn('⚠️ Validation failed - required fields missing');
                this.errorMsg = 'Please enter required fields.';
                return;
            }

            if (!this.validateFields()) {
                console.warn('⚠️ Field validation failed');
                return;
            }

            const orderName = this.order.Name || 'Update_Name';

            console.log('➡️ Calling Apex saveOrderAndLine with quoteId:', this.quoteId);
            console.log('list of quote line--->' + JSON.stringify(this.listOfQuoteLine));
            // return;
            // Call Apex
            saveOrderAndLine({
                listOfQuoteLine: JSON.stringify(this.listOfQuoteLine),
                quoteId: this.quoteId,
                orderName: orderName,
                customer: this.order.AccountId,
                contact: this.order.Contact__c,
                orderProfile: this.order.Order_Profile__c,
                employee: this.order.Employee__r?.Id,
                status: this.order.Status,
                orderType: this.order.Type,
                billToAdd: this.order.Bill_To_Address__c,
                shipToAdd: this.order.Ship_To_Address__c,
                description: this.order.Description,
                org: this.order.Employee__r?.Company__c
            })
                .then(result => {
                    console.log('✅ Apex Response:', result);

                    if (result.includes("An order product's Start Date can't be earlier")) {
                        this.errorMsg = "An order product's Start Date can't be earlier than Order Start Date.";
                    } else if (result.includes("Line Number @") || result.includes("Order Already created for")) {
                        this.errorMsg = result;
                    } else {
                        console.log('🔀 Redirecting to order:', result);
                        window.location.href = '/' + result;
                    }
                })
                .catch(error => {
                    console.error('❌ Error saving order (raw):', error);

                    // Log full error info
                    if (error && error.body) {
                        console.error('🔎 Error body:', JSON.stringify(error.body));
                    }

                    this.errorMsg =
                        error.body?.message ||
                        (Array.isArray(error.body)
                            ? error.body.map(e => e.message).join(', ')
                            : 'Unknown error');
                });
        } catch (e) {
            console.error('💥 Exception in handleSave:', e);
            this.errorMsg = 'Unexpected error: ' + e.message;
        }
    }

    handleOrderNameChange(event) {
        this.order.Name = event.target.value;
    }

    handleCustomerSelect(event) {
        this.order.AccountId = event.detail; // Assuming your lookup component fires selected record Id in detail
    }

    handleContactSelect(event) {
        this.order.Contact__c = event.detail;
    }
    handleProfileSelect(event) {
        this.order.Order_Profile__c = event.detail.selectedRecordId;
    }
    handleEmployeeSelect(event) {
        this.order.Employee__c = event.detail.selectedRecordId;
    }

    handleOrderStatusChange(event) {
        this.order.Status = event.detail.value;
    }
    handleOrderTypeChange(event) {
        this.order.Type = event.detail.value;
    }

    handleBillToSelect(event) {
        this.order.Bill_To_Address__c = event.detail.selectedRecordId;
    }

    handleShipToSelect(event) {
        this.order.Ship_To_Address__c = event.detail.selectedRecordId;
    }

    handleDescriptionChange(event) {
        this.order.Description = event.target.value;
    }

  // In your LWC JS
    handleLineDescriptionChange(event) {
              this.listOfQuoteLine.qtLine.Description__c  = event.target.value;

    //     console.log('ssss');
    // console.log('descriptin on chnage1--' +JSON.stringify);
    // this.listOfQuoteLine.qtLine.Description__c = event.target.value;
    // console.log('descriptin on chnage2--' +this.listOfQuoteLine.qtLine.Description__c);
    
    // Create new object for reactivity
    // this.qtpro = {
    //     ...this.qtpro,
    //     qtLine: {
    //         ...this.qtpro.qtLine,
    //         Description__c: newValue
    //     }
    // };

    // // Optionally update order line item in same place
    // this.orderLineItem = {
    //     ...this.orderLineItem,
    //     Description__c: newValue
    // };
}

    // handleUnitPrice(event) {
    //     const index = event.target.dataset.index-1 ;
    //     console.log('AZ handle unit Price ==>',index);
        
    //     this.taxCalculation();
    //     this.calculateQuoteLineValues();

    //     // handle logic
    // }
handleUnitPrice(event) {
    const index = event.target.dataset.index - 1; // adjust for your serialNumber
    const newUnitPrice = parseFloat(event.target.value) || 0;

    console.log(`Updating unit price for index ${index} to ${newUnitPrice}`);

    // ✅ Update the actual field used in calculations
    this.listOfQuoteLine = this.listOfQuoteLine.map((line, i) => {
        if (i === parseInt(index, 10)) {
            return {
                ...line,
                qtLine: {
                    ...line.qtLine,
                    List_Price__c: newUnitPrice
                }
            };
        }
        return line;
    });

    // ✅ Now recalculate tax + totals using updated price
    this.taxCalculation();
    this.calculateQuoteLineValues();
}

   handleQuantity(event) {
    console.log('AZ Handle quantity called');

    const index = event.target.dataset.index-1;      // Line index
    const quantity = parseFloat(event.target.value) || 0;
    console.log('AZ INDEX AND QUANTITY ==>', index, quantity);

    if (!this.order.AccountId) {
        this.errorMsg = 'Please Select Customer.';
        return;
    }
    if (!this.order.Order_Profile__c) {
        this.errorMsg = 'Please Select Order Profile.';
        return;
    }

    let listOfQuoteLine = [...this.listOfQuoteLine];
    let currentLine = listOfQuoteLine[index];

    // ✅ Update the local quantity immediately
    currentLine.qtLine.Quantity__c = quantity;
    listOfQuoteLine[index] = currentLine;
    this.listOfQuoteLine = listOfQuoteLine;

    if (quantity > 0) {
        getDiscountPlan({
            customer: this.order.AccountId,
            qtProfile: this.order.Order_Profile__c,
            prodId: currentLine.qtLine.Product__c,
            quantity: quantity
        })
            .then((res) => {
                let wrapper = res.qtLineWapper[0];
                currentLine.discountPlan = wrapper.discountPlan;
                currentLine.CurrentDiscounts = wrapper.CurrentDiscounts;
                currentLine.disPlans = wrapper.disPlans;
                currentLine.discountPercent = wrapper.discountPercent;
                currentLine.maxDiscount = wrapper.maxDiscount;
                currentLine.minDiscount = wrapper.minDiscount;
                currentLine.tierDists = wrapper.tierDists;

                listOfQuoteLine[index] = currentLine;
                this.listOfQuoteLine = listOfQuoteLine;

                console.log('✅ Updated line with discount plan');
                console.log('AZ calling tax calculation');

                // ✅ Recalculate prices for all lines
                this.taxCalculation();
                this.calculateQuoteLineValues();
        // this.prepareQuoteLines();

            })
            .catch((error) => {
                console.error('Error in getDiscountPlan:', JSON.stringify(error));

                if (error && error.body && error.body.message) {
                    this.errorMsg = error.body.message;
                } else if (error && error.message) {
                    this.errorMsg = error.message;
                } else {
                    this.errorMsg = 'An unexpected error occurred while fetching the discount plan.';
                }
            });
    }
    }
    

//     handleQuantity(event) {
//     console.log('AZ Handle quantity called');

//     const lineId = event.target.dataset.id; // Unique record Id
//     const quantity = parseFloat(event.target.value) || 0;
//     console.log('AZ LINE ID AND QUANTITY ==>', lineId, quantity);

//     if (!this.order.AccountId) {
//         this.errorMsg = 'Please Select Customer.';
//         return;
//     }
//     if (!this.order.Order_Profile__c) {
//         this.errorMsg = 'Please Select Order Profile.';
//         return;
//     }

//     let listOfQuoteLine = [...this.listOfQuoteLine];
//     let currentLineIndex = listOfQuoteLine.findIndex(item => item.qtLine.Id === lineId);

//     if (currentLineIndex === -1) {
//         console.error('❌ Could not find line for Id:', lineId);
//         return;
//     }

//     // ✅ Update the local quantity immediately
//     listOfQuoteLine[currentLineIndex].qtLine.Quantity__c = quantity;
//     this.listOfQuoteLine = listOfQuoteLine;

//     if (quantity > 0) {
//         getDiscountPlan({
//             customer: this.order.AccountId,
//             qtProfile: this.order.Order_Profile__c,
//             prodId: listOfQuoteLine[currentLineIndex].qtLine.Product__c,
//             quantity: quantity
//         })
//             .then((res) => {
//                 let wrapper = res.qtLineWapper[0];
//                 let currentLine = listOfQuoteLine[currentLineIndex];

//                 currentLine.discountPlan = wrapper.discountPlan;
//                 currentLine.CurrentDiscounts = wrapper.CurrentDiscounts;
//                 currentLine.disPlans = wrapper.disPlans;
//                 currentLine.discountPercent = wrapper.discountPercent;
//                 currentLine.maxDiscount = wrapper.maxDiscount;
//                 currentLine.minDiscount = wrapper.minDiscount;
//                 currentLine.tierDists = wrapper.tierDists;

//                 listOfQuoteLine[currentLineIndex] = currentLine;
//                 this.listOfQuoteLine = listOfQuoteLine;

//                 console.log('✅ Updated line with discount plan');
//                 this.taxCalculation();
//                 this.calculateQuoteLineValues();
//             })
//             .catch((error) => {
//                 console.error('Error in getDiscountPlan:', JSON.stringify(error));
//                 this.errorMsg =
//                     error?.body?.message ||
//                     error?.message ||
//                     'An unexpected error occurred while fetching the discount plan.';
//             });
//     }
// }


  handleDiscPlan(event) {
    console.log("inside handleDiscPlan");

    const currentProd = event.target.dataset.product; // dataset for product id
    const discountPlan = event.target.value;
    console.log("discountPlan:", discountPlan);

    let listOfQuoteLine = [...this.listOfQuoteLine];
    console.log("listOfQuoteLine:", listOfQuoteLine);

    if (discountPlan !== '') {
        for (let i = 0; i < listOfQuoteLine.length; i++) {
            if (currentProd === listOfQuoteLine[i].qtLine.Product__c) {
                listOfQuoteLine[i] = {
                    ...listOfQuoteLine[i],
                    discountPlan: discountPlan,
                    qtLine: {
                        ...listOfQuoteLine[i].qtLine,
                        Discount_Plan__c: discountPlan
                    }
                };

                for (let j = 0; j < listOfQuoteLine[i].disPlans.length; j++) {
                    if (discountPlan === listOfQuoteLine[i].disPlans[j].Id) {
                        const plan = listOfQuoteLine[i].disPlans[j];

                        if (plan.Default_Discount_Percentage__c !== undefined) {
                            // Percentage discount
                            listOfQuoteLine[i].isPercent = true;
                            listOfQuoteLine[i].discountPercent = plan.Default_Discount_Percentage__c || 0;
                            listOfQuoteLine[i].minDiscount = plan.Floor_Discount_Percentage__c || 0;
                            listOfQuoteLine[i].maxDiscount = plan.Ceiling_Discount_Percentage__c || 0;
                        } else {
                            // Value discount
                            listOfQuoteLine[i].isPercent = false;
                            listOfQuoteLine[i].discountPercent = plan.Default_Discount_Value__c || 0;
                            listOfQuoteLine[i].minDiscount = plan.Floor_Discount_Value__c || 0;
                            listOfQuoteLine[i].maxDiscount = plan.Ceiling_Discount_Value__c || 0;
                        }

                        this.listOfQuoteLine = listOfQuoteLine;

                        // Optionally recalculate tax/totals
                        this.taxCalculation();
                        this.calculateQuoteLineValues();
                        return;
                    }
                }
            }
        }
    } else {
        // No discount plan selected → reset values
        for (let i = 0; i < listOfQuoteLine.length; i++) {
            if (currentProd === listOfQuoteLine[i].qtLine.Product__c) {
                listOfQuoteLine[i] = {
                    ...listOfQuoteLine[i],
                    discountPlan: '',
                    isPercent: true,
                    discountPercent: 0,
                    minDiscount: 0,
                    maxDiscount: 0
                };
                this.listOfQuoteLine = listOfQuoteLine;

                this.taxCalculation();
                this.calculateQuoteLineValues();
                return;
            }
        }
    }
}


    handleDiscount(event) {
    console.log("inside handleDiscount");

    const currentIndex = parseInt(event.target.dataset.index-1); // index of the line
    const discount = parseFloat(event.target.value) || 0;

    console.log('discount :', discount);

    let listOfQuoteLine = [...this.listOfQuoteLine];
    let crtlistOfQuoteLine = { ...listOfQuoteLine[currentIndex] };

    if (discount !== '') {
        if (crtlistOfQuoteLine.maxDiscount !== 0) {
            if (discount > crtlistOfQuoteLine.maxDiscount) {
                this.errorMsg = "Discount was larger than Max discount";

                for (let i = 0; i < listOfQuoteLine.length; i++) {
                    if (i === currentIndex) {
                        for (let j = 0; j < listOfQuoteLine[i].disPlans.length; j++) {
                            if (crtlistOfQuoteLine.isPercent) {
                                crtlistOfQuoteLine.discountPercent = listOfQuoteLine[i].disPlans[j].Default_Discount_Percentage__c;
                                break;
                            } else {
                                crtlistOfQuoteLine.discountPercent = listOfQuoteLine[i].disPlans[j].Default_Discount_Value__c;
                            }
                        }
                        listOfQuoteLine[i] = crtlistOfQuoteLine;
                    }
                }

                this.listOfQuoteLine = listOfQuoteLine;

                // Recalculate tax & totals
                this.taxCalculation();
                this.calculateQuoteLineValues();
                return;
            } else {
                this.updateDiscountAndRecalculate(currentIndex, discount);
            }
        } else {
            this.updateDiscountAndRecalculate(currentIndex, discount);
        }
    }
}

updateDiscountAndRecalculate(index, discount) {
    let listOfQuoteLine = [...this.listOfQuoteLine];
    listOfQuoteLine[index] = {
        ...listOfQuoteLine[index],
        discountPercent: discount
    };
    this.listOfQuoteLine = listOfQuoteLine;

    // Recalculate after discount change
    this.taxCalculation();
    this.calculateQuoteLineValues();
}


    handleNavRecord(event) {
        const recordId = event.currentTarget.dataset.id;
        // navigation logic
    }
   

    taxCalculation() {
        console.log('AZ in tax calculation');
        
        let selectedProducts = [...this.listOfQuoteLine];

        selectedProducts.forEach((item) => {
            let discount = 0;
            let vatAmount = 0;
            let otherTax = 0;

            if (item.discountPercent !== 0) {
                if (item.isPercent) {
                    discount =
                        (item.qtLine.List_Price__c * item.qtLine.Quantity__c * item.discountPercent) /
                        100;
                } else {
                    discount =
                        item.qtLine.Quantity__c *
                        (item.discountPercent / item.qtLine.Quantity__c);
                }
            }

            if (item.tax.Tax_Rate__c !== undefined) {
                vatAmount =
                    item.tax.Apply_Tax_On__c === 'Cost Price'
                        ? (item.tax.Tax_Rate__c / 100) * item.qtLine.Cost_Price__c
                        : (item.tax.Tax_Rate__c / 100) *
                        (item.qtLine.List_Price__c * item.qtLine.Quantity__c - discount);
            }

            if (item.tax.Other_Tax_Rate__c !== undefined) {
                otherTax =
                    item.tax.Apply_Tax_On__c === 'Cost Price'
                        ? (item.tax.Other_Tax_Rate__c / 100) * item.qtLine.Cost_Price__c
                        : (item.tax.Other_Tax_Rate__c / 100) *
                        (item.qtLine.List_Price__c * item.qtLine.Quantity__c - discount);
            }

            item.vatAmount = vatAmount;
            item.otherTax = otherTax;
            item.qtLine.VAT_Amount__c = vatAmount;
            item.qtLine.Other_Tax__c = otherTax;
        });

        this.listOfQuoteLine = selectedProducts;
    }



    goBack() {
        if (this.recordId) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.recordId,
                    actionName: 'view'
                }
            });
        } else {
            // fallback if recordId is not present
            window.history.back();
        }
    }
    // disable Save if no quote lines
    get isSaveDisabled() {
        return this.listOfQuoteLine.length === 0;
    }
    get contactQuery() {
        console.log('contactQuery entered:');
        return this.order && this.order.AccountId
            ? ` AND AccountId = '${this.order.AccountId}'`
            : '';
    }
    //     getRowKey(qtpro, suffix = '') {
    //     return qtpro.qtLine.Id + suffix;
    // }


    get profileQuery() {
        return this.recType ? ` AND RecordTypeId ='${this.recType}'` : '';
    }
    get billToQuery() {
        return this.order.AccountId
            ? ` AND Customer__c = '${this.order.AccountId}' AND Is_Billing_Address__c = true`
            : '';
    }

    get shipToQuery() {
        return this.order.AccountId
            ? ` AND Customer__c = '${this.order.AccountId}' AND Is_Shipping_Address__c = true`
            : '';
    }
    // Derived property for checking lines exist
    get hasQuoteLines() {
        return this.listOfQuoteLine && this.listOfQuoteLine.length > 0;
    }

    isBackOrder(qtpro) {
        return qtpro.stock === 0;
    }

    getUnitPriceClass(qtpro) {
        return qtpro.qtLine.List_Price__c === '' ? 'hasError1 no-display1 inputWidth3' : 'no-display1 inputWidth3';
    }

    getQuantityClass(qtpro) {
        return qtpro.qtLine.Quantity__c === '' ? 'hasError1 inputWidth no-display1' : 'inputWidth no-display1';
    }

    getDiscountClass(qtpro) {
        return qtpro.discountPercent === '' ? 'hasError1 inputWidth1 no-display1' : 'inputWidth1 no-display1';
    }

   getNetValue(qtpro) {
    if (qtpro.isPercent) {
        // Percent-based discount
        return qtpro.qtLine.List_Price__c * qtpro.qtLine.Quantity__c -
               ((qtpro.qtLine.List_Price__c * qtpro.qtLine.Quantity__c) * qtpro.discountPercent) / 100;
    } else {
        // Flat amount discount
        return (qtpro.qtLine.List_Price__c * qtpro.qtLine.Quantity__c) -
               (qtpro.qtLine.Quantity__c * qtpro.discountPercent);
    }
}

getGrossValue(qtpro) {
    if (qtpro.isPercent) {
        // Percent-based discount + taxes
        return (qtpro.qtLine.List_Price__c * qtpro.qtLine.Quantity__c -
               ((qtpro.qtLine.List_Price__c * qtpro.qtLine.Quantity__c) * qtpro.discountPercent) / 100) +
               (qtpro.vatAmount + qtpro.otherTax);
    } else {
        // Flat amount discount + taxes
        return ((qtpro.qtLine.List_Price__c * qtpro.qtLine.Quantity__c) -
               (qtpro.qtLine.Quantity__c * qtpro.discountPercent)) +
               (qtpro.vatAmount + qtpro.otherTax);
    }
    }
    
    //  // --- Calculate VAT ---
    // getVatAmountTotal(qtpro) {
    //     return (qtpro.vatAmount || 0) + (qtpro.otherTax || 0);
    // }

    // // --- Calculate Net Price ---
    // getNetPrice(qtpro) {
    //     if (qtpro.qtLine.Product__r.Is_Subscribe__c) {
    //         // Subscription product
    //         const totalPrice =
    //             (qtpro.qtLine.List_Price__c * qtpro.qtLine.Quantity__c * (qtpro.qtLine.Month_Duration__c || 0)) +
    //             (qtpro.qtLine.List_Price__c * qtpro.qtLine.Quantity__c * (qtpro.qtLine.Duration_in_Days__c || 0) / 30);

    //         return qtpro.isPercent
    //             ? totalPrice - (totalPrice * qtpro.discountPercent / 100)
    //             : totalPrice - (qtpro.qtLine.Quantity__c * qtpro.discountPercent);
    //     } else {
    //         // Non-subscription product
    //         const totalPrice = qtpro.qtLine.List_Price__c * qtpro.qtLine.Quantity__c;

    //         return qtpro.isPercent
    //             ? totalPrice - (totalPrice * qtpro.discountPercent / 100)
    //             : totalPrice - (qtpro.qtLine.Quantity__c * qtpro.discountPercent);
    //     }
    // }

    // // --- Calculate Gross Price ---
    // getGrossPrice(qtpro) {
    //     return this.getNetPrice(qtpro) + this.getVatAmountTotal(qtpro);
    // }

    // // --- Prepare data for rendering ---
    // prepareQuoteLines() {
    //     this.listOfQuoteLine = this.listOfQuoteLine.map((item, index) => {
    //         return {
    //             ...item,
    //             serialNumber: index + 1,
    //             vatAmountTotal: this.getVatAmountTotal(item),
    //             netPrice: this.getNetPrice(item),
    //             grossPrice: this.getGrossPrice(item)
    //         };
    //     });
    // }




    // connectedCallback() {
    //     this.initializeComponent();
    //      if (this.listOfQuoteLine) {
    //          this.listOfQuoteLine = this.listOfQuoteLine.map((item, index) => {
    //         let vatAmountTotal = (item.vatAmount || 0) + (item.otherTax || 0);
    //         let netPrice = 0;
    //         let grossPrice = 0;

    //         // Check if subscription product
    //         if (item.qtLine.Product__r.Is_Subscribe__c) {
    //             if (item.isPercent) {
    //                 // Net price with % discount
    //                 netPrice =
    //                     ((item.qtLine.List_Price__c * item.qtLine.Quantity__c * item.qtLine.Month_Duration__c) +
    //                      (item.qtLine.List_Price__c * item.qtLine.Quantity__c * item.qtLine.Duration_in_Days__c / 30))
    //                     - (((item.qtLine.List_Price__c * item.qtLine.Quantity__c * item.qtLine.Month_Duration__c) +
    //                        (item.qtLine.List_Price__c * item.qtLine.Quantity__c * item.qtLine.Duration_in_Days__c / 30))
    //                        * item.discountPercent / 100);

    //                 grossPrice = netPrice + vatAmountTotal;
    //             } else {
    //                 // Net price with unit discount
    //                 netPrice =
    //                     ((item.qtLine.List_Price__c * item.qtLine.Quantity__c * item.qtLine.Month_Duration__c) +
    //                      (item.qtLine.List_Price__c * item.qtLine.Quantity__c * item.qtLine.Duration_in_Days__c / 30))
    //                     - (item.qtLine.Quantity__c * item.discountPercent);

    //                 grossPrice = netPrice + vatAmountTotal;
    //             }
    //         } else {
    //             // Non-subscription product
    //             if (item.isPercent) {
    //                 netPrice = (item.qtLine.List_Price__c * item.qtLine.Quantity__c) -
    //                            ((item.qtLine.List_Price__c * item.qtLine.Quantity__c) * item.discountPercent / 100);
    //                 grossPrice = netPrice + vatAmountTotal;
    //             } else {
    //                 netPrice = (item.qtLine.List_Price__c * item.qtLine.Quantity__c) -
    //                            (item.qtLine.Quantity__c * item.discountPercent);
    //                 grossPrice = netPrice + vatAmountTotal;
    //             }
    //         }

    //         return {
    //             ...item,
    //             serialNumber: index + 1,
    //             keyId: item.qtLine.Id + '-' + index, // unique key for <tr>
    //             subscriptionKey: item.qtLine.Id + '-' + index + '-subscription', // precompute subscription key
    //             vatAmountTotal,
    //             netPrice,
    //             grossPrice

    //         };
    //     });
    // }
    //     // Assuming listOfQuoteLine is already set somewhere
    // this.listOfQuoteLine = this.listOfQuoteLine.map(item => {
    //     return {
    //         ...item,
    //         subscriptionKey: `${item.qtLine.Id}-subscription`
    //     };
    // });
    //       if (this.recordId) {
    //           getQuoteAndLine({ quoteId: this.recordId })

    //               .then(result => {
    //             console.log('in log');

    //             // Map quote fields into order object
    //             this.order = {
    //                 ...this.order,
    //                 AccountId: result.AccountId,
    //                 Contact__c: result.ContactId,
    //                 Order_Profile__c: result.Order_Profile__c,
    //                 Employee__c: result.Employee__c,
    //                 Bill_To_Address__c: result.Bill_To_Address__c,
    //                 Ship_To_Address__c: result.Ship_To_Address__c,
    //                 Type: result.Type__c,
    //                 Description: result.Description
    //             };
    //         })
    //         .catch(error => {
    //             console.error('Error fetching quote details', error);
    //         });
    // }
    //    // this.orderStatusOptions = this.orderStatusOptionsFromApex();

    // }

    connectedCallback() {
        this.initializeComponent();
        // this.prepareQuoteLines();


        console.log('🚀 connectedCallback called with recordId:', this.quoteId);
        if (this.quoteId) {
            // this.fetchQuoteAndLine();
        } else {
            console.warn('⚠️ quoteId is undefined.');
        }
    }

    // fetchQuoteAndLine() {
    //     console.log('📞 Calling Apex with recordId:', this.quoteId);
    //     getQuoteAndLine({ quoteId: this.quoteId })
    //         .then(result => {
    //             console.log('✅ Apex Response:', JSON.parse(JSON.stringify(result)));
    //             this.order = result.quote;
    //             this.listOfQuoteLine = result.qtLineWapper || [];

    //             // Calculate tax, net and gross for each line item
    //             this.calculateQuoteLineValues();
    //         })
    //         .catch(error => {
    //             console.error('❌ Apex Error:', error);
    //         });
    // }

    calculateQuoteLineValues() {
        console.log('🧮 Calculating tax, net & gross for line items...');
        this.listOfQuoteLine = this.listOfQuoteLine.map((item, index) => {
            let vatAmountTotal = (item.vatAmount || 0) + (item.otherTax || 0);
            let netPrice = 0;
            let grossPrice = 0;

            // If subscription product
            if (item.qtLine.Product__r.Is_Subscribe__c) {
                if (item.isPercent) {
                    // Percentage discount for subscription
                    const totalPrice = (item.qtLine.List_Price__c * item.qtLine.Quantity__c * (item.qtLine.Month_Duration__c || 0))
                        + (item.qtLine.List_Price__c * item.qtLine.Quantity__c * (item.qtLine.Duration_in_Days__c || 0) / 30);
                    netPrice = totalPrice - (totalPrice * item.discountPercent / 100);
                } else {
                    // Fixed discount for subscription
                    const totalPrice = (item.qtLine.List_Price__c * item.qtLine.Quantity__c * (item.qtLine.Month_Duration__c || 0))
                        + (item.qtLine.List_Price__c * item.qtLine.Quantity__c * (item.qtLine.Duration_in_Days__c || 0) / 30);
                    netPrice = totalPrice - (item.qtLine.Quantity__c * item.discountPercent);
                }
            } else {
                // Non-subscription product
                const totalPrice = item.qtLine.List_Price__c * item.qtLine.Quantity__c;
                if (item.isPercent) {
                    netPrice = totalPrice - (totalPrice * item.discountPercent / 100);
                } else {
                    netPrice = totalPrice - (item.qtLine.Quantity__c * item.discountPercent);
                }
            }

            grossPrice = netPrice + vatAmountTotal;
            console.log('vatAmountTotal', vatAmountTotal);
            console.log('netPrice', netPrice);
            console.log('grossPrice', grossPrice);


            return {
                ...item,
                serialNumber: index + 1,
                vatAmountTotal,
                netPrice,
                grossPrice
            };
        });

        console.log('✅ Calculated listOfQuoteLine:', JSON.parse(JSON.stringify(this.listOfQuoteLine)));
    }

    initializeComponent() {
        console.log('🔁 Initializing... Quote ID:', this.quoteId);
        //  this.updateFilters();

        checkOrdStatus({ quoteId: this.quoteId })
            .then((res) => {
                console.log('✔ checkOrdStatus result:', res);
                if (res === 'Order not created') {
                    this.fetchQuoteAndLines();
                    //  this.fetchQuoteAndLine();

                } else {
                    this.orderAlreadyCreated = true;
                    this.orderAlreadyCreatedMessage = res;
                    this.showOrderExistsModal();


                }
            })

            .catch((error) => {
                console.error('❌ checkOrdStatus error:', error);
                this.errorMsg = this.extractErrorMessage(error);
            });
    }



    // (Optional) If coming from Apex or parent, map to combobox options
    orderStatusOptionsFromApex() {
        // Convert Aura list [{value:"New"}] to combobox format
        return this.orderStatusoptions
            ? this.orderStatusoptions.map(item => ({ label: item, value: item }))
            : [];
    }

    fetchQuoteAndLines() {
        getQuoteAndLine({ quoteId: this.quoteId })
            .then((res) => {
                console.log('✔ getQuoteAndLine result:', res);
                this.quoteName = res.quote?.Name;
                this.errorMsg = res.errorMsg;
                this.orderStatusoptions = res.status;
                this.orderTypeoptions = res.type1;

                this.order = {
                    Status: res.status?.[0],
                    Type: res.type1?.[0],
                    AccountId: res.quote?.Customer__c,
                    Contact__c: res.quote?.Contact__c,
                    Order_Profile__c: res.quote?.Order_Profile__c,
                    Bill_To_Address__c: res.quote?.Bill_To_Address__c,
                    Ship_To_Address__c: res.quote?.Ship_To_Address__c,
                    Employee__r: res.emp,
                    Employee__c: res.emp?.Id
                };

                this.recType = res.recType;
                this.listOfQuoteLine = res.qtLineWapper || [];
                console.log('list of qt ine ress-->' +JSON.stringify(this.listOfQuoteLine));
                this.calculateQuoteLineValues();
                        // this.prepareQuoteLines();



                if (this.listOfQuoteLine.length === 0) {
                    this.errorMsg = 'Line Items not available';
                }

                this.handleDiscountPercent(); // optional — if applicable
            })
            .catch((error) => {
                console.error('❌ getQuoteAndLine error:', error);
                this.errorMsg = this.extractErrorMessage(error);
            });
    }

    showOrderExistsModal() {
        const modal = this.template.querySelector('.delModal');
        const backdrop = this.template.querySelector('.delModalBackdrop');
        if (modal) modal.classList.add('slds-fade-in-open');
        if (backdrop) backdrop.classList.add('slds-backdrop_open');
    }

    extractErrorMessage(error) {
        if (error?.body?.message) {
            return error.body.message;
        }
        return 'Unknown error';
    }

    checkValidationLookup(element) {
        // element = lightning-input-lookup or custom input component
        const selectedId = element?.selectedRecordId;

        if (!selectedId) {
            element.classList.add('hasError');    // Add error class
            return false;
        } else {
            element.classList.remove('hasError'); // Remove error class
            return true;
        }
    }


    // validationCheck() {
    //     let valid = true;

    //     ['customer', 'profile', 'contact', 'billToAdd', 'shipToAdd'].forEach(fieldId => {
    //         const inputCmp = this.template.querySelector(`[data-id="${fieldId}"]`);
    //         if (!inputCmp || !inputCmp.value) {
    //             inputCmp.classList.add('slds-has-error');
    //             valid = false;
    //         } else {
    //             inputCmp.classList.remove('slds-has-error');
    //         }
    //     });

    //     return valid;
    // }
    // Required fields validation
    
    // validationCheck() {
    //     const customer = this.template.querySelector('[data-id="currCustomer"]');
    //     const profilling = this.template.querySelector('[data-id="currProfile"]');
    //     const currContact = this.template.querySelector('[data-id="currContact"]');
    //     const billToAdd = this.template.querySelector('[data-id="billToAdd"]');
    //     const shipToAdd = this.template.querySelector('[data-id="shipToAdd"]');

    //     let isCustomerError = this.checkvalidationLookup(customer);
    //     let isProfillingError = this.checkvalidationLookup(profilling);
    //     let isContactError = this.checkvalidationLookup(currContact);
    //     let isBillToAddError = this.checkvalidationLookup(billToAdd);
    //     let isShipToAddError = this.checkvalidationLookup(shipToAdd);

    //     // FIX: invert validation result
    //     return (
    //         !isCustomerError &&
    //         !isProfillingError &&
    //         !isContactError &&
    //         !isBillToAddError &&
    //         !isShipToAddError
    //     );
    // }

    validationCheck() {
    const customer = this.template.querySelector('[data-id="currCustomer"]');
    const profilling = this.template.querySelector('[data-id="currProfile"]');
    const currContact = this.template.querySelector('[data-id="currContact"]');
    const billToAdd = this.template.querySelector('[data-id="billToAdd"]');
    const shipToAdd = this.template.querySelector('[data-id="shipToAdd"]');

    const allValid = [
        this.checkValidationLookup(customer),
        this.checkValidationLookup(profilling),
        this.checkValidationLookup(currContact),
        this.checkValidationLookup(billToAdd),
        this.checkValidationLookup(shipToAdd)
    ];

    return allValid.every(isValid => isValid === true);
}


    // checkvalidationLookup(element) {
    //     if (!element) return false;

    //     // read selectedRecordId from child component public property or event
    //     const selectedRecordId = element.selectedRecordId;

    //     if (!selectedRecordId) {
    //         element.classList.add('hasError');
    //         return false;
    //     } else {
    //         element.classList.remove('hasError');
    //         return true;
    //     }
    // }
checkValidationLookup(element) {
    const selectedId = element?.selectedRecordId;

    if (!selectedId) {
        element.classList.add('hasError');
        return false;
    } else {
        element.classList.remove('hasError');
        return true;
    }
}


// Check quote line fields
    validateFields() {
        for (let item of this.listOfQuoteLine) {
            if (!item.qtLine.List_Price__c || !item.qtLine.Quantity__c) {
                this.errorMsg = 'Please enter all required price and quantity fields.';
                return false;
            }

            if (item.discountPercent === '' || item.discountPercent === undefined) {
                this.errorMsg = 'Please enter Discount fields that are marked.';
                return false;
            }
        }
        return true;
    }
}