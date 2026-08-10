trigger ClicksignNotificacaoTrigger on ClicksignNotificacao__c (before insert, before update, after insert, after update) {
    new ClicksignNotificacaoTriggerHandler().run();
}