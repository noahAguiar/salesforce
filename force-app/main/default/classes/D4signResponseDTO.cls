public with sharing class D4signResponseDTO {
    
    // ACCOUNT BALANCE
    //======================================================
    // DTOs relacionados ao saldo da conta, como consulta de saldo, etc.
    //======================================================
    public class GetAccountBalanceResponse {
        // EXEMPLO DE RESPONSE:
            // {"credit":"105","sent":0,"used_balance":"0\/105","sms":{"credit_sms":null,"sent_sms":null,"used_balance_sms":"\/"},"whatsapp":{"credit_whatsapp":null,"sent_whatsapp":null,"used_balance_whatsapp":"\/"}}
        public String credit;
        public Integer sent;
        public String used_balance;
        public BalanceChannel sms;
        public BalanceChannel whatsapp;
    }
    public class BalanceChannel {
        public String credit_sms;
        public String sent_sms;
        public String used_balance_sms;
        public String credit_whatsapp;
        public String sent_whatsapp;
        public String used_balance_whatsapp;
    }


    // FOLDERS AND SAFES
    // =====================================================
    // DTOs relacionados a pastas e cofres, como criação, consulta, etc.
    // =====================================================
    public class GetAllSafesResponse {
        // EXEMPLO DE RESPONSE:
            // Response: [{"uuid_safe":"f8f48a97-f161-4188-b795-d2f082815218","name-safe":"Salesforce"}]
        public String uuid_safe;
        public String name_safe; // name-safe → name_safe
    }

    public class GetAllDocumentsFromSafeResponse{
        // EXEMPLO DE RESPONSE:
            // [{"total_documents":0,"total_in_this_page":0,"current_page":1,"total_pages":0}]
    }

    public class GetAllFoldersFromSafeResponse {
        // EXEMPLO DE RESPONSE:
            // [{"uuid_safe":"f8f48a97-f161-4188-b795-d2f082815218","uuid_folder":"b593b67f-1f4e-4e20-8f70-e48b83917500","name":"Teste","dt_cadastro":"2026-04-26 17:03:33"}]
        public String uuid_safe;
        public String uuid_folder;
        public String name;
        public String dt_cadastro;
    }

    public class PostFolderToSafeResponse {
        // EXEMPLO DE RESPONSE:
            // {"message":"Folder created","uuid":"0f20ed35-1c5a-4f27-bb88-f493939b35d9"}
        public String message;
        public String uuid;

    }

    public class PatchFolderToSafeResponse {
        // EXEMPLO DE RESPONSE:
            // {"message":"Folder changed"}
    }



    // DOCUMENTS
    // =====================================================
    // DTOs relacionados a documentos, como criação, consulta, envio para assinatura, cancelamento, etc.
    // =====================================================
    public class PostDocument {
        // EXEMPLO DE RESPONSE:
            // {"message":"success","uuid":"409509d4-94da-4de3-b969-68a345c4ac7d"}
        public String message;
        public String uuid;
    }

    public class Document {
        public String uuidDoc;
        public String nameDoc;
        public String type;
        public String size;
        public Integer pages;
        public String uuidSafe;
        public String safeName;
        public String statusId;
        public String statusName;
        public String statusComment;
        public String whoCanceled;
    }

    public class PagedDocumentsResponse {
        // EXEMPLO DE RESPONSE:
        //[
        //   {
        //     "total_documents":1,
        //     "total_in_this_page":1,
        //     "current_page":1,
        //     "total_pages":1
        //   },
        //   {
        //     "uuidDoc":"...",
        //     ...
        //   }
        // ]
        public Integer total_documents;
        public Integer total_in_this_page;
        public Integer current_page;
        public Integer total_pages;
        public List<Document> documents;
    }

    public class ViewDocumentResponse{
        // EXEMPLO DE RESPONSE:
            // {"doc_principal":"https:\/\/sandbox.d4sign.com.br\/email\/docoriginalshowV2\/Visualizar%20documento?url=aHR0cHM6Ly9jb250cmF0b2F6dWxtZWRpYWRldi5zMy5zYS1lYXN0LTEuYW1hem9uYXdzLmNvbS8xN2U3NGQ3YS00NWQ1LTQ0YjEtYWUwOS02ZjM0YTA1Y2FmYjMvNDJmYWNhY2ItM2Y5YS00NWY1LTk1YTgtYmY4NmFmYzJmNDViL29yaWdpbmFsLnBkZj94LWFtei1zZXJ2ZXItc2lkZS1lbmNyeXB0aW9uLWN1c3RvbWVyLWtlWT1abUZoWldObFptSmpNR1UwTkROaU16bGhZakkzWm1Ga1lUSmlNalUyTnprJTNEJngtYW16LXNlcnZlci1zaWRlLWVuY3J5cHRpb24tY3VzdG9tZXIta2V5LU1ENT1
        public String doc_principal;
    }




    //SIGNERS
    //======================================================
    // DTOs relacionados a signatários, como criação, consulta, edição, etc.
    //======================================================
    public class ListSignersResponse{
        // EXEMPLO DE RESPONSE:
            // [{"uuidDoc":"409509d4-94da-4de3-b969-68a345c4ac7d","nameDoc":"teste documento","type":"application\/pdf","size":"578","pages":null,"uuidSafe":"f8f48a97-f161-4188-b795-d2f082815218","safeName":"Salesforce","statusId":"3","statusName":"Aguardando Assinaturas","statusComment":null,"whoCanceled":null,"list":[{"key_signer":"MjQzNTg1","user_name":null,"user_document":null,"email":"1@grupo.d4sign.com.br","signed":"0","type":"1","nomenclatura":"Assinar","foreign":"0","certificadoicpbr":"0","assinatura_presencial":"0","embed_methodauth":"email","embed_smsnumber":null,"email_sent":"1","email_sent_status":null,"email_sent_message":null,"date":"2026-05-07 11:28:02","upload_allowed":"0","docauth":"0","docauthandselfie":"0","password_code":null,"auth_pix":"0","date_trigger":"2026-05-07 11:31:47"}]}]
        
        public String uuidDoc;
        public String nameDoc;
        public String statusName;
        public List<Signer> listSigners;
    }
    public class Signer {
        public String key_signer;
        public String email;
        public String signed;
        public String type;
        public String nomenclatura;
        public String date_assigned;
        public String date_trigger;
    }


    // GROUPS
    public class ListGroupsFromSafeResponse{
        // EXEMPLO DE RESPONSE:
            // [{"uuid_grupo":"8a0e2857-d43d-4249-af39-747a6b6b7750","nome":"Representantes legais"}]
        public String uuid_grupo;
        public String nome;
    }

    public class DetailGroupResponse{
        // EXEMPLO DE RESPONSE:
            // {"name_group":"Representantes legais","group_details":[{"uuid_conta":"17e74d7a-45d5-44b1-ae09-6f34a05cafb3","uuid_grupo":"8a0e2857-d43d-4249-af39-747a6b6b7750","email":"omegazworld@icloud.com","tipo_assinatura":"5","certificado_digital":"0","doc_auth":"0","assinatura_presencial":"0","estrangeiro":"0","removido":"0","dt_cadastro":"2026-05-07 12:40:00","desativar_remocao":"0","signatario_editavel":"0","doc_authselfie":"0","sequencia":"1","upload_permitido":"0","upload_obs":null,"clausula_destaque":"0","videoselfie":"0","tokensms":"0","tokenwhats":"0","senha":null,"nome_tipo_assinatura":"Assinar como testemunha"},{"uuid_conta":"17e74d7a-45d5-44b1-ae09-6f34a05cafb3","uuid_grupo":"8a0e2857-d43d-4249-af39-747a6b6b7750","email":"noah.aguiar@icloud.com","tipo_assinatura":"5","certificado_digital":"0","doc_auth":"0","assinatura_presencial":"0","estrangeiro":"0","removido":"0","dt_cadastro":"2026-05-07 12:40:16","desativar_remocao":"0","signatario_editavel":"0","doc_authselfie":"0","sequencia":"2","upload_permitido":"0","upload_obs":null,"clausula_destaque":"0","videoselfie":"0","tokensms":"0","tokenwhats":"0","senha":null,"nome_tipo_assinatura":"Assinar como testemunha"},{"uuid_conta":"17e74d7a-45d5-44b1-ae09-6f34a05cafb3","uuid_grupo":"8a0e2857-d43d-4249-af39-747a6b6b7750","email":"noah.aguiar@usp.br","tipo_assinatura":"4","certificado_digital":"0","doc_auth":"0","assinatura_presencial":"0","estrangeiro":"0","removido":"0","dt_cadastro":"2026-05-07 12:40:26","desativar_remocao":"0","signatario_editavel":"0","doc_authselfie":"0","sequencia":"3","upload_permitido":"0","upload_obs":null,"clausula_destaque":"0","videoselfie":"0","tokensms":"0","tokenwhats":"0","senha":null,"nome_tipo_assinatura":"Assinar como parte"}]}
        
        public String name_group;
        public List<GroupDetail> group_details;
    }
    public class GroupDetail {
        public String email;
        public String tipo_assinatura;
        public String nome_tipo_assinatura;
        public String sequencia;
    }




    // WEBHOOKS
    //======================================================
    // DTOs relacionados a webhooks, como criação, consulta, etc.
    //======================================================
    public class ListWebhooksResponse{
        // EXEMPLO DE RESPONSE:
            // [{"uuid":"409509d4-94da-4de3-b969-68a345c4ac7d","webhook_url":"https:\/\/my.salesforce-sites.com\/hook\/services\/apexrest\/d4sign\/hook\/catch\/v1"}]
        public String uuid;
        public String webhook_url;
    }

    public class CreateWebhookResponse{
        // EXEMPLO DE RESPONSE:
            // {"message":"Webhook successfully registered"}
        public String message;
    }
}

