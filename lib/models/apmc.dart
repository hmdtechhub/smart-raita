/// Dart port of APMCRecords.kt / APMCMain.kt — the data.gov.in "Variety-wise
/// Daily Market Prices" resource used for mandi price lookups.
class ApmcRecord {
  final String state;
  final String district;
  final String market;
  final String commodity;
  final String minPrice;
  final String maxPrice;
  final String modalPrice;

  const ApmcRecord({
    required this.state,
    required this.district,
    required this.market,
    required this.commodity,
    required this.minPrice,
    required this.maxPrice,
    required this.modalPrice,
  });

  factory ApmcRecord.fromJson(Map<String, dynamic> json) => ApmcRecord(
        state: json['state']?.toString() ?? '',
        district: json['district']?.toString() ?? '',
        market: json['market']?.toString() ?? '',
        commodity: json['commodity']?.toString() ?? '',
        minPrice: json['min_price']?.toString() ?? '0',
        maxPrice: json['max_price']?.toString() ?? '0',
        modalPrice: json['modal_price']?.toString() ?? '0',
      );

  Map<String, dynamic> toJson() => {
        'state': state,
        'district': district,
        'market': market,
        'commodity': commodity,
        'min_price': minPrice,
        'max_price': maxPrice,
        'modal_price': modalPrice,
      };
}

class ApmcResponse {
  final String updatedDate;
  final List<ApmcRecord> records;

  const ApmcResponse({required this.updatedDate, required this.records});

  factory ApmcResponse.fromJson(Map<String, dynamic> json) => ApmcResponse(
        updatedDate: json['updated_date']?.toString() ?? '',
        records: (json['records'] as List? ?? [])
            .map((e) => ApmcRecord.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
      );
}
