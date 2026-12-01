import 'package:emas/features/kyc/domain/entities/bank_account_inquiry.dart';

/// Body `POST KycEndpoints.bankInquiry`.
///
/// ```json
/// { "nik": "1234567890123458", "bank_code": "014", "bank_account": "8760673566" }
/// ```
class BankInquiryRequestModel {
  final String nik;
  final String bankCode;
  final String bankAccount;

  const BankInquiryRequestModel({
    required this.nik,
    required this.bankCode,
    required this.bankAccount,
  });

  Map<String, dynamic> toJson() => {
        'nik': nik,
        'bank_code': bankCode,
        'bank_account': bankAccount,
      };
}

/// Isi `response` dari `POST KycEndpoints.bankInquiry`.
///
/// ```json
/// {
///   "trxid": "BJC340060020230619221731",
///   "trxdate": "2023-06-19 22:30:56",
///   "partnerid": "MF",
///   "productid": "002",
///   "customerid": "34040764",
///   "extendinfo": "{...}",
///   "customername": "Jane Doe",
///   "totalamount": "",
///   "additionaldata_new": "",
///   "rc": "00",
///   "rcdesc": "Sukses",
///   "trackingref": "MF20230608130746",
///   "terminalid": "IDS1",
///   "signature": "c3ee41ff6f6ed75189d2f850ac67647e355db15f"
/// }
/// ```
/// `rc == "00"` = rekening valid; selain itu gagal dengan alasan `rcdesc`.
class BankInquiryModel {
  static const String successCode = '00';

  final String? trxId;
  final String? trxDate;
  final String? partnerId;
  final String? productId;
  final String? customerId;
  final String? extendInfo;
  final String? customerName;
  final String? totalAmount;
  final String? additionalDataNew;
  final String rc;
  final String? rcDesc;
  final String? trackingRef;
  final String? terminalId;
  final String? signature;

  const BankInquiryModel({
    required this.rc,
    this.trxId,
    this.trxDate,
    this.partnerId,
    this.productId,
    this.customerId,
    this.extendInfo,
    this.customerName,
    this.totalAmount,
    this.additionalDataNew,
    this.rcDesc,
    this.trackingRef,
    this.terminalId,
    this.signature,
  });

  bool get isSuccess => rc == successCode;

  factory BankInquiryModel.fromJson(Map<String, dynamic> json) => BankInquiryModel(
        trxId: json['trxid'] as String?,
        trxDate: json['trxdate'] as String?,
        partnerId: json['partnerid'] as String?,
        productId: json['productid'] as String?,
        customerId: json['customerid'] as String?,
        extendInfo: json['extendinfo'] as String?,
        customerName: json['customername'] as String?,
        totalAmount: json['totalamount'] as String?,
        additionalDataNew: json['additionaldata_new'] as String?,
        rc: json['rc'] as String? ?? '',
        rcDesc: json['rcdesc'] as String?,
        trackingRef: json['trackingref'] as String?,
        terminalId: json['terminalid'] as String?,
        signature: json['signature'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'trxid': trxId,
        'trxdate': trxDate,
        'partnerid': partnerId,
        'productid': productId,
        'customerid': customerId,
        'extendinfo': extendInfo,
        'customername': customerName,
        'totalamount': totalAmount,
        'additionaldata_new': additionalDataNew,
        'rc': rc,
        'rcdesc': rcDesc,
        'trackingref': trackingRef,
        'terminalid': terminalId,
        'signature': signature,
      };

  BankAccountInquiry toEntity() => BankAccountInquiry(
        accountHolder: customerName?.trim() ?? '',
        transactionId: trxId ?? '',
        transactionDate: trxDate,
        trackingRef: trackingRef,
      );
}
