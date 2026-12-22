/**
 * This is trigger on the account object. 
 * It is a single trigger that handles all the possible events and contexts. 
 * AccountTriggerHandler.cls is the handler for the trigger
 * OldMap only used in update and delete events
 * NewMap used in Insert, update and undelete events
 * Trigger.Old is read-only as it shows how the records used to look
 * Trigger.New is the new version of the records after being saved.
 * In before triggers, Trigger.new holds the values about to be saved, and you can still change them there. In after triggers they're saved and read-only. A more accurate version:
* Tarigger.New holds the new values: editable in before triggers (not yet saved), read-only in after triggers.
 * 
 * 
 * We use old and new to do a comparison in certain scenarios. 
 */



trigger AccountTrigger on Account (before insert, before update,before delete, after update, after insert, after delete, after undelete) {
if(Org_Level_Settings__mdt.getInstance('Default')?.Run_Account_Triggers__c == true){
    if(Trigger.isBefore){
        if(trigger.isInsert){
            AccountTriggerHandler.beforeInsert(trigger.new); //newMap and oldMap not applicable
        }
        if(trigger.isUpdate){
            AccountTriggerHandler.beforeUpdate(trigger.new, trigger.oldMap, trigger.newMap);
        }
        if(trigger.isDelete){
            AccountTriggerHandler.beforeDelete(trigger.old, trigger.oldMap); //newMap is null here
        }
    }
    if(Trigger.isAfter){
        if(trigger.isInsert){
            AccountTriggerHandler.afterInsert(trigger.new, trigger.newMap); //oldMap is null here
        }
        if(trigger.isUpdate){
            AccountTriggerHandler.afterUpdate(trigger.new, trigger.oldMap, trigger.newMap);
        }
        if(trigger.isDelete){
            AccountTriggerHandler.afterDelete(trigger.old, trigger.oldMap); //newMap is null here
        }
        if(trigger.isUndelete){
            AccountTriggerHandler.afterUndelete(trigger.new, trigger.newMap); //oldMap is null here
        }
    }
}

}