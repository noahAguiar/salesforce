public with sharing class AccountTriggerHandler {

    // Recebe duas listas, uma com os antigos valores e outra com os novos valores
    public static void updateAccount(Map<Id, Account> oldMap, List<Account> newList) {
        
        // Percorre a lista dos registros atualizados
        for (Account acc : newList) { 

            // Obtém o registro antigo correspondente pelo Id
            Account oldAcc = oldMap.get(acc.Id); 

            // Verifica se o campo Active__c foi alterado para 'Yes'
            if (acc.Active__c == 'Yes' && oldAcc.Active__c != 'Yes') {
                
                // Define a data de ativação como a data atual (precisa converter para Date)
                acc.Activation_Date__c = System.now().date(); 
                acc.Customer_Level__c = 'Premium'; 
            }
        }
        // BEFORE UPDATE não necessita de DML explícito
        // As alterações em 'acc' já serão atualizadas automaticamente
    }
}