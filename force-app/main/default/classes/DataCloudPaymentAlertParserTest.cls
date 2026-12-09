@IsTest
private class DataCloudPaymentAlertParserTest {

    @IsTest
    static void testParseValidFailedPaymentPayload() {
        DataCloudPaymentAlertParser.Request req = new DataCloudPaymentAlertParser.Request();
        req.payloadJson = '{' +
            '"ssot__SalesOrder__dlm_Payment_Id__c": "PAY-9007",' +
            '"ssot__SalesOrder__dlm_Payment_Status__c": "Failed",' +
            '"ssot__SalesOrder__dlm_Product_Name__c": "Payroll Pro Module",' +
            '"ssot__SalesOrder__dlm_ssot__BilltoEmailId__c": "rahul.sharma@yopmail.com",' +
            '"ssot__SalesOrder__dlm_ssot__GrandTotalAmount__c": 18000,' +
            '"ssot__SalesOrder__dlm_ssot__SoldToCustomerId__c": "003gL00001L27nFQAR",' +
            '"ssot__SalesOrder__dlm_ssot__OrderNumber__c": "ERP-2026-1007"' +
        '}';

        Test.startTest();
        List<DataCloudPaymentAlertParser.Result> results =
            DataCloudPaymentAlertParser.parsePayload(new List<DataCloudPaymentAlertParser.Request>{ req });
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return 1 result');
        DataCloudPaymentAlertParser.Result res = results[0];
        System.assertEquals('PAY-9007', res.paymentId);
        System.assertEquals('Failed', res.paymentStatus);
        System.assertEquals('Payroll Pro Module', res.productName);
        System.assertEquals('rahul.sharma@yopmail.com', res.customerEmail);
        System.assertEquals(18000, res.grandTotalAmount);
        System.assertEquals('003gL00001L27nFQAR', res.contactId);
        System.assertEquals('ERP-2026-1007', res.orderNumber);
        System.assert(res.readableDescription.contains('Payment ID: PAY-9007'));
        System.assert(res.readableDescription.contains('Amount: 18000'));
    }

    @IsTest
    static void testParseBlankAndInvalidJson() {
        DataCloudPaymentAlertParser.Request blankReq = new DataCloudPaymentAlertParser.Request();
        blankReq.payloadJson = '';

        DataCloudPaymentAlertParser.Request invalidReq = new DataCloudPaymentAlertParser.Request();
        invalidReq.payloadJson = '{invalid-json';

        Test.startTest();
        List<DataCloudPaymentAlertParser.Result> results = DataCloudPaymentAlertParser.parsePayload(
            new List<DataCloudPaymentAlertParser.Request>{ blankReq, invalidReq }
        );
        Test.stopTest();

        System.assertEquals(2, results.size(), 'Should handle bulkified blank and invalid inputs');
        System.assertEquals(null, results[0].paymentId);
        System.assert(results[1].readableDescription.startsWith('Failed to parse Data Cloud payload:'));
    }
}
