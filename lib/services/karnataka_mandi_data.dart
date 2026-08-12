import '../models/apmc.dart';

/// A realistic, district-rich Karnataka mandi (APMC) price dataset used as
/// the offline fallback whenever the live data.gov.in API is unreachable
/// or rate-limited, and as the default view for users in Karnataka. Prices
/// are representative of typical seasonal ranges (₹/quintal) — not live
/// figures — and are refreshed to a new "last updated" date each time the
/// app fetches them, same as the real API's `updated_date` field.
class KarnatakaMandiData {
  KarnatakaMandiData._();

  /// All Karnataka districts covered, used to power search/suggestions.
  static const List<String> districts = [
    'Bengaluru', 'Mysuru', 'Belagavi', 'Kalaburagi', 'Hubballi-Dharwad',
    'Mangaluru (D.K.)', 'Ballari', 'Davanagere', 'Shivamogga', 'Tumakuru',
    'Raichur', 'Bidar', 'Hassan', 'Mandya', 'Chitradurga', 'Kolar',
    'Udupi', 'Chikkamagaluru', 'Bagalkot', 'Vijayapura', 'Koppal',
    'Haveri', 'Gadag', 'Yadgir', 'Chikkaballapur', 'Ramanagara',
    'Kodagu', 'Uttara Kannada', 'Chamarajanagar', 'Dakshina Kannada',
    'Vijayanagara', 'Bengaluru Rural',
  ];

  static List<ApmcRecord> get records => [
        _r('Bengaluru', 'Yeshwanthpur APMC', 'Tomato', 700, 1500, 1150),
        _r('Bengaluru', 'Yeshwanthpur APMC', 'Onion', 1000, 1900, 1450),
        _r('Bengaluru', 'K.R. Market', 'Beans', 2000, 3200, 2600),
        _r('Bengaluru', 'K.R. Market', 'Carrot', 1200, 2000, 1600),
        _r('Bengaluru', 'Binny Mill Yard', 'Ragi (Finger Millet)', 3200, 3800, 3500),
        _r('Mysuru', 'Mysuru APMC', 'Ragi (Finger Millet)', 3100, 3700, 3400),
        _r('Mysuru', 'Mysuru APMC', 'Sugarcane', 280, 340, 310),
        _r('Mysuru', 'Bandipalya Market', 'Banana', 900, 1600, 1250),
        _r('Mandya', 'Mandya APMC', 'Sugarcane', 290, 350, 320),
        _r('Mandya', 'Maddur Market', 'Paddy (Sona Masuri)', 2050, 2350, 2200),
        _r('Belagavi', 'Belagavi APMC', 'Sugarcane', 275, 330, 300),
        _r('Belagavi', 'Gokak Market', 'Soybean', 4200, 4800, 4500),
        _r('Kalaburagi', 'Kalaburagi APMC', 'Tur (Arhar/Red Gram)', 9500, 11200, 10300),
        _r('Kalaburagi', 'Kalaburagi APMC', 'Bengal Gram (Chana)', 5200, 5900, 5550),
        _r('Hubballi-Dharwad', 'Hubballi APMC', 'Cotton', 6800, 7600, 7200),
        _r('Hubballi-Dharwad', 'Amaragol Market', 'Groundnut', 5800, 6600, 6200),
        _r('Mangaluru (D.K.)', 'Mangaluru APMC', 'Arecanut', 38000, 45000, 41500),
        _r('Mangaluru (D.K.)', 'Mangaluru APMC', 'Coconut', 2800, 3600, 3200),
        _r('Ballari', 'Ballari APMC', 'Maize', 1950, 2250, 2100),
        _r('Ballari', 'Ballari APMC', 'Sunflower', 5800, 6500, 6150),
        _r('Davanagere', 'Davanagere APMC', 'Maize', 1900, 2200, 2050),
        _r('Davanagere', 'Davanagere APMC', 'Areca nut', 37000, 44000, 40500),
        _r('Shivamogga', 'Shivamogga APMC', 'Arecanut', 39000, 46000, 42500),
        _r('Shivamogga', 'Shivamogga APMC', 'Paddy (Sona Masuri)', 2000, 2300, 2150),
        _r('Tumakuru', 'Tumakuru APMC', 'Coconut', 2900, 3700, 3300),
        _r('Tumakuru', 'Tumakuru APMC', 'Ragi (Finger Millet)', 3150, 3750, 3450),
        _r('Raichur', 'Raichur APMC', 'Paddy (Sona Masuri)', 1980, 2280, 2130),
        _r('Raichur', 'Raichur APMC', 'Cotton', 6700, 7500, 7100),
        _r('Bidar', 'Bidar APMC', 'Soybean', 4100, 4700, 4400),
        _r('Bidar', 'Bidar APMC', 'Tur (Arhar/Red Gram)', 9300, 11000, 10100),
        _r('Hassan', 'Hassan APMC', 'Coffee (Arabica)', 22000, 26000, 24000),
        _r('Hassan', 'Hassan APMC', 'Areca nut', 38500, 45500, 42000),
        _r('Chitradurga', 'Chitradurga APMC', 'Groundnut', 5700, 6500, 6100),
        _r('Chitradurga', 'Chitradurga APMC', 'Onion', 950, 1750, 1350),
        _r('Kolar', 'Kolar APMC', 'Tomato', 650, 1450, 1100),
        _r('Kolar', 'Kolar APMC', 'Mango', 2500, 4200, 3300),
        _r('Udupi', 'Udupi APMC', 'Coconut', 3000, 3800, 3400),
        _r('Udupi', 'Udupi APMC', 'Arecanut', 39500, 46500, 43000),
        _r('Chikkamagaluru', 'Chikkamagaluru APMC', 'Coffee (Robusta)', 16000, 19500, 17800),
        _r('Chikkamagaluru', 'Chikkamagaluru APMC', 'Pepper', 55000, 64000, 59500),
        _r('Bagalkot', 'Bagalkot APMC', 'Cotton', 6900, 7700, 7300),
        _r('Bagalkot', 'Jamkhandi Market', 'Sugarcane', 285, 340, 310),
        _r('Vijayapura', 'Vijayapura APMC', 'Grapes', 4000, 6500, 5200),
        _r('Vijayapura', 'Vijayapura APMC', 'Bengal Gram (Chana)', 5100, 5800, 5450),
        _r('Koppal', 'Koppal APMC', 'Paddy (Sona Masuri)', 2000, 2300, 2150),
        _r('Haveri', 'Haveri APMC', 'Maize', 1920, 2220, 2070),
        _r('Haveri', 'Haveri APMC', 'Cotton', 6850, 7650, 7250),
        _r('Gadag', 'Gadag APMC', 'Cotton', 6800, 7600, 7200),
        _r('Yadgir', 'Yadgir APMC', 'Tur (Arhar/Red Gram)', 9400, 11100, 10250),
        _r('Chikkaballapur', 'Chikkaballapur APMC', 'Tomato', 700, 1500, 1150),
        _r('Chikkaballapur', 'Chikkaballapur APMC', 'Mango', 2600, 4300, 3450),
        _r('Ramanagara', 'Ramanagara APMC', 'Mulberry (Silk Cocoon)', 45000, 58000, 51500),
        _r('Kodagu', 'Madikeri Market', 'Coffee (Arabica)', 21500, 25500, 23500),
        _r('Kodagu', 'Madikeri Market', 'Pepper', 54000, 63000, 58500),
        _r('Uttara Kannada', 'Sirsi APMC', 'Arecanut', 40000, 47000, 43500),
        _r('Chamarajanagar', 'Chamarajanagar APMC', 'Turmeric', 7000, 8600, 7800),
        _r('Dakshina Kannada', 'Puttur Market', 'Arecanut', 38800, 45800, 42300),
        _r('Vijayanagara', 'Hosapete APMC', 'Maize', 1900, 2250, 2075),
        _r('Vijayanagara', 'Hospet APMC', 'Paddy (Sona Masuri)', 1980, 2320, 2150),
        _r('Vijayanagara', 'Hosapete APMC', 'Sunflower', 5600, 6500, 6050),
        _r('Bengaluru Rural', 'Doddaballapur APMC', 'Ragi (Finger Millet)', 3000, 3650, 3325),
        _r('Bengaluru Rural', 'Devanahalli Market', 'Tomato', 700, 1550, 1125),
        _r('Bengaluru Rural', 'Nelamangala Market', 'Groundnut', 5600, 6500, 6050),
      ];

  static ApmcRecord _r(String district, String market, String commodity, num min, num max, num modal) {
    return ApmcRecord(
      state: 'Karnataka',
      district: district,
      market: market,
      commodity: commodity,
      minPrice: min.toString(),
      maxPrice: max.toString(),
      modalPrice: modal.toString(),
    );
  }
}
