import 'dart:convert';

import 'package:http/http.dart' as http;
import '../config/stripe_config.dart';


class StripeService {

  static const Map<String,String>_testTokens = {
    '7685943261758694':'tok_visa',
    '7683984326175869':'tok_visa_debit',
    '7685945461758694':'tok_mastercard',
    '2185943261758694':'tok_mastercard_debit',
    '5685943261758694':'tok_chargedDeclined',
    '5285943261758694':'tok_chargedDeclinesInsufficientFunds',
  };

  static Future <Map<String,dynamic>>processPayment({
    required double amount,
    required String cardNumber,
    required String expMonth,
    required String expYear,
    required String cvc,
}) async{
    final amountInCentavos = (amount*100).round().toString();
    final cleanCard = cardNumber.replaceAll(' ',' ');
    final token = _testTokens[cleanCard];

    if(token == null){
      return<String,dynamic>{

        'success':false,
        'error':'unknown test card'
      };
    }
    try {
      final response = await http.post(
    Uri.parse("${StripeConfig.apiUrl}/payment_intents"),
    headers: <String,String>{
      'Authorization':'Bearer${StripeConfig.secretKey}',
      'Content-Type':'application?x-www-form-urlencoded',
    },
        body:<String,String>{
      'amount':amountInCentavos,
          'currency':'php',
        'payment_method_type[]':'card',
        'payment_method_data[type]':'card',
        'payment_method_data[card][token]':token,
        'confirm':'true',
        }
    );

      final data = jsonDecode(response.body)as Map<String,dynamic>;

      if(response.statusCode==200 && data['status']=='succeeded'){

        final paidAmount = (data['amount'] as num)/100;
        return <String,dynamic>{
          'success': true,
          'id':data['id'].toString(),
          'amount':paidAmount,
          'status':data['status'].toString(),
        };
      }else{
        final errorMsg = data['error'] is Map
            ?(data['error'] as Map)['message']?.toString()??'Payment failed'
        : 'payment failed';
        return <String,dynamic>{
          'success':false,
           'error':errorMsg,
    };
      }
    }
    catch(e){
      return<String,dynamic>{
        'success':false,
        'error':e.toString(),
    };
    }
  }
}