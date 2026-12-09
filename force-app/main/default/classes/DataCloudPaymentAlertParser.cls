/**
 * @description Invocable Apex parser for Data Cloud DataObjectDataChgEvent JSON payloads.
 * Extracts Sales Order payment alert fields safely for Flow deduplication and Case creation.
 */
public with sharing class DataCloudPaymentAlertParser {

    public class Request {
        @InvocableVariable(label='Payload JSON' description='DataObjectDataChgEvent.PayloadCurrentValue JSON string' required=false)
        public String payloadJson;
    }

    public class Result {
        @InvocableVariable(label='Payment Id')
        public String paymentId;

        @InvocableVariable(label='Payment Status')
        public String paymentStatus;

        @InvocableVariable(label='Product Name')
        public String productName;

        @InvocableVariable(label='Customer Email')
        public String customerEmail;

        @InvocableVariable(label='Grand Total Amount')
        public Decimal grandTotalAmount;

        @InvocableVariable(label='Contact Id')
        public String contactId;

        @InvocableVariable(label='Order Number')
        public String orderNumber;

        @InvocableVariable(label='Readable Description')
        public String readableDescription;
    }

    /**
     * @description Parses a list of Data Cloud JSON payloads into structured Flow variables.
     * @param requests List of Request objects containing PayloadCurrentValue JSON.
     * @return List of Result objects with extracted fields and formatted Case description.
     */
    @InvocableMethod(label='Parse Data Cloud Payment Alert' description='Parses DataObjectDataChgEvent JSON payload into structured fields for Case creation.')
    public static List<Result> parsePayload(List<Request> requests) {
        List<Result> results = new List<Result>();
        if (requests == null) {
            return results;
        }

        for (Request req : requests) {
            Result res = new Result();
            if (req == null || String.isBlank(req.payloadJson)) {
                results.add(res);
                continue;
            }

            try {
                Map<String, Object> raw = (Map<String, Object>) JSON.deserializeUntyped(req.payloadJson);
                if (raw != null) {
                    res.paymentId = getStringValue(raw, 'ssot__SalesOrder__dlm_Payment_Id__c');
                    res.paymentStatus = getStringValue(raw, 'ssot__SalesOrder__dlm_Payment_Status__c');
                    res.productName = getStringValue(raw, 'ssot__SalesOrder__dlm_Product_Name__c');
                    res.customerEmail = getStringValue(raw, 'ssot__SalesOrder__dlm_ssot__BilltoEmailId__c');
                    res.contactId = getStringValue(raw, 'ssot__SalesOrder__dlm_ssot__SoldToCustomerId__c');
                    res.orderNumber = getStringValue(raw, 'ssot__SalesOrder__dlm_ssot__OrderNumber__c');
                    res.grandTotalAmount = getDecimalValue(raw, 'ssot__SalesOrder__dlm_ssot__GrandTotalAmount__c');

                    res.readableDescription =
                        'Failed Payment Alert from Data Cloud\n' +
                        '------------------------------------\n' +
                        'Payment ID: ' + safeDisplay(res.paymentId) + '\n' +
                        'Order Number: ' + safeDisplay(res.orderNumber) + '\n' +
                        'Product: ' + safeDisplay(res.productName) + '\n' +
                        'Amount: ' + (res.grandTotalAmount != null ? String.valueOf(res.grandTotalAmount) : 'N/A') + '\n' +
                        'Customer Email: ' + safeDisplay(res.customerEmail) + '\n' +
                        'Payment Status: ' + safeDisplay(res.paymentStatus);
                }
            } catch (Exception ex) {
                res.readableDescription = 'Failed to parse Data Cloud payload: ' + ex.getMessage();
            }

            results.add(res);
        }
        return results;
    }

    private static String getStringValue(Map<String, Object> data, String key) {
        Object val = data.get(key);
        return val == null ? null : String.valueOf(val).trim();
    }

    private static Decimal getDecimalValue(Map<String, Object> data, String key) {
        Object val = data.get(key);
        if (val == null) {
            return null;
        }
        try {
            return Decimal.valueOf(String.valueOf(val));
        } catch (Exception ex) {
            return null;
        }
    }

    private static String safeDisplay(String val) {
        return String.isBlank(val) ? 'N/A' : val;
    }
}
