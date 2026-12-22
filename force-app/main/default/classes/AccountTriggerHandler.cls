/**
 * Handler class for trigger. 
 * This class handles all the logic
 * So if you need to add anything or modify anything regarding the logic - use this class
 * Keep in mind - the arguments you are passing from Trigger to the handler, its matched by the position how it's passed 
 */

public with sharing class AccountTriggerHandler {

    private static Boolean isSystemUpdate = false; //static variable

    public static void beforeInsert(List<Account> newList){
        for(Account acc: newList){
            //logic - we don't need DML in before context due to the context of execution
            if(acc.Type == 'Technology Partner' && acc.Type != NULL){
                acc.Rating = 'Hot';
            }else if (acc.Type == NULL){
                acc.Description = 'Please add the Type of the Account to get the rating';
            }
        }
    }

    public static void beforeUpdate (List<Account> newList, Map<Id, Account> oldMap, Map<Id, Account> newMap){
        for(Account acc: newList){
            if(acc.Type == oldMap.get(acc.Id).Type && !isSystemUpdate){ //static variable handles checks
                acc.Description = 'The type is not changed, please change the type to get the rating';
            }


            //Demonstration of maps
            if(newMap.get(acc.Id).Type != oldMap.get(acc.Id).Type){
                acc.Description = 'The type has changed, please check the rating! This update is coming from the Map block';
                acc.Type = 'Warm';
            }
        }

    }


    public static void beforeDelete (List<Account> oldList, Map<Id, Account> oldMap){
        for (Account acc : oldList) {
        if (acc.Rating == 'Hot') {
            acc.addError('Hot accounts cannot be deleted.');
        }
    }
    
    }

    public static void afterInsert(List<Account> newList, Map<Id, Account> newMap) { 
        //After events need DML, assignment only doesn't work
        List<Contact> conListToUpdate = new List<Contact>();
        for(Account acc: newList){
            if(acc.Description != NULL){
                Contact con = new Contact();
                con.LastName = acc.Name;
                con.AccountId = acc.Id;
                conListToUpdate.add(con);
            }
        }

        //Below are the two different ways you can perform DML's.

        Database.insert(conListToUpdate);
        //insert conListToUpdate;

    }

    public static void afterUpdate(List<Account> newList, Map<Id, Account> oldMap,  Map<Id, Account> newMap){ 
        List<Contact> conListToUpdate = new List<Contact>();
        Set<Id> updatedContactIds = new Set<Id>();
        Set<Id> changedAccountIds = new Set<Id>();
        for(Account acc: newList){
            if(acc.Phone != oldMap.get(acc.Id).Phone){
                changedAccountIds.add(acc.Id);
            }
        }

        if(changedAccountIds.isEmpty()){
            return; //null checks and exsist. 
        }

        for(Contact con : [Select Id, AccountId from Contact where AccountId IN :changedAccountIds]){
            con.Description = 'Account phone number has changed';
            updatedContactIds.add(con.Id);
            conListToUpdate.add(con);
        }

        Database.update(conListToUpdate);

        //check debug logs
        System.debug('Updated contact Ids are: '+updatedContactIds);

    }

    public static void afterDelete(List<Account> oldList, Map<Id, Account> oldMap) { 

        //Tell the parent account the child was deleted
        Map<Id, Account> parentsToUpdate = new Map<Id, Account>();
        for (Account acc : oldList) {
            if (acc.ParentId != null) {
                parentsToUpdate.put(acc.ParentId, new Account(
                    Id = acc.ParentId,
                    Description = 'Child account "' + acc.Name + '" was deleted on ' + Date.today()
                ));
            }
        }

        if (!parentsToUpdate.isEmpty()) {
            isSystemUpdate = true;
            try{
                update parentsToUpdate.values();
            }finally{
                isSystemUpdate = false; //setting back the static variable
            }
            
        }


    }

    public static void afterUndelete(List<Account> newList, Map<Id, Account> newMap) { 

        List<Account> accsToUpdate = new List<Account>();

        for (Account acc : newList) {
        // Records in Trigger.new are read-only in after triggers,
        // so make a new instance with the same Id and update it
        accsToUpdate.add(new Account(
            Id = acc.Id,
            Description = 'Restored from Recycle Bin on ' + Date.today()
        ));
     }
        isSystemUpdate = true;
        try {
            update accsToUpdate;
        } finally {
            isSystemUpdate = false; //setting back the static variable
        }

    }


}