public without sharing class PreviewContentVersionCTR {
    private final String versionData;

    public PreviewContentVersionCTR(ApexPages.StandardController controller) {
        Id recordId = controller.getId();
        ContentVersion cv = [SELECT VersionData FROM ContentVersion WHERE ContentDocumentId = :recordId AND IsLatest = TRUE LIMIT 1];
        versionData = EncodingUtil.base64Encode(cv.VersionData);
    }

    public String getVersionData() {
        return versionData;
    }
}