import { LightningElement, api, track, wire } from 'lwc';

import delSlctRec from '@salesforce/apex/InternalStockTransfer.delSlctRec';


import LABEL_DELETE_CONFIRM from '@salesforce/label/c.Are_you_sure_you_want_to_delete';
import LABEL_CANCEL from '@salesforce/label/c.Cancel_ManageLeave';
import LABEL_DELETE from '@salesforce/label/c.EmployeeReviewV2_Delete';
import PLEASE_WAIT_LABEL from '@salesforce/label/c.Please_wait_while_loading_UserAvailabilities';
import Stock_Trans_Picking_Putaway from '@salesforce/label/c.Stock_Trans_Picking_Putaway';
import Stock_Trans_Source_Site from '@salesforce/label/c.Stock_Trans_Source_Site';
import Destination_Site from '@salesforce/label/c.Destination_Site';
import Cart from '@salesforce/label/c.Cart';


// const cmpBody = this.template.querySelector('[data-id="cmpbody"]');
// const stockTransScan = this.template.querySelector('[data-id="stocktransscan"]');


export default class stockTransferLWC extends LightningElement {
     @track showSpinner = false; // default false
    spinnerContent = PLEASE_WAIT_LABEL;
    @track showSpinnerItem = false; // default false

    @track showDeleteModal = false;
    @track deleting = false;
    @track showSpinnerItem = false;
    @track selectedIndex2Delete;
    @track cartItemInfo = [];
    @track allowNew = true;

    // Track site and cart state
    @track site = { Id: null, Name: '' };
    @track siteDest = { Id: null, Name: '' };
    @track cart = { Id: null, Name: '' };

    siteSelected = false;
    siteDestSelected = false;
    cartSelected = false;

    siteUrl;
    siteDestUrl;
    cartUrl;

    // UI logic to replace Aura's if/or for class names
    sourceSiteClass = 'cl6 scanMN';
    destSiteClass = 'cl6 scanMN';
    cartClass = 'cl6 scanMN';
    cartFilter = '';

    labelDeleteConfirmation = LABEL_DELETE_CONFIRM;
    labelCancel = LABEL_CANCEL;
    labelDelete = LABEL_DELETE;
      label = {
        Stock_Trans_Picking_Putaway,
        Stock_Trans_Source_Site,
        Destination_Site,
        Cart
    };



    get cartQuery() {
          console.log('cartQuery entered');
          
        return `AND (Site__c ='${this.site?.Id || ''}' OR Site__c = '${this.nosite}') AND Active__c=true`;
    }
    // Example method to toggle spinner
    startLoading() {
        this.showSpinner = true;
    }
    stopLoading() {
        this.showSpinner = false;
    }

     closeDeleteModal() {
        this.showDeleteModal = false;
        this.selectedIndex2Delete = '';
     }
    
      // Handlers for lookup selection/removal
   handleSourceSiteSelected(event) {
    this.site = { Id: event.detail.recordId, Name: event.detail.recordName };
    this.siteUrl = `/${event.detail.recordId}`;
    this.siteSelected = true;

    // Optionally, update cart filter for this site
    this.cartFilter = `Site__c = '${event.detail.recordId}'`;
}
  handleSourceSiteRemoved() {
    this.site = {};
    this.siteUrl = '';
    this.siteSelected = false;
    this.cartFilter = null; // Reset filter
}

    handleDestSiteSelected(event) {
        const { value, url } = event.detail;
        this.siteDest.Id = value;
        this.siteDestSelected = true;
        this.siteDestUrl = url;
    }
    handleDestSiteRemoved() {
        this.siteDest = { Id: null, Name: '' };
        this.siteDestSelected = false;
        this.siteDestUrl = null;
    }

    handleCartSelected(event) {
        const { value, url } = event.detail;
        this.cart.Id = value;
        this.cartSelected = true;
        this.cartUrl = url;
    }
    handleCartRemoved() {
        this.cart = { Id: null, Name: '' };
        this.cartSelected = false;
        this.cartUrl = null;
    }

    handleCancel() {
        // Equivalent of Aura's c.Cancel
        console.log('Cancel clicked');
    }

    async deleteSelected() {
        try {
            this.deleting = true;
            this.showSpinnerItem = true;

            const selectedIndex = this.selectedIndex2Delete;
            if (selectedIndex === undefined || selectedIndex === null) {
                this.deleting = false;
                this.showSpinnerItem = false;
                return;
            }

            const selectedRecord = this.cartItemInfo[selectedIndex];
            const selectedRecIds = [];

            if (selectedRecord?.cpi?.Id) {
                selectedRecIds.push(selectedRecord.cpi.Id);
            }

            // Remove from local list
            this.cartItemInfo.splice(selectedIndex, 1);
            this.cartItemInfo.forEach((item, idx) => item.index = idx);

            this.allowNew = true;
            this.selectedIndex2Delete = undefined;

            // Call Apex to delete from DB
            if (selectedRecIds.length > 0) {
                await delSlctRec({ slctRec: selectedRecIds.join(',') });
            }

            // Reset flags after delay (if needed)
            setTimeout(() => {
                this.deleting = false;
                this.showSpinnerItem = false;
            }, 1000);

            this.showDeleteModal = false;

        } catch (error) {
            console.error(error);
            this.deleting = false;
            this.showSpinnerItem = false;
        }
    }
    
}