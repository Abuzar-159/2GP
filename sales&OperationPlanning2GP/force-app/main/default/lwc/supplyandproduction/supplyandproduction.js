function formatDateLocal(date) {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
}


import { LightningElement, track, wire, api } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import chartJs from '@salesforce/resourceUrl/ChartJS';

//apex classes

//import getMonthlyDemandSupply from '@salesforce/apex/supplyPlanningController.getMonthlySupplyDemand';
import getSupplyDemandForecastWithHistory from '@salesforce/apex/supplyPlanningController.getSupplyDemandForecastWithHistory';
import getSpendOverTimeWithForecast from '@salesforce/apex/supplyPlanningController.getSpendOverTimeWithForecast';

import getSupplyDemandByCountry from '@salesforce/apex/supplyPlanningController.getSupplyDemandByCountry';
//import getSpendOverTime from '@salesforce/apex/supplyPlanningController.getSpendOverTime';
import getOnTimeDeliveryMapped from '@salesforce/apex/supplyPlanningController.getOnTimeDeliveryMapped';
import getMonthlyQualityData from '@salesforce/apex/supplyPlanningController.getMonthlyQualityData';
// import getInventoryData from '@salesforce/apex/supplyPlanningController.getInventoryData';
import getTop5SupplyAndDemand from '@salesforce/apex/supplyPlanningController.getTop5SupplyAndDemand';
import getTop5CountrySupplyDemand from '@salesforce/apex/supplyPlanningController.getTop5CountrySupplyDemand';
// import getInventoryByProductAndDate from '@salesforce/apex/supplyPlanningController.getInventoryByProductAndDate';
//import getSummedInventory from '@salesforce/apex/supplyPlanningController.getSummedInventory';
//import getTop5Inventory from '@salesforce/apex/supplyPlanningController.getTop5Inventory';
import getOrgFiscalStartMonth from '@salesforce/apex/supplyPlanningController.getOrgFiscalStartMonth';
import getDefaultTopVendor from '@salesforce/apex/supplyPlanningController.getDefaultTopVendor';
import getCurrencySymbol from '@salesforce/apex/supplyPlanningController.getCurrencySymbol';
import getDefaultWarehouseByStock from '@salesforce/apex/supplyPlanningController.getDefaultWarehouseByStock';
import getStockAlertData from '@salesforce/apex/supplyPlanningController.getStockAlertData';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
 


export default class SupplyPlanningSidebar extends  NavigationMixin(LightningElement) {
    @api organisationId;
    //stock alert 
    // Sorting for Safety Stock Table
sortBySafety = 'productName';
sortDirectionSafety = 'asc';

// Pagination for Safety Stock Table
pageSizeSafety = 10;
currentPageSafety = 1;
    @track isSafety = false;
    @api isSafetyTabOpen;
    @track safetyStockData = [];
    @track filteredSafetyStockData = [];
    @track selectedProductFilterForSafetyStock = '';
    @track selectedWarehouse = null;
    @track selectedWarehouseForSafetyStock = { Id: null, Name: null };
    @track isWarehouseSelectedForsafetyStock = false;
    @track selectedProduct={Id:null,Name:null};
    @track selectedLocation={id:null,Name:null};
    @track isLoading=false;
     charts = {};
      stockTableColumns = [
    { label: 'Product', fieldName: 'productName' },
    { label: 'Warehouse', fieldName: 'warehouse' },
    { label: 'Location', fieldName: 'location' },
    { label: 'Current Stock', fieldName: 'currentStock', type: 'number' },
    { label: 'Reorder Level', fieldName: 'reorderLevel', type: 'number' },
    { label: 'Safety Stock', fieldName: 'safetyStock', type: 'number' },
    {
  label: 'Status',
  fieldName: 'badgeLabel',
  cellAttributes: {
    class: { fieldName: 'badgeClass' }
  }
}
];
//end
    @track isSupplyOverview = true;
    @track isSupplierScorecard = false;
    @track isInventoryLevel = false;
    @track isProcurementPlanning = false;
    @track inventoryProduct = { Id: '', Name: '' }; // stores selected product {Id, Name}
    @track chartInstances = {};
    //@track productOptions = [];
    //@track supplyDemandData = [];
    @track countrySupplyDemandData;
    chartInstances = {};
    isChartJsInitialized = false;
    @track issuppydemandloaded = false;
    @track availableYears = [];
    @track selectedYear;
    onTimeDeliveryData = [];
    listqualitydata = [];
    @track selectedProductName = null;
    @track topFiveRows = [];   // merged Demand+Supply rows
    @track inventoryProduct = {}; // or however you're storing selected product
    @track countrySupplyDemandData = []; // populated from Apex
    @track selectedProductId;




    //supplier
    @track selectedYearSup = new Date().getFullYear();
    @track yearOptions = this.generateYearOptions();
    @track selectedVendorId;
    @track selectedVendorName;
    @track deliveryData = []; // Add this line to store the delivery data
    @track qualitydata = [];
    @track goodData = [];
    @track badData = [];
    @track labelsForQualityChart = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    @api vendorId;
    @api selectedYear;
    @track currencySymbol = '$'; // default fallback
    @track actualData;
    @track forecastData= [];
        @track hasForecastData = false; // Add this line
        

    //Inventory
    @track rawData = [];
    @track wipData = [];
    @track finishedData = [];
    @track fromDate;
    @track toDate;
    @track filterDate;
    @track productId;
    @track productName;
    @track inventoryData = [];
    @track inventoryLevelData = {};
    top5ChartPending = false;
    singleChartPending = false;
    isSingleProductView = false;

    @track showTable = false;
    @track error;
    @track summaryData;
    @track top5Data;
    @track chartRendered = false;
    chartJsInitialized = false;



    chart;          // Chart.js instance
    chartJsReady = false;
    hasRenderedCountryChart = false;

forecastAlgorithmOptions = [
    { label: 'Holt-Winters (Seasonal)', value: 'Holt-Winters' }
];


    get chartTitle() {
        return this.selectedProductId
            ? `${this.selectedProductName}  Monthly Supply vs Demand`
            : 'Top 5 Products   Supply vs Demand';
    }

    get isProductSelected() {
        return this.inventoryProduct && this.inventoryProduct.Id;
    }

    chartInstances = {
        spendChart: null,
        deliveryChart: null,
        qualityChart: null
    };

    navigateToReports() {
        // Opens Salesforce Reports Tab (Lightning Experience)
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Report',
                actionName: 'home'
            }
        });
    }
    connectedCallback() {
        
    if (this.hasRenderedCountryChart) return;
    this.siteFilter = "Company__c = '" + this.organisationId + "' AND Active__c = true";
    const canvas = this.template.querySelector('.breakdown-placeholder-chart');
    if (this.chartJsInitialized && this.isSupplierScorecard && !this.renderedOnce) {
        this.renderedOnce = true;
        console.log('fetch supplier before');
        this.fetchSupplierData();
        console.log('fetch after');
    } else {
        console.log('⏳ Waiting for canvas or data...');
    }

    loadScript(this, chartJs)
        .then(() => {
            console.log('✅ Chart.js loaded');
            this.chartJsReady = true;
            this.chartJsInitialized = true;

            // Get currency symbol
            getCurrencySymbol()
                .then(symbol => {
                    this.currencySymbol = symbol;
                    console.log(`💱 Currency Symbol: ${this.currencySymbol}`);
                })
                .catch(error => {
                    console.error('❌ Error fetching currency symbol:', error);
                    this.currencySymbol = '$'; // fallback
                });

            // ✅ Get fiscal start month and compute fromDate/toDate
            // ✅ Use existing method
            this.setFiscalDates()
                .then(() => {
                    console.log(`📅 Dates set: ${this.fromDate} → ${this.toDate}`);
                    this.loadAllChartData();
                })
                .catch(error => {
                    console.error('❌ Failed to set fiscal dates:', error);
                });

            // ✅ Only run vendor logic for supplier scorecard
            if (this.isSupplierScorecard) {
                console.log('📊 Fetching default vendor for Supplier Scorecard');
                getDefaultTopVendor({ organisationId: this.organisationId })
                    .then(vendor => {
                        if (vendor?.Id) {
                            this.selectedVendorId = vendor.Id;
                            this.selectedVendorName = vendor.Name;
                            console.log(`✅ Default vendor selected: ${vendor.Name}`);
                            this.fetchSupplierData();
                        } else {
                            console.warn('⚠️ No default vendor returned from Apex.');
                        }
                    })
                    .catch(error => {
                        console.error('❌ Error fetching default vendor:', error);
                    });
            }

            // ✅ Initialize supply forecast chart (can be safely done here)
            this.initializeSupplyForecastChart();

            // ❌ Do NOT call other data loading methods here (they will be called from loadAllChartData)
        })
        .catch(error => {
            console.error('❌ ChartJS load error:', error);
        });



   }
    handleCreatePO() {
        console.log('create po');
        
    this[NavigationMixin.Navigate]({
        type: 'standard__component',
        attributes: {
            componentName: 'CreatePurchaseOrder'
        }
        // state: {
        //     c__recordId: this.selectedProduct?.Id
        // }
    });
    }
    
    


handleCreateMO() {
    this[NavigationMixin.Navigate]({
        type: 'standard__component',
        attributes: {
            componentName: 'WorkCenterSchedule' 
        }
    });
}
handleStockTakeNav() {
    this[NavigationMixin.Navigate]({
        type: 'standard__component',
        attributes: {
            componentName: 'StockTake'  
        }
    });
}
    
 
   
handleCreateMO() {
    this[NavigationMixin.Navigate]({
        type: 'standard__component',
        attributes: {
            componentName: 'WorkCenterSchedule'
        }
    });
}

    loadAllChartData() {
    this.fetchCountrySupplyDemand(this.fromDate, this.toDate);
    this.loadTopFive(this.fromDate, this.toDate);
    this.loadTop5CountrySupplyDemand(this.fromDate, this.toDate);

    if (!this.selectedProductId) {
        this.loadTop5Data(this.fromDate, this.toDate);
        this.initializeTop5CountryChart(this.fromDate, this.toDate);
        this.loadTopFive(this.fromDate, this.toDate);
        this.loadTop5CountrySupplyDemand(this.fromDate, this.toDate);


        

    } else {
        this.fetchData(this.fromDate, this.toDate);
    }

        this.initializeSupplyForecastChart();
        this.initializeTop5CountryChart();
        this.resolveSupplyOverviewData();        // Monthly chart
        this.resolveCountrySupplyDemand();   // Country-wise chart
}



    // Tab CSS Classes
    get supplyOverviewTabClass() { return this.isSupplyOverview ? 'sub-tab-horizontal active' : 'sub-tab-horizontal'; }
    get supplierScorecardTabClass() { return this.isSupplierScorecard ? 'sub-tab-horizontal active' : 'sub-tab-horizontal'; }

    // New tab classes
    get inventoryLevelTabClass() { return this.isInventoryLevel ? 'sub-tab-horizontal active' : 'sub-tab-horizontal'; }
    get procurementPlanningTabClass() { return this.isProcurementPlanning ? 'sub-tab-horizontal active' : 'sub-tab-horizontal'; }



    
    resetTabs() {
        this.isSupplyOverview = false;
        this.isSupplierScorecard = false;
        this.isInventoryLevel = false;
        this.isProcurementPlanning = false;
        this.isSafety = false;
    }


    loadAvailableYears() {
        try {
            const currentYear = new Date().getFullYear();
            const numYearsToShow = 5;

            const years = [];
            for (let i = 0; i < numYearsToShow; i++) {
                years.push(currentYear - i);
            }

            this.availableYears = years;
            this.selectedYear = years[0];

            if (this.inventoryProduct?.Id && this.organisationId) {
                this.resolveSupplyOverviewData();
                this.resolveCountrySupplyDemand();
            }
        } catch (error) {
            console.error('❌ Error in loadAvailableYears():', error);
        }
    }

   handleSearchClick() {
    if (this.fromDate && this.toDate) {
        console.log(`🔍 Loading data from ${this.fromDate} to ${this.toDate}`);
        this.loadAllChartData(); // This method should handle all data/chart reloads
    } else {
        console.warn('⚠️ From or To Date is missing!');
    }
}



    // Tab Selection Methods
    selectSupplyOverview() {
        this.productId = null;
        this.productName = null;
        this.resetTabs();
        console.log('in selectSupplyOverview');

    
        this.isSupplyOverview = true;
        this.setFiscalDates();
        if (! this.inventoryProduct.Id) {
            console.log('calling load top 5');
            
            // ⬅️ If no product is selected, load both default charts
            this.loadTopFive(); // Top 5 Products
            this.loadTop5CountrySupplyDemand(); // Top 5 Countries
        }
        setTimeout(() => {
            this.initializeSupplyForecastChart();
             this.initializeBreakdownChart();
           this.initializeInventoryLevelChart();
        }, 100);

    }


    selectSupplierScorecard() {
        this.productId = null;
        this.productName = null;
        this.inventoryProduct.Id = null;
        this.inventoryProduct.Name = null;
        //this.selectedProductId = null;
        this.productId = null;
        this.resetTabs();
        this.isSupplierScorecard = true;

        const year = this.selectedYearSup || new Date().getFullYear();

        getDefaultTopVendor({ organisationId: this.organisationId, year: year })
            .then((vendor) => {
                if (vendor && vendor.Id) {
                    this.selectedVendorId = vendor.Id;
                    this.selectedVendorName = vendor.Name;
                    console.log(`✅ Default vendor selected: ${vendor.Name}`);
                    this.fetchSupplierData();
                } else {
                    console.warn('⚠️ No default vendor returned for Supplier Scorecard');
                }
            })
            .catch((error) => {
                console.error('❌ Error fetching default vendor on tab click:', error);
            });
    }


    selectInventoryLevel() {
         this.inventoryProduct.Id = null;
        this.inventoryProduct.Name = null;
        this.resetTabs();
        this.isInventoryLevel = true;
                this.setFiscalDates();

        if (!this.productId) {
            this.isTop5View = true;
            this.isSingleProductView = false;
            this.top5ChartPending = true;
            this.loadTop5Data(); // Fetch and render Top 5 products chart
        }
        setTimeout(() => this.initializeInventoryLevelChart(), 100);

    }




    // Reusable destroy function
    destroyChart(name) {
        if (this.chartInstances[name]) {
            this.chartInstances[name].destroy();
            this.chartInstances[name] = null;
        }
    }
    // Called when a product is selected from <c-custom-input-lookup-l-w-c>


    resolveSupplyOverviewData() {
        if (!this.inventoryProduct?.Id || !this.organisationId) {
            console.warn('Product or Organisation not selected.');
            return;
        }

        this.isSupplyDataLoading = true;

        //getMonthlyDemandSupply({
        getSupplyDemandForecastWithHistory({
            productId: this.inventoryProduct.Id,
            organisationId: this.organisationId,
            //selectedYear: this.selectedYear,
            fromDate: this.fromDate, // 'YYYY-MM-DD' from LWC
        toDate: this.toDate

        })
            .then(result => {
                console.log('📊 Supply Overview Data:', result);
                console.log('✅this is After removing the apex method❌');
                
              //  this.supplyDemandRaw = result;
                this.processMonthlyDataForChart(result); // ✅ replaces transformToChartData + render
                //this.issuppydemandloaded = true; 
            })
            .catch(error => {
                console.error('Error fetching Supply Overview data:', error);
                //this.showToast('Error', error.body?.message || 'Failed to fetch supply overview.', 'error');
            })
            .finally(() => {
                setTimeout(() => {
                    this.isSupplyDataLoading = false;

                }, 500);
            });
    }



    //for defaault 

    fetchCountrySupplyDemand() {
        getSupplyDemandByCountry({
            organisationId: this.organisationId,
            selectedYear: this.selectedYear,
            productId: this.inventoryProduct.Id,
           // productId: this.selectedProductId || null,
            fromDate: this.fromDate,
    toDate: this.toDate
        })
            .then(result => {
                this.countrySupplyDemandData = result;
                this.hasRenderedCountryChart = false; // allow chart to render after DOM update

                console.log('✅✅✅before calling renderCountryChart from fetchCountrySupplyDemand getSupplyDemandByCountry ');

                this.renderCountryChart();
            })
            .catch(error => {
                console.error('Error fetching country supply-demand:', error);
            });
    }

    //country forselected product
    resolveCountrySupplyDemand() {
        if (!this.inventoryProduct?.Id || !this.organisationId) {
            console.warn('Missing product or organisation.');
            return;
        }
        console.log('cal to apex by country');
        getSupplyDemandByCountry({
            productId: this.inventoryProduct.Id,
            organisationId: this.organisationId,
            selectedYear: this.selectedYear,
            fromDate: this.fromDate, // 'YYYY-MM-DD' from LWC
    toDate: this.toDate
            // productId: this.selectedProductId || null


        })
            .then(result => {
                console.log('🌍 Supply/Demand by Country:', result);
                this.countrySupplyDemandData = result;
                console.log("👍👍countrychart");

                this.renderCountryChart(); // use the real chart rendering here
            })
            .catch(error => {
                console.error('Error fetching country data:', error);
                //this.showToast('Error', error.body?.message || 'Failed to fetch country-level data.', 'error');
            });
        console.log("out of err");

    }






    handleINVProductSelected(event) {
        console.log('in inv selected');

        /* The custom lookup fires:
           • event.detail   = { Id, Name }   when a product is chosen
           • event.detail   = {} OR null     when the lookup is cleared          */
        const selId = event.detail && event.detail.Id ? event.detail.Id : null;
        const selName = event.detail && event.detail.Name ? event.detail.Name : null;

        /* ── keep your existing model updates ── */
        this.inventoryProduct.Id = selId;
        this.inventoryProduct.Name = selName;

        /* Refresh the year dropdown (your existing helper) */
        this.loadAvailableYears();

        /* ───────────────────────────── 1) No product selected → show Top 5 ──────────────────────────── */
        if (!selId) {

            this.selectedProductId = null;
            this.selectedProductName = null;

            // If a line chart was showing, destroy it
            this.destroyChart && this.destroyChart('lineChart');

         

            return;
        }

        /* ───────────────────────────── 2) Same product re‑selected → do nothing ─────────────────────── */
        if (this.selId === this.selectedProductId) {
            return;
        }

        /* ───────────────────────────── 3) New product selected → drill‑down chart ───────────────────── */
        this.selectedProductId = selId;
        this.selectedProductName = selName;

    
    }


    fetchSupplyDemandALL() {
        console.log('inside the fetch all');
        this.resolveSupplyOverviewData();
        console.log('resolve supply overview');
        //  if (this.issuppydemandloaded ) {
        //     console.log('callig resolve by country');
        this.resolveCountrySupplyDemand();
        //     console.log('aftr calling resolve');
        // }  
    }



    

    //top 5 supply demand

    /* ───────────────────────────────── Top‑5 overview ───────────────────────── */
    loadTopFive() {
        console.log('in load top 5');

        if (!this.chartJsReady) return;

        getTop5SupplyAndDemand({
            organisationId: this.organisationId,
            selectedYear: this.selectedYear,
            fromDate: this.fromDate, // 'YYYY-MM-DD' from LWC
    toDate: this.toDate
        })
            .then(rows => {
                this.topFiveRows = rows;

                // rows already carry rankingType
                console.log('rows =>', rows);

                console.log('before calling render top 5');
                this.processTopFiveChartData(rows);


                // ⬅️ DOM will be ready now
            })
            .catch(e => console.error('Apex error (Top‑5)', e));
    }


    processTopFiveChartData(data) {
        console.log('in processTopFiveChartData');

        const demandRows = data.filter(r => r.rankingType === 'Demand');
        const supplyRows = data.filter(r => r.rankingType === 'Supply');

        // Full product names
        const fullLabels = demandRows.map(r => r.productName);

        // Truncated for X-axis
        const labels = fullLabels.map(name =>
            name.length > 10 ? name.substring(0, 10) + '...' : name
        );

        const supplyByName = new Map(
            supplyRows.map(r => [r.productName, r.totalSupply])
        );

        const demandData = demandRows.map(r => r.totalDemand);
        const supplyData = fullLabels.map(name => supplyByName.get(name) || 0);

        this.initializeTopFiveChart(labels, supplyData, demandData, fullLabels);
    }


    initializeTopFiveChart(labels, supply, demand, fullLabels) {
        const canvas = this.template.querySelector('.main-chart');
        if (!canvas) {
            console.error('❌ Canvas for Top 5 chart not found in DOM');
            return;
        }

        const ctx = canvas.getContext('2d');
        this.destroyChart('topFiveChart');
        this.chartInstances.topFiveChart = new window.Chart(ctx, {
            type: 'bar',
            data: {
                labels: labels, // Truncated labels for x-axis
                datasets: [
                    {
                        label: 'Demand',
                        data: demand,
                        // backgroundColor: 'rgba(50, 144, 237, 0.7)'
                                                    backgroundColor: '#3290ED'

                        // borderColor: '#3290ED',
                        // borderWidth: 1
                    },
                    {
                        label: 'Supply',
                        data: supply,
                        // backgroundColor: 'rgba(157, 83, 242, 0.7)'
                                                    backgroundColor: '#9D53F2 '

                        // borderColor: '#9D53F2',
                        // borderWidth: 1
                    }
                ]
            },
            options: {
                responsive: true,
                interaction: {
                    mode: 'nearest',       // ✅ Picks the nearest data point along x-axis
                    axis: 'x',
                    intersect: false       // ✅ Works even when hovering on x-axis label
                },
                plugins: {
                    legend: { position: 'top' },
                    title: {
                        display: true,
                        text: 'Top 5 Products by Demand & Supply'
                    },
                    tooltip: {
                        mode: 'index',      // ✅ Show both demand/supply for the same product
                        intersect: false,
                        callbacks: {
                            title: (tooltipItems) => {
                                const index = tooltipItems[0].dataIndex;
                                return fullLabels[index]; // ✅ Show full label in tooltip
                            }
                        }
                    }
                },
                scales: {
                    x: {
                        ticks: {
                            maxRotation: 0,
                            minRotation: 0
                        },
                        title: {
                            display: true,
                            text: 'Product'
                        }
                    },
                    y: {
                        beginAtZero: true,
                        title: {
                            display: true,
                            text: 'Units'
                        }
                    }
                }
            }
        });

        console.log('✅ Top 5 Chart initialized with truncated X labels + full hover tooltips');
    }


    //for default getTop5CountrySupplyDemand

    loadTop5CountrySupplyDemand() {
        console.log('🌍 Loading top 5 country-level supply/demand');

        if (!this.chartJsReady) return;

        getTop5CountrySupplyDemand({
            organisationId: this.organisationId,
            selectedYear: this.selectedYear,
            fromDate: this.fromDate,
    toDate: this.toDate
        })
            .then(rows => {
                this.topCountryRows = rows;
                console.log('🌍 Country rows =>', rows);

                this.processTop5CountryChartData(rows);
            })
            .catch(e => {
                console.error('❌ Apex error (Top‑5 Country Supply/Demand)', e);
            });
    }

    processTop5CountryChartData(data) {
        const labels = data.map(r => r.country);
        const demandData = data.map(r => r.totalDemand);
        const supplyData = data.map(r => r.totalSupply);

        this.initializeTop5CountryChart(labels, supplyData, demandData);
    }

    initializeTop5CountryChart(labels, supply, demand) {
        const canvas = this.template.querySelector('.country-chart'); // Ensure correct selector
        if (!canvas) {
            console.error('❌ Canvas for Top 5 Country Chart not found');
            return;
        }

        const ctx = canvas.getContext('2d');
        this.destroyChart('topFiveCountryChart');
        this.chartInstances.topFiveCountryChart = new window.Chart(ctx, {
            type: 'bar',
            data: {
                labels: labels,
                datasets: [
                    {
                        label: 'Demand',
                        data: demand,
                        backgroundColor: '#3290ED',
                        borderColor: '#3290ED',
                        borderWidth: 1
                    },
                    {
                        label: 'Supply',
                        data: supply,
                       backgroundColor: '#9D53F2',
                        borderColor: '#9D53F2',
                        borderWidth: 1
                    }
                ]
            },
            options: {
                responsive: true,
                interaction: {
                    mode: 'nearest',
                    axis: 'x',
                    intersect: false // ✅ Enables tooltip on x-axis label and empty space
                },
                plugins: {
                    legend: { position: 'top' },
                    title: {
                        display: true,
                        text: 'Top 5 Countries by Demand & Supply'
                    },
                    tooltip: {
                        mode: 'index',
                        intersect: false // ✅ Tooltip appears even if not directly over a bar
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        title: {
                            display: true,
                            text: 'Units'
                        }
                    },
                    x: {
                        title: {
                            display: true,
                            text: 'Country'
                        }
                    }
                }
            }
        });


        console.log('✅ Top 5 Country Chart initialized');
    }



    //renders the supply and demand
    //from to date
    
    processMonthlyDataForChart(rawData) {
    console.log('🔍 Raw input to processMonthlyDataForChart:', rawData);

    const monthLabels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const supplyData = new Array(12).fill(0);
    const demandData = new Array(12).fill(0);
    const supplyForecast = new Array(12).fill(null);
    const demandForecast = new Array(12).fill(null);

    const currentMonthIndex = new Date().getMonth(); // 0-indexed
    console.log('📆 AZ Current Month Index:', currentMonthIndex);

    const unifiedData = [];

    // Convert historical
    if (rawData.historicalMonths && rawData.historicalMonths.length) {
        rawData.historicalMonths.forEach((monthStr, index) => {
            unifiedData.push({
                month: monthStr,
                totalSupply: rawData.historicalSupplyValues?.[index] ?? 0,
                totalDemand: rawData.historicalDemandValues?.[index] ?? 0
            });
        });
    }

    // Convert forecast
    if (rawData.forecastMonths && rawData.forecastMonths.length) {
        rawData.forecastMonths.forEach((monthStr, index) => {
            unifiedData.push({
                month: monthStr,
                forecastedSupply: rawData.forecastSupplyValues?.[index] ?? null,
                forecastedDemand: rawData.forecastDemandValues?.[index] ?? null
            });
        });
    }

    // ✅ Convert fromDate & toDate from component (YYYY-MM-DD) to Date objects
    const fromDate = new Date(this.fromDate + 'T00:00:00');
    const toDate = new Date(this.toDate + 'T23:59:59');

    // Fill chart arrays
    unifiedData.forEach(item => {
        const [monthName, yearStr] = item.month.split(' ');
        const monthIndex = monthLabels.indexOf(monthName);

        if (monthIndex === -1) {
            console.warn(`⚠️ Unknown month: ${item.month}`);
            return;
        }

        // 🔄 Construct full date for this month (first day of month)
        const monthDate = new Date(`${yearStr}-${(monthIndex + 1).toString().padStart(2, '0')}-01`);

        // 🔍 Check if the month falls within the date range
        if (monthDate < fromDate || monthDate > toDate) {
            console.log(`⏭️ Skipping ${item.month} as it's outside range ${this.fromDate} to ${this.toDate}`);
            return;
        }

        const index = monthIndex;

        console.log(`➡️ Processing ${item.month} -> index ${index}`);
        console.log(`   🟦 Actual Supply: ${item.totalSupply}, Actual Demand: ${item.totalDemand}`);
        console.log(`   🟨 Forecasted Supply: ${item.forecastedSupply}, Forecasted Demand: ${item.forecastedDemand}`);

        if (item.totalSupply != null || item.totalDemand != null) {
            supplyData[index] = item.totalSupply || 0;
            demandData[index] = item.totalDemand || 0;
        }

        if ((item.forecastedSupply != null || item.forecastedDemand != null) && index >= currentMonthIndex) {
            supplyForecast[index] = item.forecastedSupply || 0;
            demandForecast[index] = item.forecastedDemand || 0;
            console.log(`   ✅ Added forecast to month index ${index}`);
        }
    });

    console.log('✅ Final Supply Data:', supplyData);
    console.log('✅ Final Demand Data:', demandData);
    console.log('📈 Final Forecast Supply Data:', supplyForecast);
        console.log('📈 Final Forecast Demand Data:', demandForecast);
        // 🧠 Store forecasted supply/demand data for CSV export
this.supplyDemandForecastData = [];
const currentYear = new Date().getFullYear();

unifiedData.forEach(item => {
    const [monthName, yearStr] = item.month.split(' ');
    const forecastYear = parseInt(yearStr, 10);
    const monthIndex = monthLabels.indexOf(monthName);

    if ((item.forecastedSupply != null || item.forecastedDemand != null) && forecastYear === currentYear && monthIndex >= currentMonthIndex) {
        this.supplyDemandForecastData.push({
            month: `${monthName} ${forecastYear}`,
            forecastedSupply: item.forecastedSupply ?? 0,
            forecastedDemand: item.forecastedDemand ?? 0
        });
    }
});

this.hasSupplyDemandForecast = this.supplyDemandForecastData.length > 0;


    try {
        this.initializeSupplyForecastChart(monthLabels, supplyData, demandData, supplyForecast, demandForecast);
        console.log('✅ initializeSupplyForecastChart executed.');
    } catch (err) {
        console.error('❌ Error initializing chart:', err);
    }

    this.issuppydemandloaded = true;
    console.log('✅ Chart loaded flag set: issuppydemandloaded = true');
    }
    
    downloadSupplyDemandForecastAsCSV() {
    console.log('⬇️ Starting Supply/Demand Forecast CSV download...');
    if (!this.hasSupplyDemandForecast || !Array.isArray(this.supplyDemandForecastData)) {
        this.showToast('No Forecast', 'No forecasted supply/demand data to download.', 'warning');
        return;
    }

    const today = new Date();
    const currentMonthIndex = today.getMonth();
    const currentYear = today.getFullYear();

    let csv = 'Month,Forecasted Supply,Forecasted Demand\n';

    this.supplyDemandForecastData.forEach(entry => {
        if (!entry.month) return;

        const [monthStr, yearStr] = entry.month.split(' ');
        const forecastYear = parseInt(yearStr, 10);
        const forecastMonthIndex = new Date(`${monthStr} 1, ${forecastYear}`).getMonth();

        if (forecastYear === currentYear && forecastMonthIndex >= currentMonthIndex) {
            csv += `${entry.month},${entry.forecastedSupply},${entry.forecastedDemand}\n`;
        }
    });

    console.log('📄 Final Supply/Demand Forecast CSV:\n' + csv);

    const encodedUri = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv);
    const link = document.createElement('a');
    link.setAttribute('href', encodedUri);
    const fileName = this.customFileName?.trim() || 'SupplyDemandForecast';
    link.setAttribute('download', `${fileName}.csv`);
    document.body.appendChild(link);
    setTimeout(() => {
        link.click();
        document.body.removeChild(link);
        console.log('✅ Supply/Demand Forecast Download triggered');
    }, 50);
}


initializeSupplyForecastChart(labels, supply, demand, forecastedSupply, forecastedDemand) {
    const canvas = this.template.querySelector('.supply-forecast-chart');
    if (!canvas) return;

    const ctx = canvas.getContext('2d');
    this.destroyChart('supplyForecastChart');

    this.chartInstances.supplyForecastChart = new window.Chart(ctx, {
        type: 'line',
        data: {
            labels: labels,
            datasets: [
                {
                    label: 'Supply',
                    data: supply,
                    borderColor: '#9D53F2',
                    backgroundColor: 'rgba(157, 83, 242, 0.1)',
                    fill: false,
                    tension: 0.3,
                    borderWidth: 2
                },
                {
                    label: 'Demand',
                    data: demand,
                    borderColor: '#3290ED',
                    backgroundColor: 'rgba(50, 144, 237, 0.1)',
                    fill: false,
                    tension: 0.4,
                    borderWidth: 2
                },
                {
                    label: 'Forecasted Supply',
                    data: forecastedSupply,
                    borderDash: [5, 5],
                    borderColor: '#9D53F2',
                    backgroundColor: 'rgba(157, 83, 242, 0.05)',
                    fill: false,
                    tension: 0.4,
                    borderWidth: 2
                },
                {
                    label: 'Forecasted Demand',
                    data: forecastedDemand,
                    borderDash: [5, 5],
                    borderColor: '#3290ED',
                    backgroundColor: 'rgba(50, 144, 237, 0.05)',
                    fill: false,
                    tension: 0.4,
                    borderWidth: 2
                }
            ]
        },
        options: {
            responsive: true,
            interaction: {
                mode: 'nearest',
                axis: 'x',
                intersect: false
            },
            plugins: {
                legend: { position: 'top' },
                title: {
                    display: true,
                    text: 'Monthly Supply vs Demand (Actual + Forecast)'
                },
                tooltip: {
                    mode: 'index',
                    intersect: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    title: { display: true, text: 'Units' }
                },
                x: {
                    title: { display: true, text: 'Month' }
                }
            }
        }
    });
}


    //supplier score card

    loadChartJs() {
        if (this.chartJsInitialized) return;

        loadScript(this, chartJs)
            .then(() => {
                this.chartJsInitialized = true;
                console.log('ChartJS loaded');
            })
            .catch((error) => {
                console.error('Error loading ChartJS', error);
            });
    }

    generateYearOptions() {
        const currentYear = new Date().getFullYear();
        const years = [];
        for (let i = currentYear; i >= currentYear - 5; i--) {
            years.push({ label: i.toString(), value: i });
        }
        return years;
    }

    handleYearChangeSup(event) {
        this.selectedYearSup = parseInt(event.detail.value, 10);
        this.fetchSupplierData();
    }

    handleVendorSelect(event) {
        const vendor = event.detail;
       
        this.selectedVendorId = vendor.Id;
        this.selectedVendorName = vendor.Name;
        this.fetchSupplierData();
    }
    fetchSupplierData() {
        console.log("📥 In fetchSupplierData");

        const filtersMissing = !this.selectedVendorId || !this.selectedYearSup || !this.organisationId;

        // If filters are missing, render empty charts with axis only
        if (filtersMissing) {
            console.warn('⚠️ Missing filters: rendering empty chart');
            this.renderOnTimeDeliveryChart([]);
            this.renderSpendChart([]);
            this.renderQualityChart([]);

            return;
        }

        // ✅ All filters present → fetch real data
        // getSpendOverTime({
        getSpendOverTimeWithForecast({
            vendorId: this.selectedVendorId,
            organisationId: this.organisationId,
            year: this.selectedYearSup
        })
            .then((spendData) => {
                console.log('📊 Spend Over Time:', spendData);
                this.renderSpendChart(spendData);
            })
            .catch(error => {
                console.error('❌ Error fetching spend over time', error);
                this.renderSpendChart([]); // Fallback
            });

        getOnTimeDeliveryMapped({
            vendorId: this.selectedVendorId,
            organisationId: this.organisationId,
            year: this.selectedYearSup
        })
            .then((deliveryData) => {
                console.log('🚚 On-Time Delivery Data:', deliveryData);
                this.deliveryData = deliveryData;
                this.renderOnTimeDeliveryChart(this.deliveryData);
            })
            .catch((error) => {
                console.error('❌ Error fetching On-Time Delivery data:', error);
                this.renderOnTimeDeliveryChart([]); // Fallback
            });

        getMonthlyQualityData({
            vendorId: this.selectedVendorId,
            // vendorContactId: this.selectedVendorContactId,
            organisationId: this.organisationId,
            year: this.selectedYearSup
        })

            .then((qualitydata) => {
                console.log('🚚 Quality Data ab:', qualitydata);
                this.qualitydata = qualitydata;
                console.log("Before renderQualityChart");

                setTimeout(() => {
                    this.renderQualityChart(this.qualitydata);
                }, 0);
                console.log("After renderQualityChart");

            })
            .catch(error => {
                console.error(' ❌ Error fetching quality data', error);
            });

        
    }

    destroyChart(chartKey) {
        if (this.chartInstances[chartKey]) {
            this.chartInstances[chartKey].destroy();
            this.chartInstances[chartKey] = null;
        }
    }



    renderCountryChart() {

        console.log('in renderCountryChart');

        console.log("in render country xhart");

        const canvas = this.template.querySelector('.breakdown-placeholder-chart');
        if (!canvas) {
            console.log('✅ ');

            console.warn('❌ No canvas found for country chart');
            return;
        }

        const countries = this.countrySupplyDemandData.map(item => item.country);
        const demand = this.countrySupplyDemandData.map(item => item.totalDemand);
        const supply = this.countrySupplyDemandData.map(item => item.totalSupply);

        console.log("country", countries);
        console.log("demand", demand);
        console.log("supply", supply);

        // const canvas = this.template.querySelector('.breakdown-placeholder-chart');
        console.log('✅ Canvas element found:', canvas);

        if (!canvas) return;

        const ctx = canvas.getContext('2d');
        this.destroyChart('countryBreakdownChart'); // clear previous

        console.log('rendering bar chart');

        this.chartInstances.countryBreakdownChart = new Chart(ctx, {
            type: 'bar',
            data: {
                labels: countries,
                datasets: [
                    {
                        label: 'Demand',
                        data: demand,
                        backgroundColor: '#3290ED',
                        borderColor: '#3290ED',
                        borderWidth: 1, // reduced thickness

                    },
                    {
                        label: 'Supply',
                        data: supply,
                        backgroundColor: '#9D53F2',
                        borderColor: '#9D53F2',
                        borderWidth: 1 // reduced thickness
                    }
                ]
            },
            options: {
                responsive: true,
                 interaction: {
                    mode: 'nearest',
                    axis: 'x',
                    intersect: false // ✅ enables tooltip on x-axis label and empty space
                },

                plugins: {
                                        legend: { position: 'top' },

                    title: {
                        display: true,
                        text: 'Supply vs Demand by Country'
                    },
                     tooltip: {
                        mode: 'index',
                        intersect: false // ✅ show both supply & demand on label hover
                    }
                },

                scales: {
                    y: {
                        beginAtZero: true,
                        title: {
                            display: true,
                            text: 'Units'
                        }
                    }
                }
            }
        });
    }


renderSpendChart(data) {
    if (!Array.isArray(data) || data.length === 0) {
        this.showToast('No Data', 'No spend data to display.', 'warning');
        return;
    }

    const canvas = this.template.querySelector('.spend-over-time-chart');
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    this.destroyChart('spendChart');

    const fullMonthNames = {
        January: 'Jan',
        February: 'Feb',
        March: 'Mar',
        April: 'Apr',
        May: 'May',
        June: 'Jun',
        July: 'Jul',
        August: 'Aug',
        September: 'Sep',
        October: 'Oct',
        November: 'Nov',
        December: 'Dec'
    };

    const monthLabels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                         'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    const currentMonthIndex = new Date().getMonth();
    const currentYear = new Date().getFullYear();

    const actualMap = {};
    const forecastMap = {};
    const forecastForDownload = [];

    data.forEach(item => {
        const shortMonth = fullMonthNames[item.month];
        if (!shortMonth) return;

        if (item.isForecast) {
            forecastMap[shortMonth] = item.amount;

            // Only include forecasted months from current month onward for current year
            const itemMonthIndex = monthLabels.indexOf(shortMonth);
            if (itemMonthIndex > currentMonthIndex) {
                forecastForDownload.push({
                    month: `${shortMonth} ${currentYear}`,
                    forecast: item.amount
                });
            }
        } else {
            actualMap[shortMonth] = item.amount;
        }
    });

    const actualData = monthLabels.map(label =>
        actualMap[label] != null ? actualMap[label] : 0
    );

    const forecastData = monthLabels.map((label, idx) =>
        idx > currentMonthIndex ? forecastMap[label] ?? null : null
    );

    // Store for download method
    this.forecastData = forecastForDownload;
    this.hasForecastData = forecastForDownload.length > 0;

const currencySymbol = this.currencySymbol; // capture from org's currency

    this.chartInstances.spendChart = new window.Chart(ctx, {
        type: 'line',
        data: {
            labels: monthLabels,
            datasets: [
                {
                    label: `Spend (${this.currencySymbol})`,
                    data: actualData,
                    borderColor: '#9D53F2',
                    backgroundColor: 'rgba(157, 83, 242, 0.3)',
                    tension: 0.4,
                    fill: false,
                    borderWidth: 2
                },
                {
                    label: `Forecasted Spend (${this.currencySymbol})`,
                    data: forecastData,
                    borderColor: '#FFB300',
                    backgroundColor: 'rgba(255, 179, 0, 0.0)',
                    fill: false,
                    tension: 0.3,
                    borderWidth: 2,
                    borderDash: [5, 5],
                    pointRadius: 3
                }
            ]
        },
        options: {
            responsive: true,
            plugins: {
                legend: { position: 'top' },
                tooltip: { mode: 'index', intersect: false }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        callback: function(value) {
                        return `${currencySymbol}${value.toLocaleString()}`;
                        }
                    },
                    title: {
                        display: true,
                    text: `Spend (${currencySymbol})`
                    }
                },
                x: {
                    title: {
                        display: true,
                        text: 'Month'
                    }
                }
            }
        }
    });
}

downloadSpendForecastAsCSV() {
    console.log('⬇️ Starting Spend Forecast CSV download...');
    console.log('forecastData', this.forecastData);
    if (!this.hasForecastData || this.forecastData.length === 0) {
        console.log('hasForecastData==>/',this.hasForecastData);
        
        this.showToast('No Forecast', 'No forecast data available to download.', 'warning');
        return;
    }

    if (!Array.isArray(this.forecastData) || this.forecastData.length === 0) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'No Forecast Found',
                message: 'No forecasted spend data available to download.',
                variant: 'warning'
            })
        );
        return;
    }

    // Filter forecasted values starting from current month onward
    const today = new Date();
    const currentMonthIndex = today.getMonth(); //11/ 0-11
    const currentYear = today.getFullYear();

    let csv = 'Month,Forecasted Spend\n';

    this.forecastData.forEach(entry => {
        if (!entry.month || entry.forecast == null) return;

        const [monthStr, yearStr] = entry.month.split(' ');
        const forecastYear = parseInt(yearStr, 10);
        const forecastMonthIndex = new Date(`${monthStr} 1, ${forecastYear}`).getMonth();

        // Only include forecasted months from current month of current year onward
        if (
            forecastYear === currentYear &&
            forecastMonthIndex >= currentMonthIndex &&
            entry.forecast !== 0
        ) {
            csv += `${entry.month},${entry.forecast}\n`;
        }
    });

    console.log('📄 Final Spend Forecast CSV:\n' + csv);

    const encodedUri = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv);
    const link = document.createElement('a');
    link.setAttribute('href', encodedUri);

    const baseName = this.customFileName?.trim();
    const safeName = baseName
        ? `${baseName}_SpendForecast.csv`
        : 'SpendForecast.csv';

    link.setAttribute('download', safeName);
    document.body.appendChild(link);

    setTimeout(() => {
        link.click();
        document.body.removeChild(link);
        console.log('✅ Spend Forecast Download triggered');
    }, 50);
}



    renderOnTimeDeliveryChart(data) {
        const ctx = this.template.querySelector('.on-time-delivery-chart')?.getContext('2d');
        if (!ctx) {
            console.warn('ChartJS canvas context not found.');
            return;
        }

        this.destroyChart('onTimeDeliveryChart');

        const monthLabels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
            'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

        // Default 0-values if no data or filters not selected
        let onTimeData = new Array(12).fill(0);
        let lateData = new Array(12).fill(0);

        if (Array.isArray(data) && data.length > 0) {
            const deliveryMap = {};
            monthLabels.forEach(label => {
                deliveryMap[label] = { onTime: 0, late: 0 };
            });

            data.forEach(entry => {
                const rawMonth = entry.month; // e.g., "1/2025"
                if (!rawMonth.includes('/')) return;

                const [monthStr] = rawMonth.split('/');
                const monthIndex = parseInt(monthStr, 10) - 1;
                const monthLabel = monthLabels[monthIndex];

                if (monthLabel) {
                    deliveryMap[monthLabel].onTime += entry.onTime || 0;
                    deliveryMap[monthLabel].late += entry.late || 0;
                }
            });

            onTimeData = monthLabels.map(label => deliveryMap[label].onTime);
            lateData = monthLabels.map(label => deliveryMap[label].late);
        }

        // Render the chart with either real or empty data
        this.chartInstances.onTimeDeliveryChart = new window.Chart(ctx, {
            type: 'bar',
            data: {
                labels: monthLabels,
                datasets: [
                    {
                        label: 'On Time',
                        backgroundColor: '#9D53F2',
                        data: onTimeData,
                        stack: 'stack1'
                    },
                    {
                        label: 'Late',
                        backgroundColor: '#3290ED',
                        data: lateData,
                        stack: 'stack1'
                    }
                ]
            },
            options: {
                responsive: true,
                plugins: {
                    legend: { position: 'top' },
                    title: {
                        display: true,
                        text: 'On-Time Delivery Performance'
                    },
                    tooltip: {
                        mode: 'index',
                        intersect: false // ← show tooltip even when not directly over a bar
                    }
                },
                interaction: {
                    mode: 'nearest',
                    axis: 'x',
                    intersect: false // ← show tooltip even on the x-axis label
                },

                scales: {
                    x: {
                        stacked: true,
                        title: { display: true, text: 'Month' }
                    },
                    y: {
                        stacked: true,
                        beginAtZero: true,
                        title: { display: true, text: 'Deliveries' },
                        ticks: { precision: 0 }
                    }
                }
            }
        });
    }



    //Quality analysis chart

    renderQualityChart(data) {
        const ctx = this.template.querySelector('.quality-analysis-chart')?.getContext('2d');
        if (!ctx) {
            console.warn('⚠️ ChartJS canvas context not found for quality chart.');
            return;
        }

        this.destroyChart('qualityChart');

        const monthLabels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
            'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

        let goodData = [];
        let badData = [];

        for (let i = 1; i <= 12; i++) {
            const monthData = data[i] || { good: 0, bad: 0 };
            goodData.push(monthData.good);
            badData.push(monthData.bad);
        }

        this.chartInstances.qualityChart = new window.Chart(ctx, {
            type: 'bar',
            data: {
                labels: monthLabels,
                datasets: [
                    {
                        label: 'Good Quality',
                        backgroundColor: '#9D53F2',
                        data: goodData,
                        stack: 'stack1'
                    },
                    {
                        label: 'Bad Quality',
                        backgroundColor: '#3290ED',
                        data: badData,
                        stack: 'stack1'
                    }
                ]
            },
            options: {
                responsive: true,
                plugins: {
                    legend: { position: 'top' },
                    title: {
                        display: true,
                        text: 'Monthly Quality Performance'
                    },
                    tooltip: {
                        mode: 'index',         // Show all bars at the same x-axis index
                        intersect: false        // Show tooltip even if not directly over the bar
                    }
                },
                interaction: {
                    mode: 'nearest',          // Nearest point on the x-axis
                    axis: 'x',
                    intersect: false          // Allow tooltip on x-axis hover
                },
                scales: {
                    x: {
                        stacked: true,
                        title: {
                            display: true,
                            text: 'Month'
                        }
                    },
                    y: {
                        stacked: true,
                        beginAtZero: true,
                        title: {
                            display: true,
                            text: 'Line Items'
                        },
                        ticks: {
                            precision: 0
                        }
                    }
                }
            }
        });

        const summaryContainer = this.template.querySelector('.quality-summary');
if (summaryContainer) {
    let summaryHtml = `
        <table style="margin-top: 1rem; border-collapse: collapse; width: 100%;">
            <thead>
                <tr style="font-weight: bold; background-color: #f3f3f3;">
                    <td style="padding: 6px 10px;">📅 Month</td>
                    <td style="padding: 6px 10px; color: #36a2eb;">✅ Good Quality</td>
                    <td style="padding: 6px 10px; color: #ff6384;">❌ Bad Quality</td>
                </tr>
            </thead>
            <tbody>`;

    let hasData = false;

    for (let i = 0; i < 12; i++) {
        const good = goodData[i];
        const bad = badData[i];

        if (good === 0 && bad === 0) {
            continue; // ❌ Skip months with no data
        }

        hasData = true;

        summaryHtml += `
            <tr>
                <td style="padding: 6px 10px;">${monthLabels[i]}</td>
                <td style="padding: 6px 10px;">${good}</td>
                <td style="padding: 6px 10px;">${bad}</td>
            </tr>`;
    }

    summaryHtml += `
            </tbody>
        </table>`;

    summaryContainer.innerHTML = hasData ? summaryHtml : `<p style="margin-top:1rem;">📭 No quality data available for this year.</p>`;
}

    }

    //Inventory overview



    setFiscalDates(fromProductSelection = false) {
        return getOrgFiscalStartMonth()
            .then(startMonth => {
                console.log('Start month: ', startMonth);

                const today = new Date();
                const currentMonth = today.getMonth() + 1;

                // Fiscal year starts this year if today is >= start month, else previous year
                let fiscalYearStart;
                if (currentMonth >= startMonth) {
                    fiscalYearStart = today.getFullYear();
                    console.log('if part today.getFullYear', today.getFullYear);

                } else {
                    fiscalYearStart = today.getFullYear() - 1;
                    console.log('else part today.getFullYear', today.getFullYear);

                }
                console.log('fiscalYearStart = ', fiscalYearStart);
                console.log('startMonth = ', startMonth);
                const fromDate = new Date(fiscalYearStart, startMonth - 1, 1); // e.g., Jan 1
                const toDate = new Date(fiscalYearStart, startMonth - 1 + 12, 0);

                console.log(`📆 Fiscal Dates Set - From: ${fromDate}, To: ${toDate}`);

                // this.fromDate = fromDate.toISOString().split('T')[0];
                // this.toDate = toDate.toISOString().split('T')[0];


                this.fromDate = formatDateLocal(fromDate);
                this.toDate = formatDateLocal(toDate);

                console.log(`📆 Fiscal Dates Set - From: ${this.fromDate}, To: ${this.toDate}`);

                // Optionally fetch data immediately if triggered by product selection
                // if (fromProductSelection && this.productId) {
                //     return this.fetchData();
                // }

                return Promise.resolve();
            })
            .catch(error => {
                console.error('Error fetching fiscal start month:', error);
                return Promise.reject(error);
            });
    }

    handleProductSelection(event) {
        console.log('Lookup Event:', JSON.stringify(event.detail));
        this.productId = event.detail.Id;
        this.productName = event.detail.Name;

        // Optional: Clear existing chart
        if (this.chart) {
            this.chart.destroy();
            this.chart = null;
        }

        this.isSingleProductView = true;
        this.isTop5View = false;
        this.singleChartPending = true; // Optional: prepares canvas rendering

        // ⚠️ Call setFiscalDates and fetch data AFTER dates are set
        this.setFiscalDates(true).then(() => {
            this.fetchData(); // Now dates are ready
            // this.loadTop5Data();

        }).catch(error => {
            console.error('❌ Failed to set fiscal dates:', error);
        });

    }

    handleFromDateChange(event) {
        this.fromDate = event.target.value;
        console.log('From Date selected:', this.fromDate);
    }

    handleToDateChange(event) {
        this.toDate = event.target.value;
    }

    handleSearch() {
        console.log('🔍 handleSearch triggered');

        if (this.productId && this.fromDate && this.toDate) {
            console.log('📦 Fetching single product data:', this.productId, this.fromDate, this.toDate);

            this.fetchData(); // For selected product
        } else {
            console.log('🔄 Fallback to Top 5');

            this.loadTop5Data(); // Default fallback for top 5 products
        }
    }

    
    loadTop5Data() {
        getTop5Inventory()
            .then(result => {
                this.top5Data = result;
                this.inventoryLevelData = null;
                this.isTop5View = true;
                this.isSingleProductView = false;
                this.top5ChartPending = true; // will trigger in renderedCallback
            })
            .catch(error => {
                console.error('Error loading top 5 inventory:', error);
            });
    }

    fetchData() {
        console.log('📤 Calling getSummedInventory Apex method...');
        console.log('📤 Fetching for:', this.productId, 'From:', this.fromDate, 'To:', this.toDate);


        getSummedInventory({
            productId: this.productId,
            fromDate: this.fromDate,
            toDate: this.toDate
        })
            .then(result => {
                console.log('✅ Received inventory data:', result);

                this.inventoryLevelData = result || {};
                this.top5Data = null;
                this.isTop5View = false;
                this.isSingleProductView = true;
                this.singleChartPending = true; // will trigger in renderedCallback
                console.log('inventoryLevelData====>>> AZAZ', this.inventoryLevelData);

                this.renderInitial();

            })
            .catch(error => {
                console.error('Error fetching inventory:', error);
            });
    }
    renderedCallback() {
        this.renderInitial();
    }

    renderInitial() {
        console.log('in render call back');

        if (this.chartJsReady) {
            if (this.top5ChartPending && this.isTop5View) {
                const canvas = this.template.querySelector('canvas.barChartTop5');
                if (canvas) {
                    this.renderTop5Chart();
                    this.setFiscalDates();
                    this.top5ChartPending = false;
                }
            }

            if (this.singleChartPending && this.isSingleProductView) {
                console.log('🔍 Looking for single chart canvas...');

                const canvas = this.template.querySelector('canvas.barChartSingle');
                if (canvas) {
                    console.log('🎯 Canvas found, rendering chart...');

                    this.renderChartSingleProductInventoryLevel();
                    this.singleChartPending = false;
                } else {
                    console.warn('🕳️ Canvas not in DOM yet.');
                }
            }
        }
    }

    get rawExpected() {
        return this.inventoryLevelData?.totalExpectedRaw ?? 0;
    }
    get rawConsumed() {
        return this.inventoryLevelData?.totalConsumedRaw ?? 0;
    }
    get rawScrapped() {
        return this.inventoryLevelData?.totalScrappedRaw ?? 0;
    }
    get wipQuantity() {
        return this.inventoryLevelData?.totalWipQuantity ?? 0;
    }
    get wipScrapped() {
        return this.inventoryLevelData?.totalWipScrapped ?? 0;
    }
    get finishedRequested() {
        return this.inventoryLevelData?.totalFinishedRequested ?? 0;
    }
    get finishedInStock() {
        return this.inventoryLevelData?.totalFinishedInStock ?? 0;
    }
    get finishedScrapped() {
        return this.inventoryLevelData?.totalFinishedScrapped ?? 0;
    }

    renderChartSingleProductInventoryLevel() {
        console.log('before return renderChartSingleProductInventoryLevel', this.inventoryLevelData);
        console.log('before return this.chartJsReady', this.chartJsReady);

        if (!this.chartJsReady || !this.inventoryLevelData) return;
        console.log('inventoryLevelData===>>>', this.inventoryLevelData);

        // Wait until canvas is in DOM
        setTimeout(() => {
            const canvas = this.template.querySelector('canvas.barChartSingle');
            if (!canvas) {
                console.warn('⚠️ Single product canvas not found');
                return;
            }

            const ctx = canvas.getContext('2d');
            if (this.chart) {
                this.chart.destroy();
                this.chart = null;

            }

            this.chart = new window.Chart(ctx, {
                type: 'bar',
                data: {
                    labels: ['Raw', 'WIP', 'Finished'],
                    datasets: [
                        {
                            label: 'Expected',
                            data: [
                                this.inventoryLevelData.totalExpectedRaw,
                                this.inventoryLevelData.totalWipQuantity,
                                this.inventoryLevelData.totalFinishedRequested
                            ],
                            backgroundColor: '#0070d2'
                        },
                        {
                            label: 'Consumed / In Stock',
                            data: [
                                this.inventoryLevelData.totalConsumedRaw,
                                this.inventoryLevelData.totalWipScrapped,
                                this.inventoryLevelData.totalFinishedInStock
                            ],
                            backgroundColor: '#00c853'
                        },
                        {
                            label: 'Scrapped',
                            data: [
                                this.inventoryLevelData.totalScrappedRaw,
                                this.inventoryLevelData.totalWipScrapped,
                                this.inventoryLevelData.totalFinishedScrapped
                            ],
                            backgroundColor: '#d50000'
                        }
                    ]
                },
                options: {
                    responsive: true,
                    plugins: {
                        legend: { position: 'top' },
                        title: {
                            display: true,
                            text: this.productName
                                ? `Inventory Summary for ${this.productName}`
                                : 'Inventory Summary for Fiscal Year'
                        },
                        tooltip: {
                            mode: 'index',     // ✅ Show tooltip for all datasets at a label
                            intersect: false
                        }
                    }
                }
            });
        }, 0); // Defer until DOM is rendered
    }

    renderTop5Chart() {
        if (!this.chartJsReady || !this.top5Data || this.top5Data.length === 0) {
            console.warn('🚫 Top 5 data not available or Chart.js not ready');
            return;
        }

        console.log('📊 Top 5 data:', JSON.stringify(this.top5Data));

        // Wait until canvas is rendered in DOM
        setTimeout(() => {
            const canvas = this.template.querySelector('canvas.barChartTop5');
            if (!canvas) {
                console.warn('⚠️ Top 5 inventory canvas not found');
                return;
            }

            const ctx = canvas.getContext('2d');
            if (this.chart) this.chart.destroy();


            const labels = this.top5Data.map(item => item.productName);
            const raw = this.top5Data.map(item => item.totalExpectedRaw);
            const wip = this.top5Data.map(item => item.totalWipQuantity);
            const finished = this.top5Data.map(item => item.totalFinishedInStock);

            this.chart = new window.Chart(ctx, {
                type: 'bar',
                data: {
                    labels,
                    datasets: [
                        { label: 'Raw', backgroundColor: '#1f77b4', data: raw },
                        { label: 'WIP', backgroundColor: '#ff7f0e', data: wip },
                        { label: 'Finished', backgroundColor: '#2ca02c', data: finished }
                    ]
                },
                options: {
                    responsive: true,
                    plugins: {
                        legend: { position: 'top' },
                        title: {
                            display: true,
                            text: 'Top 5 Products Inventory Summary (Current Fiscal Year)'
                        },
                        tooltip: {
                            mode: 'index',
                            intersect: false
                        }
                    },
                    scales: {
                        x: { stacked: true },
                        y: { stacked: true }
                    }
                }
            });
        }, 0); // Wait for render cycle
    }
// safety stock stock alert tab 
 get safetyTabClass() {
        return this.isSafety ? 'sub-tab-horizontal active' : 'sub-tab-horizontal';
    }
    selectSafety() {
    console.log('in selectsafety');
    this.clearCharts();
    this.selectedProduct = { Id: null, Name: null };
    this.isSupplyOverview=false;
    this.isSupplierScorecard=false;
    this.resetTabs();
    this.isSafety = true;
    getDefaultWarehouseByStock({ organisationId: this.organisationId })
        .then(site => {
            if (site) {
                console.log('sucess');
                this.selectedWarehouseForSafetyStock.Id = site.Id;
                this.selectedWarehouseForSafetyStock.Name = site.Name;
                //console.log('warehouse default ->',this.selectedWarehouseForSafetyStock);
                this.isWarehouseSelectedForsafetyStock = true;
                this.locationFilter = "Company__c = '" + this.organisationId + "' AND Active__c = true AND Site__c = '" + this.selectedWarehouseForSafetyStock.Id + "'";
                this.fetchSafetyStockData();
                this.renderSafetyStockChart();
            } else {
                console.warn('No default warehouse found based on stock');
            }
        })
        .catch(error => {
            console.error('Error fetching default warehouse by stock:', error);
        });
    }
    renderSafetyStockChart() {
        console.log('in render');
    const canvas = this.template.querySelector('[data-id="safetyStockChart"]');

    if (this.charts.safety) {
        this.charts.safety.destroy();
        this.charts.safety = null;
    }

    if (!canvas) return;

    const ctx = canvas.getContext('2d');

    if (!this.filteredSafetyStockData.length) {
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        ctx.font = '16px Arial';
        ctx.fillStyle = '#666';
        ctx.fillText('No stock data to display.', 20, 40);
        return;
    }

    // Prepare labels and data
    const labels = this.filteredSafetyStockData.map(i => i.productName);
    const currentStock = this.filteredSafetyStockData.map(i => i.currentStock);
    const reorderLevel = this.filteredSafetyStockData.map(i => i.reorderLevel);
    const safetyStock = this.filteredSafetyStockData.map(i => i.safetyStock);

    const currentColors = this.filteredSafetyStockData.map(i =>
        i.badgeLabel === 'Critical' ? 'rgba(231, 76, 60, 0.7)' : // Red
        i.badgeLabel === 'Reorder' ? 'rgba(243, 156, 18, 0.7)' : // Yellow
        i.badgeLabel === 'Safe' ? 'rgba(46, 204, 113, 0.7)' :     // Green
        'rgba(149, 165, 166, 0.7)' // Gray (Not Configured)
    );

    // Chart config
    this.charts.safety = new window.Chart(ctx, {
        type: 'bar',
        data: {
            labels,
            datasets: [
                {
                    label: 'Current Stock',
                    data: currentStock,
                    backgroundColor: 'rgba(47, 239, 127, 0.7)'
                },
                {
                    label: 'Reorder Level',
                    data: reorderLevel,
                   backgroundColor: '#3290ED',
                        // borderColor: '#36A2EB',
                },
                {
                    label: 'Safety Stock',
                    data: safetyStock,
                   backgroundColor: 'rgba(229, 68, 103, 0.6)'
                        // borderColor: '#FF6384',
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            indexAxis: 'x', // ← Horizontal bar chart
            scales: {
                x: {
                    beginAtZero: true,
                    stacked: false
                },
                y: {
                    stacked: false,
                    ticks: {
                        autoSkip: false
                    }
                }
            },
            plugins: {
                title: {
                    display: true,
                    text: 'Stocks Need Attention',
                    font: { size: 16 }
                },
                   legend: { position: 'bottom' },
                        tooltip: {
                            mode: 'index',
                            intersect: false
                        }
            },
            barThickness: 20
        }
    });
}
fetchSafetyStockData() {
    if (!this.selectedWarehouseForSafetyStock) {
        this.showToast('Missing Input', 'Please select a warehouse.', 'warning');
        return;
    }

    this.isLoading = true;
    // call to getstockalertdata
    getStockAlertData({
        siteId: this.selectedWarehouseForSafetyStock.Id,
        location: this.selectedLocation?.Id || null,
        product: this.selectedProduct?.Id || null,
        OrgId: this.organisationId
    })
    .then(result => {
        console.log('⚠️ Raw result from Apex:', JSON.stringify(result));

        let critical = 0, reorder = 0, unconfigured = 0;
        console.log('its sucess');
        this.safetyStockData = result.map(item => {
            let badgeLabel = '';
            let badgeClass = 'slds-text-align_left custom-align-left';
            const cs = item.currentStock || 0;
            const ss = item.safetyStock || 0;
            const rl = item.reorderLevel || 0;

            if (ss === 0 && rl === 0) {
                badgeLabel = 'Not Configured';
                badgeClass += ' badge-gray';
                unconfigured++;
            } else if (cs < ss) {
                badgeLabel = 'Critical';
                badgeClass += ' badge-red';
                critical++;
            } else if (cs < rl) {
                badgeLabel = 'Reorder';
                badgeClass += ' badge-yellow';
                reorder++;
            } else {
                badgeLabel = 'Safe';
                badgeClass += ' badge-green';
            }

            return { ...item, badgeLabel, badgeClass };
        });
        console.log('1');
        // Store alert summary for UI display
        this.alertSummary = { critical, reorder, unconfigured };
        console.log('2');
        // Priority: Critical + Reorder first
        let criticalOrReorder = this.safetyStockData
            .filter(i => i.badgeLabel === 'Critical' || i.badgeLabel === 'Reorder');
        console.log('3');
        if (criticalOrReorder.length > 0) {
            this.filteredSafetyStockData = criticalOrReorder.slice(0, 20);  console.log('4');
        } else {
            // Fallback to safe/not configured
            console.log('5');
            this.filteredSafetyStockData = this.safetyStockData
                .filter(i => i.badgeLabel === 'Safe' || i.badgeLabel === 'Not Configured')
                .slice(0, 20);
            console.log('6');
            this.showToast(
                'No Critical Stock Alerts',
                'No products need reordering now. Displaying safe stock instead.',
                'info'
            );
        }
        console.log('call to render');
        this.renderSafetyStockChart();
    })
    .catch(error => {
        console.error('Fetch error:', error);
        this.showToast('Error', error.body?.message || 'Failed to fetch stock alerts.', 'error');
    })
    .finally(() => {
        this.isLoading = false;
    });
}

handleWarehouseSaveForSafetyStock(event) {
     this.selectedWarehouseForSafetyStock.Id = event.detail.Id;
     this.selectedWarehouseForSafetyStock.Name = event.detail.Name;
    console.log('Selected Warehouse for Safety Stock:', this.selectedWarehouseForSafetyStock.Name);
    this.isWarehouseSelectedForsafetyStock=true;
    this.locationFilter = "Company__c = '" + this.organisationId + "' AND Active__c = true AND Site__c = '" + this.selectedWarehouseForSafetyStock.Id + "'";
    this.fetchSafetyStockData();
    this.renderSafetyStockChart();
}
handleSiteRemovedForSafety(){
    this.selectedWarehouseForSafetyStock = {Id:null,Name:null};
    this.isWarehouseSelectedForsafetyStock = false;
    this.safetyStockData = [];
    this.filteredSafetyStockData = [];
    this.locationFilter=null;
}
handleLocationSelect(event) {
    this.selectedLocation={Id: event.detail.Id, Name: event.detail.Name};
    this.fetchSafetyStockData();
}
handleLocationRemove(){
    this.selectedLocation={Id:'',Name:''}
    this.fetchSafetyStockData();
}
handleSafetyStockProductSelected(event) {
    this.selectedProduct = { Id: event.detail.Id, Name: event.detail.Name };
    this.fetchSafetyStockData();
}

handleSafetyProductRemove(){
    this.selectedProduct = { Id:null,Name:null};
    this.fetchSafetyStockData();
}
prepareFilterOptions() {
    const warehouses = new Set();
    const locations = new Set();
    const products = new Set();

    this.safetyStockData.forEach(item => {
        warehouses.add(item.warehouse);
        locations.add(item.location);
        products.add(item.productName);
    });

    this.warehouseOptions = [...warehouses].map(val => ({ label: val, value: val }));
    this.locationOptions = [...locations].map(val => ({ label: val, value: val }));
    this.productOptions = [...products].map(val => ({ label: val, value: val }));
}
applyFiltersForSafetyStock() {
    this.filteredSafetyStockData = this.safetyStockData.filter(item => {
        return (!this.selectedWarehouseForSafetyStock.Id || item.warehouse === this.selectedWarehouseForSafetyStock.Id) &&
               (!this.selectedLocationForSafetyStock || item.location === this.selectedLocationForSafetyStock) &&
               (!this.selectedProductFilterForSafetyStock || item.productName === this.selectedProductFilterForSafetyStock);
    });
}
clearCharts() {
    for (const key in this.charts) {
        if (this.charts[key]) {
            this.charts[key].destroy();
            this.charts[key] = null;
        }
    }
}
showToast(title, message, variant) {
    this.dispatchEvent(
        new ShowToastEvent({
            title,
            message,
            variant
        })
    );
}
get totalPagesSafety() {
    return this.filteredSafetyStockData ? Math.ceil(this.filteredSafetyStockData.length / this.pageSizeSafety) : 1;
}

get isFirstPageSafety() {
    return this.currentPageSafety === 1;
}

get isLastPageSafety() {
    return this.currentPageSafety === this.totalPagesSafety;
}

get sortedSafetyData() {
    if (!this.filteredSafetyStockData) return [];
    return [...this.filteredSafetyStockData].sort((a, b) => {
        const aVal = a[this.sortBySafety] ? a[this.sortBySafety].toString().toLowerCase() : '';
        const bVal = b[this.sortBySafety] ? b[this.sortBySafety].toString().toLowerCase() : '';
        const multiplier = this.sortDirectionSafety === 'asc' ? 1 : -1;
        return aVal > bVal ? multiplier : aVal < bVal ? -multiplier : 0;
    });
}

get pagedSafetyData() {
    if (!this.sortedSafetyData || this.sortedSafetyData.length === 0) return [];
    const start = (this.currentPageSafety - 1) * this.pageSizeSafety;
    const end = start + this.pageSizeSafety;
    return this.sortedSafetyData.slice(start, end);
}
handleSortSafety(event) {
    this.sortBySafety = event.detail.fieldName;
    this.sortDirectionSafety = event.detail.sortDirection;
    this.currentPageSafety = 1;
}

handlePrevPageSafety() {
    if (this.currentPageSafety > 1) this.currentPageSafety--;
}

handleNextPageSafety() {
    if (this.currentPageSafety < this.totalPagesSafety) this.currentPageSafety++;
}
}