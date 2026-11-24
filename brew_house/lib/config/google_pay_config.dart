// Create a fixed text value called googlePayConfig.

//The ''' ... ''' allows you to write a multi-line string.

// "environment": "TEST", It means you're currently configuring Google Pay for testing, not real payments.
//  type": "CARD Allow card payments.
//
// NOTE: adding a "UPI" payment method block here was tried and caused the
// GooglePayButton to stop rendering entirely (pay_android likely doesn't
// validate/support that schema the same way CARD is supported), so this is
// reverted back to CARD-only, which at least renders a working button.
// Since most Indian Google Pay accounts use UPI rather than a linked card,
// this button may still appear unresponsive on UPI-only accounts — the
// "Pay via GPay / UPI Scanner" QR flow is the reliable UPI path for now.
const String googlePayConfig = '''
{
  "provider": "google_pay",
  "data": {
    "environment": "TEST",       
    
    "apiVersion": 2,
    "apiVersionMinor": 0,
    "allowedPaymentMethods": [
      {
        "type": "CARD",
        "tokenizationSpecification": {
          "type": "PAYMENT_GATEWAY",
          "parameters": {
            "gateway": "example",
            "gatewayMerchantId": "exampleGatewayMerchantId"
          }
        },
        "parameters": {
          "allowedCardNetworks": ["VISA", "MASTERCARD"],
          "allowedAuthMethods": ["PAN_ONLY", "CRYPTOGRAM_3DS"],
          "billingAddressRequired": false
        }
      }
    ],
    "merchantInfo": {
      "merchantId": "01234567890123456789",
      "merchantName": "Brew House"
    },
    "transactionInfo": {
      "countryCode": "IN",
      "currencyCode": "INR"
    }
  }
}
''';