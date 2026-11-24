// code creates a UPI payment link that can be used to open a UPI payment app such as Google Pay, PhonePe, or Paytm.


const String upiId = 'yourshop@okhdfcbank';
const String upiPayeeName = 'Brew House';

String buildUpiPaymentUri({
  required double amount,
  String note = 'Brew House order',
}) {
  final params = {
    'pa': upiId,
    'pn': upiPayeeName,
    'am': amount.toStringAsFixed(2), // This converts the number into a string with exactly 2 decimal places.
    'cu': 'INR',
    'tn': note,
  };



  // This converts the parameters into something like:

// pa=yourshop%40okhdfcbank&pn=Brew%20House&am=250.00&cu=INR&tn=Brew%20House%20order


  final query = params.entries
      .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')    // .map() =take each item → do something to it → create a new collection.
      .join('&');
  return 'upi://pay?$query';                           // .map()  → transform each item
                                                      //.join() → combine the items
}

/*
pa = yourshop@okhdfcbank
pn = Brew House
am = 250.00
cu = INR
tn = Brew House order  
*/

/*
Map each parameter
       ↓
Convert it to key=value
       ↓
Join everything with &
       ↓
Create UPI URL       */