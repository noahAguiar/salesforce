trigger ClicksignRubricaTrigger on ClicksignRubrica__c (before insert, before update, before delete, after insert, after update, after delete) {
    new ClicksignRubricaTriggerHandler().run();
}