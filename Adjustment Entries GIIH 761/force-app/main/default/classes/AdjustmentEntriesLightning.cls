global with sharing class AdjustmentEntriesLightning {
    @AuraEnabled 
    public Transaction__c DefaultOrg                                                       { get; set; }
    @AuraEnabled 
    public Date endDate                                                                    { get; set; }
    @AuraEnabled 
    public String adjDate                                                                  { get; set; }
    @AuraEnabled 
    public date startDate                                                                  { get; set; }
    @AuraEnabled 
    public List<Transaction__c> adjustmentList                                             { get; set; }
    @AuraEnabled 
    public list<Finance_General_Ledger_Entry__c> FGLE2Insert                               { get; set; }
    @AuraEnabled 
    public Finance_General_Ledger_Entry__c  Debit_FGLE                                     { get; set; }
    @AuraEnabled 
    public Finance_General_Ledger_Entry__c Credit_FGLE                                     { get; set; }
    @AuraEnabled 
    public Finance_General_Ledger__c Gledger                                               { get; set; }
    @AuraEnabled 
    Public Map<Transaction__c,List<Finance_General_Ledger_Entry__c>> Transaction_FGLE_Map  { get; set; }
    @AuraEnabled 
    public Adjustment_Wrapper AdjwrapperList                                               { get; set; }
    @AuraEnabled 
    public Integer selectedIndex                                                           { get; set; }
    @AuraEnabled 
    public String rTypeCredit                                                              { get; set; }
    @AuraEnabled 
    public String rTypedebit                                                               { get; set; }
    @AuraEnabled 
    public Adjust_Wrapper   adjEntries                                                     { get; set; }
    @AuraEnabled 
    public List<Finance_General_Ledger_Entry__c>   editAdjustments                         { get; set; }
    @AuraEnabled 
    public Adjust_Wrapper   dummyadjEntries                                                { get; set; }
    @AuraEnabled 
    public String transName                                                                { get; set; }
    @AuraEnabled
    public Integer recSize                                                                 { get; set; }
    @AuraEnabled
    public  Transaction__c  editTrans                                                { get; set; }
    
    
    public AdjustmentEntriesLightning (){
    }
   
    @AuraEnabled
    public static AdjustmentEntriesLightning saveEditEntries(String selId, String ins){
        AdjustmentEntriesLightning instance = ( AdjustmentEntriesLightning )JSON.deserialize( ins, AdjustmentEntriesLightning.class );
        if(Schema.sObjectType.Transaction__c.isCreateable() && Schema.sObjectType.Transaction__c.isUpdateable() && Schema.sObjectType.Transaction__c.fields.Name.isCreateable() && Schema.sObjectType.Transaction__c.fields.Name.isUpdateable()){ 
            //upsert instance.editTrans;
            List<SObject> sObjects = new List<SObject>{instance.editTrans};
            List<Transaction__c> transToUpsert = (List<Transaction__c>)Security.stripInaccessible(AccessType.UPSERTABLE, sObjects).getRecords();
            upsert transToUpsert;
         }else{ }
        if(Schema.sObjectType.Finance_General_Ledger_Entry__c.isCreateable() && Schema.sObjectType.Finance_General_Ledger_Entry__c.isUpdateable() && Schema.sObjectType.Finance_General_Ledger_Entry__c.fields.Name.isCreateable() && Schema.sObjectType.Finance_General_Ledger_Entry__c.fields.Name.isUpdateable()){ upsert instance.editAdjustments; }else{ }
        return instance;
    }
    
    
    @AuraEnabled
    public static AdjustmentEntriesLightning getFGLES(String selId, String ins){
        AdjustmentEntriesLightning instance = ( AdjustmentEntriesLightning )JSON.deserialize( ins, AdjustmentEntriesLightning.class );
        instance.editAdjustments = [Select id,Entry_Description__c,Chart_of_Account__c,CustomerVendor__c,General_Ledger_Entry_Type__c,Company__c,Credit_Entry__c,Debit_Entry__c From Finance_General_Ledger_Entry__c where Transactions__c =: selId  WITH SECURITY_ENFORCED ];
        instance.editTrans = [Select id,Transaction_Summary__c,Amount__c, Transaction_Date__c from Transaction__c where id =:selId  WITH SECURITY_ENFORCED ];
        return instance;
    }
    
    @AuraEnabled
    public static AdjustmentEntriesLightning fetchDetails(String Offset, integer RecordLimit, String searchString){
        
        AdjustmentEntriesLightning instance = new AdjustmentEntriesLightning();
        instance.selectedIndex=0;
        instance.adjDate = System.Today().format();
        Integer FiscalYearStartMonth = [select FiscalYearStartMonth from Organization where id=:Userinfo.getOrganizationId() WITH SECURITY_ENFORCED ].FiscalYearStartMonth;
        instance.Transaction_FGLE_Map = new Map<Transaction__c,List<Finance_General_Ledger_Entry__c>>();
        instance.startDate = Date.newInstance((FiscalYearStartMonth==1)?System.today().Year():System.today().Year()-1,FiscalYearStartMonth,1);
        datetime FiscalYearSD = datetime.newInstanceGMT(instance.startDate,Time.newInstance(0, 0, 0, 0));
        Integer year = (FiscalYearStartMonth >2)?instance.startDate.year()+1:instance.startDate.year();
        instance.endDate = (Date.isLeapYear(year))?instance.startDate.adddays(365):instance.startDate.adddays(364);
        
        datetime FiscalYearED = datetime.newInstanceGMT(instance.endDate,Time.newInstance(23, 59, 59, 999));
        instance.rTypeCredit = Schema.SObjectType.Finance_General_Ledger_Entry__c.getRecordTypeInfosByDeveloperName().get('Credit_General_Ledger_Entry').getRecordTypeId();   
        instance.rTypeDebit =  Schema.SObjectType.Finance_General_Ledger_Entry__c.getRecordTypeInfosByDeveloperName().get('Debit_General_Ledger_Entry').getRecordTypeId();        
        instance.DefaultOrg = new Transaction__c();
        instance.transName = '';
        instance.adjustmentList = new List<Transaction__c>();
        instance.Debit_FGLE = instance.Credit_FGLE = new Finance_General_Ledger_Entry__c();
        instance.FGLE2Insert = new list<Finance_General_Ledger_Entry__c>();
        List<Employees__c> empForOrganisation = [ Select id,Company__c from Employees__c where Employee_User__c =: UserInfo.getUserId()  WITH SECURITY_ENFORCED  limit 1];
        if( empForOrganisation.size() > 0 )  instance.DefaultOrg.Company__c = empForOrganisation[0].Company__c;  
        
        instance.AdjwrapperList = new Adjustment_Wrapper((instance.DefaultOrg != null && instance.DefaultOrg.Company__c !=null)? instance.DefaultOrg.Company__c:null);
        instance.adjEntries = new Adjust_Wrapper((instance.DefaultOrg != null && instance.DefaultOrg.Company__c !=null)? instance.DefaultOrg.Company__c:null);
        instance.dummyadjEntries = new Adjust_Wrapper(( instance.DefaultOrg != null && instance.DefaultOrg.Company__c !=null )? instance.DefaultOrg.Company__c:null);
        List<Finance_General_Ledger__c> FinanceGeneralLedgers = [Select Id, Name, Accounting_Period_End_Date__c, Accounting_Period_Start_Date__c, Active__c, Description__c,CreatedDate,
                                                                 Company__c, Organisation_Business_Unit__c From Finance_General_Ledger__c
                                                                 Where Active__c = true And Company__c =:instance.DefaultOrg.Company__c AND
                                                                 Accounting_Period_Start_Date__c = :instance.startDate And Accounting_Period_End_Date__c = :instance.endDate WITH SECURITY_ENFORCED   limit 200];
        if(FinanceGeneralLedgers != null && FinanceGeneralLedgers.size()>0) instance.Gledger = FinanceGeneralLedgers[0];
        else instance.Gledger = new Finance_General_Ledger__c(Company__c=(instance.DefaultOrg != null && instance.DefaultOrg.Company__c !=null)? instance.DefaultOrg.Company__c:null,Start_Date__c= instance.startDate,End_Date__c = instance.endDate,Active__c=true);
       
        //code added by Arshad 23/01/23
        Date startDate = instance.startDate; 
        Date endDate   = instance.endDate;
        String org = (instance.DefaultOrg.Company__c != null) ? String.valueof(Instance.DefaultOrg.Company__c) : '';
        //
        
        Integer ikOffset = Integer.valueof(Offset);
        Integer ikRecordLimit = Integer.valueof(RecordLimit);
        String s= '%'+searchString+'%';
        String query = 'SELECT ' +String.escapeSingleQuotes(UtilClass.selectStarFromSObject('Transaction__c'))+' , Accounting_Period__r.Name '+' FROM  Transaction__c Where is_Adjustment__c = true and Amount__c > 0 '; // and CreatedDate =THIS_FISCAL_YEAR //changed by Arshad 23/01/23
        if(searchString!=null && searchString!='') query += ' AND Name Like :s ';
        //code added by Arshad 23/01/23
        if(String.isNotEmpty(org)) query += ' AND Company__c =:org ';
        if(startDate != null) query += ' AND Transaction_Date__c >=: startDate ';
        if(endDate != null) query += ' AND Transaction_Date__c <=: endDate ';
        //
        query += 'WITH SECURITY_ENFORCED order by Name  asc limit 2000 ';
        instance.adjustmentList = Database.query(query);
        instance.recSize = instance.adjustmentList.size();
        query=null;
        query = 'SELECT ' +String.escapeSingleQuotes(UtilClass.selectStarFromSObject('Transaction__c'))+' , Accounting_Period__r.Name '+' FROM  Transaction__c Where is_Adjustment__c = true and Amount__c > 0 '; // and CreatedDate =THIS_FISCAL_YEAR //changed by Arshad 23/01/23
        if(searchString!=null && searchString!='') query += ' AND Name Like :s ';
        //code added by Arshad 23/01/23
        if(String.isNotEmpty(org)) query += ' AND Company__c =:org ';
        if(startDate != null) query += ' AND Transaction_Date__c >=: startDate ';
        if(endDate != null) query += ' AND Transaction_Date__c <=: endDate ';
        //
        query += '  WITH SECURITY_ENFORCED order by Name limit :ikRecordLimit Offset :ikOffset ';
        instance.adjustmentList = Database.query(query);
        
        return instance;
    }
    
    @AuraEnabled 
    public static AdjustmentEntriesLightning getAdjTransactions(String Offset, integer RecordLimit, String searchString, String ins){
        
        AdjustmentEntriesLightning instance = ( AdjustmentEntriesLightning )JSON.deserialize( ins, AdjustmentEntriesLightning.class );
        Date startDate = instance.startDate; 
        Date endDate   = instance.endDate;
        String org = String.valueof(Instance.DefaultOrg.Company__c);
        Integer ikOffset = Integer.valueof(Offset);
        Integer ikRecordLimit = Integer.valueof(RecordLimit);
        String s= '%'+searchString+'%';
        String query = 'SELECT ' +String.escapeSingleQuotes(UtilClass.selectStarFromSObject('Transaction__c'))+' FROM  Transaction__c Where is_Adjustment__c = true and Amount__c > 0 '; // and CreatedDate =THIS_FISCAL_YEAR //changed by Arshad 23/01/23
        if(searchString!=null && searchString!='') query += ' AND Name Like :s '; 
        if(org != null && org != '') query += ' AND Company__c =:org ';
        if(startDate != null) query += ' AND Transaction_Date__c >=: startDate ';
        if(endDate != null) query += ' AND Transaction_Date__c <=: endDate ';
        query += ' WITH SECURITY_ENFORCED order by Name  asc limit 2000 ';
        instance.adjustmentList = Database.query(query);
        instance.recSize = instance.adjustmentList.size();
        query=null;
        query = 'SELECT ' +String.escapeSingleQuotes(UtilClass.selectStarFromSObject('Transaction__c'))+' , Accounting_Period__r.Name '+' FROM  Transaction__c Where is_Adjustment__c = true and Amount__c > 0 '; // and CreatedDate =THIS_FISCAL_YEAR //changed by Arshad 23/01/23
        if(searchString!=null && searchString!='') query += ' AND Name Like :s ';
        if(org != null && org != '') query += ' AND Company__c =:org ';
        if(startDate != null) query += ' AND Transaction_Date__c >=: startDate ';
        if(endDate != null) query += ' AND Transaction_Date__c <=: endDate ';
        query += '  WITH SECURITY_ENFORCED order by Name limit :ikRecordLimit Offset :ikOffset ';
        instance.adjustmentList = Database.query(query);
        
        return instance; 
    }
    
    @AuraEnabled
    public static AdjustmentEntriesLightning deleteAdjsTransaction(String Offset, String RecordLimit, String searchString, String selId, String ins ){
        AdjustmentEntriesLightning instance = ( AdjustmentEntriesLightning )JSON.deserialize( ins, AdjustmentEntriesLightning.class );
        if(selId != null){
        List<Transaction__c> deleteTransaction = [Select id from Transaction__c where id =:selId  WITH SECURITY_ENFORCED ];
            if(deleteTransaction.size() > 0 && Transaction__c.sObjectType.getDescribe().isDeletable()) delete deleteTransaction; else{ }
        }
        Integer ikOffset = Integer.valueof(Offset);
        Integer ikRecordLimit = Integer.valueof(RecordLimit);
        Date startDate = instance.startDate; 
        Date endDate   = instance.endDate;
        String org = String.valueof(Instance.DefaultOrg.Company__c);
        String s= '%'+searchString+'%';
        String query = 'SELECT ' +String.escapeSingleQuotes(UtilClass.selectStarFromSObject('Transaction__c'))+' , Accounting_Period__r.Name '+' FROM  Transaction__c Where is_Adjustment__c = true and CreatedDate =THIS_FISCAL_YEAR and Amount__c > 0 ';
        if(searchString!=null && searchString!='')query += ' AND Name Like :s ';
        if( org != null && org != '' )query += ' AND Company__c =:org ';
        if(startDate != null)query += ' AND Transaction_Date__c >=: startDate ';
        if(endDate != null)query += ' AND Transaction_Date__c <=: endDate ';
        query += 'WITH SECURITY_ENFORCED order by Name  asc limit 2000 ';
        instance.adjustmentList = Database.query(query);
        instance.recSize        =  instance.adjustmentList.size();
        query=null;
        query = 'SELECT ' +String.escapeSingleQuotes(UtilClass.selectStarFromSObject('Transaction__c'))+' , Accounting_Period__r.Name '+' FROM  Transaction__c Where is_Adjustment__c = true and CreatedDate =THIS_FISCAL_YEAR and Amount__c > 0 ';
        if(searchString!=null && searchString!='')query += ' AND Name Like :s ';
        if( org != null && org != '' )query += ' AND Company__c =:org ';
        if(startDate != null)query += ' AND Transaction_Date__c >=: startDate ';
        if(endDate != null)query += ' AND Transaction_Date__c <=: endDate ';
        query += '  WITH SECURITY_ENFORCED order by Name limit :ikRecordLimit Offset :ikOffset ';
        instance.adjustmentList = Database.query(query);
        return instance;
    }
    
    @AuraEnabled
    public static AdjustmentEntriesLightning addCreditEntries(String ins) {
       AdjustmentEntriesLightning instance = ( AdjustmentEntriesLightning )JSON.deserialize( ins, AdjustmentEntriesLightning.class );
       if(instance.adjEntries != null)
          if(instance.adjEntries.FGLEs!=null)
           instance.adjEntries.FGLEs.add(new Entries(instance.adjEntries.FGLEs.size(),(instance.DefaultOrg != null && instance.DefaultOrg.Company__c !=null)? instance.DefaultOrg.Company__c:null,'Credit' ));
       return instance;
    }
    
    @AuraEnabled
    public static AdjustmentEntriesLightning addDebitEntries(String ins) {
        AdjustmentEntriesLightning instance = ( AdjustmentEntriesLightning )JSON.deserialize(ins, AdjustmentEntriesLightning.class );
        if(instance.adjEntries != null)
            if(instance.adjEntries.FGLEs!=null)
             instance.adjEntries.FGLEs.add(new Entries(instance.adjEntries.FGLEs.size(),(instance.DefaultOrg != null && instance.DefaultOrg.Company__c !=null)? instance.DefaultOrg.Company__c:null,'Debit' ));
        return instance;
    }
   
    @AuraEnabled
    public static AdjustmentEntriesLightning saveandNew(String Offset, integer RecordLimit, String searchString, String ins) {
        AdjustmentEntriesLightning instance = ( AdjustmentEntriesLightning )JSON.deserialize( ins, AdjustmentEntriesLightning.class );			instance = saveandClose(Offset,  RecordLimit,  searchString,  ins);			instance.adjEntries = new Adjust_Wrapper((instance.DefaultOrg != null && instance.DefaultOrg.Company__c !=null)? instance.DefaultOrg.Company__c:null);				Integer ikOffset = Integer.valueof(Offset);			Integer ikRecordLimit = Integer.valueof(RecordLimit);			Date startDate = instance.startDate; 			Date endDate   = instance.endDate;			String s= '%'+searchString+'%';			String org = String.valueof(Instance.DefaultOrg.Company__c);			String query = 'SELECT ' +String.escapeSingleQuotes(UtilClass.selectStarFromSObject('Transaction__c'))+' , Accounting_Period__r.Name '+' FROM  Transaction__c Where is_Adjustment__c = true and CreatedDate =THIS_FISCAL_YEAR and Amount__c > 0 ';			if(searchString!=null && searchString!='')query += ' AND Name Like :s ';			if( org != null && org != '' )query += ' AND Company__c =:org ';		if(startDate != null)query += ' AND Transaction_Date__c >=: startDate ';		if(endDate != null)query += ' AND Transaction_Date__c <=: endDate ';			query += 'WITH SECURITY_ENFORCED order by Name  asc limit 2000 ';			instance.adjustmentList = Database.query(query);			instance.recSize        =  instance.adjustmentList.size();			query=null;			query = 'SELECT ' +String.escapeSingleQuotes(UtilClass.selectStarFromSObject('Transaction__c'))+' , Accounting_Period__r.Name '+' FROM  Transaction__c Where is_Adjustment__c = true and CreatedDate =THIS_FISCAL_YEAR and Amount__c > 0 ';				if(searchString!=null && searchString!='')query += ' AND Name Like :s ';			if( org != null && org != '' )query += ' AND Company__c =:org ';			if(startDate != null)query += ' AND Transaction_Date__c >=: startDate ';			if(endDate != null)query += ' AND Transaction_Date__c <=: endDate ';			query += '  WITH SECURITY_ENFORCED order by Name limit :ikRecordLimit Offset :ikOffset ';			instance.adjustmentList = Database.query(query);			instance.dummyadjEntries = new Adjust_Wrapper(( instance.DefaultOrg != null && instance.DefaultOrg.Company__c !=null )? instance.DefaultOrg.Company__c:null);				return instance;
    }
     
    @AuraEnabled
    public static AdjustmentEntriesLightning saveandClose(String Offset, integer RecordLimit, String searchString, String ins) {
        AdjustmentEntriesLightning instance = ( AdjustmentEntriesLightning ) JSON.deserialize( ins, AdjustmentEntriesLightning.Class);			Map<String, Decimal> accountCreditToUpdate = new Map<String, Decimal>();			Map<String, Decimal> accountDebitToUpdate = new Map<String, Decimal>();				Set<String> accountIds = new Set<String>();			Map<String, String> checkCredit = new Map<String, String>();			Map<String, String> checkDebit = new Map<String, String>();			List<Accounting_Period__c> ap = new List<Accounting_Period__c>();
        try{
            String getAPName; 			Datetime CurrentDateTime=system.now();		if(CurrentDateTime.month()<10){ getAPName=String.valueOf(CurrentDateTime.year())+'-0'+String.valueOf(CurrentDateTime.month()); }
            else{
                getAPName = String.valueOf(CurrentDateTime.year())+'-'+String.valueOf(CurrentDateTime.month());
            }
            ap = [Select id from Accounting_Period__c where Company__c=:instance.DefaultOrg.Company__c and Name=:getAPName and Status__c='Open' WITH SECURITY_ENFORCED  ]; }catch(Exception e){ }
        
        //Setting the total amount for the transaction
        if(instance.adjEntries != null){
            try{			if(instance.adjEntries.FGLEs!=null){			instance.adjEntries.trans.Amount__c=0.00;			for(Integer i=0;i<instance.adjEntries.FGLEs.size();i++){			if(instance.adjEntries.FGLEs[i].GEntries.Credit_Entry__c != NULL) if(Schema.sObjectType.Transaction__c.fields.Amount__c.isCreateable() && Schema.sObjectType.Transaction__c.fields.Amount__c.isUpdateable()) instance.adjEntries.trans.Amount__c  += instance.adjEntries.FGLEs[i].GEntries.Credit_Entry__c;
                    }
                }
            }catch(Exception e){ }
        }
        // Ending of Setting the total amount for the transaction 
        if(Schema.sObjectType.Finance_General_Ledger__c.fields.Company__c.isCreateable() && Schema.sObjectType.Finance_General_Ledger__c.fields.Company__c.isUpdateable()) instance.Gledger.Company__c = instance.DefaultOrg.Company__c;  			if(instance.adjEntries.trans.Company__c == null) if(Schema.sObjectType.Transaction__c.fields.Company__c.isCreateable() && Schema.sObjectType.Transaction__c.fields.Company__c.isUpdateable())instance.adjEntries.trans.Company__c =  instance.DefaultOrg.Company__c;   			List<Finance_General_Ledger__c> ledger = [select id from Finance_General_Ledger__c where Company__c=:instance.DefaultOrg.Company__c WITH SECURITY_ENFORCED ];    			if(instance.Gledger.id == null && ledger.size()==0 && instance.Gledger.Company__c != null && Schema.sObjectType.Finance_General_Ledger__c.isCreateable() && Schema.sObjectType.Finance_General_Ledger__c.isUpdateable()){ upsert instance.Gledger;} else{/*not allowed to upsert*/}
        if(instance.adjEntries != null && instance.adjEntries.trans != null && instance.adjEntries.trans.Company__c !=null){
           if(Schema.sObjectType.Transaction__c.fields.Transaction_Date__c.isCreateable() && Schema.sObjectType.Transaction__c.fields.Transaction_Date__c.isUpdateable()) instance.adjEntries.trans.Transaction_Date__c = Date.parse(instance.adjDate);
            if(Schema.sObjectType.Transaction__c.isCreateable() && Schema.sObjectType.Transaction__c.isUpdateable()) upsert instance.adjEntries.trans; else{ }
            if(instance.adjEntries.trans.id != null){
                instance.transName = [Select id,Name,Company__c,Transaction_Summary__c,Amount__c,is_Adjustment__c,Transaction_Status__c,Transaction_date__c from Transaction__c where id =:instance.adjEntries.trans.id  WITH SECURITY_ENFORCED limit 2000][0].Name;
            }
        }
        if(instance.adjEntries.FGLEs.size()>0){
            for(Entries entry : instance.adjEntries.FGLEs){
                accountIds.add(entry.GEntries.CustomerVendor__c);
                if( entry.GEntries.General_Ledger_Entry_Type__c == 'Credit' && entry.GEntries.CustomerVendor__c != null ){
                    checkCredit.put(entry.GEntries.CustomerVendor__c, 'Credit'); 
                    if(accountCreditToUpdate.get(entry.GEntries.CustomerVendor__c) == null){
                        accountCreditToUpdate.put(entry.GEntries.CustomerVendor__c, entry.GEntries.Credit_Entry__c); }else{ accountCreditToUpdate.put(entry.GEntries.CustomerVendor__c, accountCreditToUpdate.get(entry.GEntries.CustomerVendor__c) + entry.GEntries.Credit_Entry__c); }
                }else{
                     checkDebit.put(entry.GEntries.CustomerVendor__c, 'Debit');			if(accountDebitToUpdate.get(entry.GEntries.CustomerVendor__c) == null){			accountDebitToUpdate.put(entry.GEntries.CustomerVendor__c, entry.GEntries.Debit_Entry__c); }else{ accountDebitToUpdate.put(entry.GEntries.CustomerVendor__c, accountDebitToUpdate.get(entry.GEntries.CustomerVendor__c) + entry.GEntries.Debit_Entry__c); }
                }
                entry.GEntries.Entry_Description__c=instance.adjEntries.trans.Transaction_Summary__c;			entry.GEntries.Transactions__c = instance.adjEntries.trans.id;				if(ledger.size()==0)entry.GEntries.Finance_general_ledger__c = instance.Gledger.id;			else entry.GEntries.Finance_general_ledger__c = ledger[0].id;				if(entry.GEntries.General_Ledger_Entry_Type__c == 'Credit')entry.GEntries.RecordTypeId = instance.rTypeCredit;			if(entry.GEntries.General_Ledger_Entry_Type__c == 'Debit')entry.GEntries.RecordTypeId = instance.rTypeDebit;			entry.GEntries.Company__c = instance.DefaultOrg.Company__c;			entry.GEntries.General_Ledger_Entry_DateTime__c = Datetime.newInstance(Date.parse(instance.adjDate),DateTime.now().Time());				if(ap.size()>0)entry.GEntries.Accounting_Period__c = ap[0].id;			instance.FGLE2Insert.add(entry.GEntries);
               }
        }
        
        List<Account> accounToUpdate = [Select id,Debit_Note_Balance__c,Credit_Balance__c from Account where id IN : accountIds  WITH SECURITY_ENFORCED  limit 2000];
        for(Account a : accounToUpdate){
            if(checkCredit.get(a.Id) == 'Credit'){
                 if(accountCreditToUpdate.get(a.Id) != null) if(Schema.sObjectType.Account.fields.Credit_Balance__c.isCreateable() && Schema.sObjectType.Account.fields.Credit_Balance__c.isUpdateable())a.Credit_Balance__c += accountCreditToUpdate.get(a.Id);
                }
            if(checkDebit.get(a.Id) == 'Debit'){ if(accountDebitToUpdate.get(a.Id) != null) if(Schema.sObjectType.Account.fields.Debit_Note_Balance__c.isCreateable() && Schema.sObjectType.Account.fields.Debit_Note_Balance__c.isUpdateable())a.Debit_Note_Balance__c += accountDebitToUpdate.get(a.Id); }
        }
        if(accounToUpdate.size() > 0 && Schema.sObjectType.Account.isCreateable() && Schema.sObjectType.Account.isUpdateable()){upsert accounToUpdate;}else{/*upsert not allowed*/}
        if(instance.FGLE2Insert.size()>0 && instance.DefaultOrg.Company__c != null){
            if(Schema.sObjectType.Finance_General_Ledger_Entry__c.isCreateable() && Schema.sObjectType.Finance_General_Ledger_Entry__c.isUpdateable()) upsert instance.FGLE2Insert;
        }
        Integer ikOffset = Integer.valueof(Offset);			Integer ikRecordLimit = Integer.valueof(RecordLimit);			Date startDate = instance.startDate; 			Date endDate   = instance.endDate;			String s= '%'+searchString+'%';			String org = String.valueof(Instance.DefaultOrg.Company__c);			String query = 'SELECT ' +String.escapeSingleQuotes(UtilClass.selectStarFromSObject('Transaction__c'))+' , Accounting_Period__r.Name '+' FROM  Transaction__c Where is_Adjustment__c = true and CreatedDate =THIS_FISCAL_YEAR and Amount__c > 0 ';			if(searchString!=null && searchString!='')query += ' AND Name Like :s ';			if( org != null && org != '' )query += ' AND Company__c =:org ';			if(startDate != null)query += ' AND Transaction_Date__c >=: startDate ';			if(endDate != null)query += ' AND Transaction_Date__c <=: endDate ';				query += 'WITH SECURITY_ENFORCED order by Name  asc limit 2000 ';			instance.adjustmentList = Database.query(query);			instance.recSize        =  instance.adjustmentList.size();			query=null;			query = 'SELECT ' +String.escapeSingleQuotes(UtilClass.selectStarFromSObject('Transaction__c'))+' , Accounting_Period__r.Name '+' FROM  Transaction__c Where is_Adjustment__c = true and CreatedDate =THIS_FISCAL_YEAR and Amount__c > 0 ';			if(searchString!=null && searchString!='')query += ' AND Name Like :s ';			if( org != null && org != '' )query += ' AND Company__c =:org ';			if(startDate != null)query += ' AND Transaction_Date__c >=: startDate ';			if(endDate != null)query += ' AND Transaction_Date__c <=: endDate ';			query += '  WITH SECURITY_ENFORCED order by Name limit :ikRecordLimit Offset :ikOffset ';			instance.adjustmentList = Database.query(query);			instance.adjEntries = new Adjust_Wrapper(( instance.DefaultOrg != null && instance.DefaultOrg.Company__c !=null )? instance.DefaultOrg.Company__c:null);			instance.dummyadjEntries = new Adjust_Wrapper(( instance.DefaultOrg != null && instance.DefaultOrg.Company__c !=null )? instance.DefaultOrg.Company__c:null);			return instance;
    }
    
    
    @AuraEnabled
    public static multiCurrencyWrap getCurrencies(){
        multiCurrencyWrap mc = new multiCurrencyWrap();
        List<selectOptions> options = new List<selectOptions>();
        boolean IsmultiCurrencyEnabled = Schema.getGlobalDescribe().containsKey('CurrencyType');
        mc.isMulticurrency = IsmultiCurrencyEnabled;
        if(IsmultiCurrencyEnabled){ List <sObject> currencies = Database.Query('SELECT IsoCode FROM CurrencyType WITH SECURITY_ENFORCED '); for(sObject a : currencies){ options.add(new SelectOptions(String.valueof(a.get('IsoCode')),String.valueof(a.get('IsoCode')))); } mc.currencyList = options; }
        return mc;
    }
    
    public class multiCurrencyWrap{
        @AuraEnabled
        public Boolean isMulticurrency {get;set;}
        @AuraEnabled
        public List<selectOptions> currencyList {get;set;}
        public multiCurrencyWrap(){
            isMulticurrency = false;
            currencyList = new List<selectOptions>();
        }
    }
    
    public class selectOptions {
        @AuraEnabled public String label     { get; set; }
        @AuraEnabled public String value     { get; set; }
        @AuraEnabled public Boolean selected { get; set; }
        public selectOptions(String lab, string val) {
            label = lab; value = val; 
        }
        public selectOptions(String lab, string val, Boolean sel) {
            label = lab; value = val; selected = sel;
        }
    }
    
    @AuraEnabled
    public static String setCOA(integer count, String selID, string ins){
        AdjustmentEntriesLightning instance = ( AdjustmentEntriesLightning )JSON.deserialize( ins, AdjustmentEntriesLightning.class );
        Account accounts = [ Select id, Customer_Account__c from Account where id  =: selID  WITH SECURITY_ENFORCED  limit 1];
        //if(accounts.Customer_Account__c != null)instance.adjEntries.FGLEs[count].GEntries.Chart_of_Account__c = accounts.Customer_Account__c;
        //return instance;
        if(accounts.Customer_Account__c != null) return String.valueOf(accounts.Customer_Account__c);
        return null;
    }
    @AuraEnabled
    public static AdjustmentEntriesLightning setEditCOA(integer count, String selID, string ins){
        AdjustmentEntriesLightning instance = ( AdjustmentEntriesLightning )JSON.deserialize( ins, AdjustmentEntriesLightning.class );
        Account accounts = [ Select id, Customer_Account__c from Account where id  =: selID  WITH SECURITY_ENFORCED  limit 1]; 
        if(accounts.Customer_Account__c != null)instance.editAdjustments[count].Chart_of_Account__c = accounts.Customer_Account__c;
        return instance;
    }
    public class Adjustment_Wrapper{
        @AuraEnabled
        public Transaction__c Trans         { get; set; }
        @AuraEnabled
        public list<wrapper_Entry> FGLEs    { get; set; }
        @AuraEnabled
        public integer index                { get; set; }
        public Adjustment_Wrapper(Id orgID){
            this.index = 0;
            Trans = new Transaction__c(Company__c =orgId,Amount__c=0.00,is_Adjustment__c =true,Transaction_Status__c='Completed',Transaction_date__c=System.Today());
            FGLEs = new List<wrapper_Entry>();
            FGLEs.add(new wrapper_Entry(FGLEs.size(),orgId));
        }
    }
     public class wrapper_Entry{
         @AuraEnabled
         public integer index                                          { get; set; }
         @AuraEnabled
         public Finance_General_Ledger_Entry__c Credit_FGLE            { get; set; }
         @AuraEnabled
         public Finance_General_Ledger_Entry__c Debit_FGLE             { get; set; }
         public wrapper_Entry(Integer index,Id orgID){
         Credit_FGLE = new Finance_General_Ledger_Entry__c(Company__c = orgId,Credit_Entry__c=0.00,Debit_Entry__c=0.00);
         Debit_FGLE = new Finance_General_Ledger_Entry__c(Company__c = orgId,Credit_Entry__c=0.00,Debit_Entry__c=0.00);
         this.index=index;
         }
    }
    
    public class Entries{
 		  @AuraEnabled public Finance_General_Ledger_Entry__c GEntries          { get; set; } @AuraEnabled public integer index                               { get; set; }
          @AuraEnabled
          public  Contact customerVendorAccount                { get; set; }
          public Entries(integer index, Id orgID,String entryType){
              customerVendorAccount = new Contact(lastName='Test');
              if(entryType == 'Credit'){
                  GEntries = new Finance_General_Ledger_Entry__c(General_Ledger_Entry_Type__c='Credit',Company__c = orgId,Credit_Entry__c=0.00,Debit_Entry__c=0.00);
              }else{
                  GEntries = new Finance_General_Ledger_Entry__c(General_Ledger_Entry_Type__c='Debit',Company__c = orgId,Credit_Entry__c=0.00,Debit_Entry__c=0.00);
              }
          }
    }
    
     public class Adjust_Wrapper{
         @AuraEnabled 
         public Transaction__c Trans                    { get; set; }
         @AuraEnabled 
         public list<Entries> FGLEs                     { get; set; }
         @AuraEnabled 
         public integer index                           { get; set; }
         public Adjust_Wrapper(Id orgID){
            this.index = 0;
            Trans = new Transaction__c(Company__c =orgId,Amount__c=0.00,is_Adjustment__c =true,Transaction_Status__c='Completed',Transaction_date__c=System.Today());
            FGLEs = new List<Entries>();
            FGLEs.add(new Entries(FGLEs.size(),orgId,'Debit'));
			FGLEs.add(new Entries(FGLEs.size(),orgId,'Credit'));
        }
     }
    
    
    
}