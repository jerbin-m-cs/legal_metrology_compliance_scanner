/// Structured fields extracted from OCR text of a package label.
///
/// This is what gets sent to the backend for Legal Metrology compliance
/// checking. Field extraction is pattern matching, not legal reasoning.
/// The backend rules engine decides whether the extracted values are
/// compliant.
class ExtractedFields {
  final String rawText;

  final String? productName;
  final String? manufacturer;
  final String? countryOfOrigin;
  final String? netQuantity;
  final String? mrp;
  final String? mfgDate;
  final String? expiryDate;
  final String? batchNumber;
  final String? fssaiNumber;
  final String? consumerCarePhone;
  final String? consumerCareEmail;
  final String? ingredients;

  const ExtractedFields({
    required this.rawText,
    this.productName,
    this.manufacturer,
    this.countryOfOrigin,
    this.netQuantity,
    this.mrp,
    this.mfgDate,
    this.expiryDate,
    this.batchNumber,
    this.fssaiNumber,
    this.consumerCarePhone,
    this.consumerCareEmail,
    this.ingredients,
  });

  Map<String, dynamic> toJson() => {
        'rawText': rawText,
        'productName': productName,
        'manufacturer': manufacturer,
        'countryOfOrigin': countryOfOrigin,
        'netQuantity': netQuantity,
        'mrp': mrp,
        'mfgDate': mfgDate,
        'expiryDate': expiryDate,
        'batchNumber': batchNumber,
        'fssaiNumber': fssaiNumber,
        'consumerCarePhone': consumerCarePhone,
        'consumerCareEmail': consumerCareEmail,
        'ingredients': ingredients,
      };

  int get filledFieldCount {
    final values = [
      productName,
      manufacturer,
      countryOfOrigin,
      netQuantity,
      mrp,
      mfgDate,
      expiryDate,
      batchNumber,
      fssaiNumber,
      consumerCarePhone,
      consumerCareEmail,
      ingredients,
    ];
    return values.where((v) => v != null && v.trim().isNotEmpty).length;
  }
}