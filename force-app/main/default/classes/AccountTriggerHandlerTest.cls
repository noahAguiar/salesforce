@isTest
public class AccountTriggerHandlerTest {

    @testSetup
    static void setupData() {
        // Cria registros de Account
        List<Account> accs = new List<Account>{
            new Account(Name = 'Conta A', Active__c = 'No', Industry = 'Energy', Customer_Level__c ='Bronze'),
            new Account(Name = 'Conta B', Active__c = 'No', Industry = 'Energy', Customer_Level__c ='Bronze'),
            new Account(Name = 'Conta C', Active__c = 'No', Industry = 'Energy', Customer_Level__c ='Bronze')
        };
        insert accs;
    }

    @isTest
    static void atualizaUnicoRegistro() {
        // Pega um registro
        Account acc = [SELECT Id, Active__c, Activation_Date__c, Customer_Level__c FROM Account LIMIT 1];
        
        // Atualiza Active__c para Yes
        acc.Active__c = 'Yes';
        update acc;

        // Reconsulta para validar
        Account updatedAcc = [SELECT Active__c, Activation_Date__c, Customer_Level__c FROM Account WHERE Id = :acc.Id];
        System.assertEquals('Yes', updatedAcc.Active__c);
        System.assertEquals(Date.today(), updatedAcc.Activation_Date__c, 'Activation_Date__c deve ser hoje');
        System.assertEquals('Premium', updatedAcc.Customer_Level__c, 'Customer_Level__c deve ser Premium');
    }

    @isTest
    static void atualizaVariosRegistros() {
        // Pega vários registros
        List<Account> accs = [SELECT Id, Active__c FROM Account LIMIT 2];
        for (Account acc : accs) {
            acc.Active__c = 'Yes';
        }
        update accs;

        // Reconsulta para validar
        List<Account> updatedAccs = [SELECT Active__c, Activation_Date__c, Customer_Level__c FROM Account WHERE Id IN :accs];
        for (Account acc : updatedAccs) {
            System.assertEquals('Yes', acc.Active__c);
            System.assertEquals(Date.today(), acc.Activation_Date__c);
            System.assertEquals('Premium', acc.Customer_Level__c);
        }
    }

    @isTest
    static void naoAtualiza() {
        // Pega um registro que já está com Active__c = 'No'
        Account acc = [SELECT Id, Active__c, Activation_Date__c, Customer_Level__c FROM Account LIMIT 1];
        
        // Atualiza outro campo sem mudar Active__c
        acc.Name = 'Conta Alterada';
        update acc;

        // Reconsulta para validar que não houve alteração nos campos
        Account updatedAcc = [SELECT Activation_Date__c, Customer_Level__c FROM Account WHERE Id = :acc.Id];
        System.assertEquals(null, updatedAcc.Activation_Date__c, 'Activation_Date__c não deve ser preenchido');
        System.assertEquals('Bronze', updatedAcc.Customer_Level__c, 'Customer_Level__c não deve ser preenchido');
    }
}