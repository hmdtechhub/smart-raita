import '../models/product.dart';
import '../models/article.dart';
import '../models/post.dart';
import '../models/yojna.dart';

/// Local, offline-first seed content — mirrors the Firestore-seeded data
/// used by the original app (see seed/data/*.js in the source project) so
/// the app has a full, realistic catalog to browse without requiring any
/// backend setup. Swap this out for real Firestore/REST calls later by
/// changing only [ProductsProvider]/[ArticlesProvider]/[SocialProvider]'s
/// data source — the UI layer never talks to this class directly.
class MockDataService {
  MockDataService._();

  // ---------------------------------------------------------------------
  // Shop products (fertilizer | pestiside | machine | seed | tool)
  // ---------------------------------------------------------------------
  static List<Product> products() => _rawProducts.map(Product.fromJson).toList();

  static final List<Map<String, dynamic>> _rawProducts = [
  {
    'id': 'p001',
    'title': 'IFFCO Urea 46% N (50kg Bag)',
    'price': '266',
    'retailer': 'IFFCO Bazar',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p001.png'],
    'rating': 4.4,
    'type': 'fertilizer',
    'shortDesc': 'High nitrogen granular fertilizer for all major crops.',
    'longDesc': 'IFFCO Urea supplies readily available nitrogen (46% N) to boost vegetative growth, leaf development and overall crop yield. Suitable for cereals, pulses, oilseeds, vegetables and cash crops. Apply as basal or top dressing depending on crop stage.',
    'howtouse': 'Broadcast 1-2 bags per acre as top dressing, 25-30 days after sowing. Always apply on moist soil and avoid direct contact with seeds.',
    'delCharge': '60',
    'attributes': {'Pack Size': ['25kg', '50kg'], 'Brand': 'IFFCO', 'Nitrogen Content': '46%'},
  },
  {
    'id': 'p002',
    'title': 'DAP (Di-Ammonium Phosphate) 50kg',
    'price': '1350',
    'retailer': 'Krishi Kendra',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p002.png'],
    'rating': 4.6,
    'type': 'fertilizer',
    'shortDesc': 'Phosphorus-rich fertilizer ideal for root development.',
    'longDesc': 'DAP (18-46-0) provides both nitrogen and high phosphorus to encourage strong root systems and early plant vigour. Widely used as a basal fertilizer at the time of sowing for wheat, rice, cotton, sugarcane and vegetables.',
    'howtouse': 'Apply full dose at the time of sowing, placed 5cm below and beside the seed row for best root uptake.',
    'delCharge': '70',
    'attributes': {'Pack Size': ['25kg', '50kg'], 'Brand': 'Krishi Kendra'},
  },
  {
    'id': 'p003',
    'title': 'Vermicompost Organic Manure (40kg)',
    'price': '480',
    'retailer': 'GreenEarth Organics',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p003.png'],
    'rating': 4.7,
    'type': 'fertilizer',
    'shortDesc': '100% organic, chemical-free soil conditioner.',
    'longDesc': 'Prepared from earthworm castings, this vermicompost improves soil structure, water retention and microbial activity. Ideal for organic farming, kitchen gardens and nurseries.',
    'howtouse': 'Mix 2-3 kg per square meter into topsoil before planting, or use as top dressing every 30 days.',
    'delCharge': '50',
    'attributes': {'Pack Size': ['10kg', '40kg'], 'Type': 'Organic'},
  },
  {
    'id': 'p004',
    'title': 'NPK 19:19:19 Water Soluble Fertilizer (5kg)',
    'price': '650',
    'retailer': 'AgroMax',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p004.png'],
    'rating': 4.3,
    'type': 'fertilizer',
    'shortDesc': 'Balanced water-soluble NPK for fertigation & foliar spray.',
    'longDesc': 'A fully water-soluble balanced fertilizer suited for drip irrigation and foliar application, providing equal parts nitrogen, phosphorus and potassium for uniform crop growth.',
    'howtouse': 'Dissolve 3-5g per litre of water for foliar spray, or apply via drip at 2-3kg per acre every 15 days.',
    'delCharge': '55',
    'attributes': {'Pack Size': ['1kg', '5kg'], 'Brand': 'AgroMax'},
  },
  {
    'id': 'p005',
    'title': 'Imidacloprid 17.8% SL Insecticide (250ml)',
    'price': '320',
    'retailer': 'Bayer CropScience',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p005.png'],
    'rating': 4.2,
    'type': 'pestiside',
    'shortDesc': 'Systemic insecticide for sucking pests.',
    'longDesc': 'Effective against aphids, jassids, whiteflies and thrips on cotton, paddy, chilli and vegetables. Works systemically, protecting new plant growth from pest damage.',
    'howtouse': 'Mix 3-5ml per 10 litres of water and spray uniformly on foliage. Repeat after 15 days if needed. Use protective gear while spraying.',
    'delCharge': '40',
    'attributes': {'Pack Size': ['100ml', '250ml', '500ml'], 'Active Ingredient': 'Imidacloprid 17.8% SL'},
  },
  {
    'id': 'p006',
    'title': 'Mancozeb 75% WP Fungicide (500g)',
    'price': '280',
    'retailer': 'Krishi Kendra',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p006.png'],
    'rating': 4.1,
    'type': 'pestiside',
    'shortDesc': 'Broad-spectrum fungicide for blight & leaf spot.',
    'longDesc': 'Controls early and late blight, leaf spot, downy mildew and rust in potato, tomato, grapes and other crops. A protective contact fungicide, best applied before disease onset.',
    'howtouse': 'Mix 2-2.5g per litre of water. Spray at 10-15 day intervals, especially during humid weather.',
    'delCharge': '40',
    'attributes': {'Pack Size': ['250g', '500g', '1kg']},
  },
  {
    'id': 'p007',
    'title': 'Neem Oil Organic Pesticide (1L)',
    'price': '399',
    'retailer': 'GreenEarth Organics',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p007.png'],
    'rating': 4.6,
    'type': 'pestiside',
    'shortDesc': 'Cold-pressed neem oil, safe for organic farming.',
    'longDesc': 'A natural, biodegradable pest repellent effective against aphids, mites, whiteflies and mealybugs. Safe for use close to harvest and does not harm beneficial pollinators when used as directed.',
    'howtouse': 'Mix 30ml neem oil with 10ml mild soap solution per litre of water. Spray in early morning or evening.',
    'delCharge': '45',
    'attributes': {'Pack Size': ['500ml', '1L'], 'Type': 'Organic'},
  },
  {
    'id': 'p008',
    'title': 'Glyphosate 41% SL Weedicide (1L)',
    'price': '450',
    'retailer': 'AgroMax',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p008.png'],
    'rating': 4,
    'type': 'pestiside',
    'shortDesc': 'Non-selective systemic herbicide for weed control.',
    'longDesc': 'Effectively clears grasses and broadleaf weeds in non-crop areas, plantation borders and pre-sowing land preparation.',
    'howtouse': 'Mix 15-20ml per litre of water and spray directly on weed foliage on a dry, wind-free day.',
    'delCharge': '45',
    'attributes': {'Pack Size': ['500ml', '1L']},
  },
  {
    'id': 'p009',
    'title': 'Power Tiller 7HP Diesel',
    'price': '68000',
    'retailer': 'Mahindra Agri Equipment',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p009.png'],
    'rating': 4.5,
    'type': 'machine',
    'shortDesc': 'Compact diesel power tiller for small & medium farms.',
    'longDesc': 'A versatile 7HP diesel power tiller suited for ploughing, tilling and levelling small to medium land holdings. Fuel-efficient engine with rotary blades and adjustable tilling depth.',
    'howtouse': 'Available for purchase or seasonal booking. Contact retailer to schedule a demo and delivery/pickup slot.',
    'delCharge': '1500',
    'attributes': {'Available For': ['Purchase', 'Rental Booking'], 'Engine Power': '7 HP', 'Fuel Type': 'Diesel'},
  },
  {
    'id': 'p010',
    'title': 'Battery Operated Knapsack Sprayer (16L)',
    'price': '3200',
    'retailer': 'AgroMax',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p010.png'],
    'rating': 4.3,
    'type': 'machine',
    'shortDesc': 'Rechargeable backpack sprayer for pesticide/fertilizer application.',
    'longDesc': '16L capacity battery sprayer with adjustable nozzle, ideal for orchards, vegetable fields and greenhouses. Reduces manual effort compared to hand-pump sprayers.',
    'howtouse': 'Fully charge before use. Fill tank, select nozzle spray pattern and begin application at a steady walking pace.',
    'delCharge': '150',
    'attributes': {'Capacity': '16 Litres', 'Power Source': 'Rechargeable Battery'},
  },
  {
    'id': 'p011',
    'title': 'Mini Combine Harvester (Booking/Rental)',
    'price': '2500',
    'retailer': 'Custom Hiring Centre',
    'availability': 'Available for Booking',
    'imageUrl': ['asset:assets/images/products/p011.png'],
    'rating': 4.4,
    'type': 'machine',
    'shortDesc': 'Book a combine harvester by the day for paddy/wheat harvest.',
    'longDesc': 'On-demand harvester booking service for small and marginal farmers who don\'t own harvesting equipment. Operator included. Price shown is the per-day rental rate.',
    'howtouse': 'Select a date, confirm your field location and quantity of land (in acres) at checkout notes. Our operator will arrive on the scheduled date.',
    'delCharge': '0',
    'attributes': {'Booking Type': ['Per Day Rental'], 'Operator Included': 'Yes'},
  },
  {
    'id': 'p012',
    'title': 'Solar Water Pump 2HP',
    'price': '45000',
    'retailer': 'Mahindra Agri Equipment',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p012.png'],
    'rating': 4.5,
    'type': 'machine',
    'shortDesc': 'Off-grid solar-powered irrigation pump.',
    'longDesc': 'A 2HP solar submersible pump for reliable irrigation without electricity dependency. Reduces running costs and works well for borewells up to 150ft depth.',
    'howtouse': 'Available for purchase with free installation support. Contact retailer for a site survey before ordering.',
    'delCharge': '2000',
    'attributes': {'Available For': ['Purchase'], 'Power': '2 HP'},
  },
  {
    'id': 'p013',
    'title': 'Hybrid Tomato Seeds (Arka Rakshak) - 10g',
    'price': '180',
    'retailer': 'National Seeds Corporation',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p013.png'],
    'rating': 4.5,
    'type': 'seed',
    'shortDesc': 'High-yield, disease-resistant hybrid tomato variety.',
    'longDesc': 'Arka Rakshak is a determinate hybrid tomato resistant to bacterial wilt, early and late blight, and leaf curl virus. Fruits are firm, deep red and suited for both fresh market and processing.',
    'howtouse': 'Sow in nursery trays, transplant seedlings after 25-30 days at 60x45cm spacing.',
    'delCharge': '30',
    'attributes': {'Pack Size': ['5g', '10g', '50g'], 'Days to Maturity': '60-65 days'},
  },
  {
    'id': 'p014',
    'title': 'Paddy Seeds - Sona Masuri (5kg)',
    'price': '425',
    'retailer': 'Krishi Kendra',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p014.png'],
    'rating': 4.4,
    'type': 'seed',
    'shortDesc': 'Premium aromatic paddy variety, high market demand.',
    'longDesc': 'Sona Masuri is a lightweight, aromatic, medium-slender rice variety popular across South India, known for good yield and strong market price.',
    'howtouse': 'Soak seeds for 24 hours before sowing in a nursery bed. Transplant 20-25 day old seedlings.',
    'delCharge': '60',
    'attributes': {'Pack Size': ['5kg', '10kg', '25kg'], 'Duration': '135-140 days'},
  },
  {
    'id': 'p015',
    'title': 'Okra (Bhindi) Hybrid Seeds - 100g',
    'price': '150',
    'retailer': 'National Seeds Corporation',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p015.png'],
    'rating': 4.3,
    'type': 'seed',
    'shortDesc': 'Yellow vein mosaic virus resistant hybrid okra.',
    'longDesc': 'A high-yielding hybrid okra variety with dark green, tender pods and strong resistance to YVMV, suitable for both kharif and summer sowing.',
    'howtouse': 'Direct sow 2-3 seeds per hole at 45x30cm spacing. Thin to one healthy seedling per hole after germination.',
    'delCharge': '30',
    'attributes': {'Pack Size': ['50g', '100g'], 'Days to Maturity': '45-50 days'},
  },
  {
    'id': 'p016',
    'title': 'Maize Hybrid Seeds (5kg)',
    'price': '980',
    'retailer': 'AgroMax',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p016.png'],
    'rating': 4.2,
    'type': 'seed',
    'shortDesc': 'High-yield hybrid maize for grain & fodder.',
    'longDesc': 'A robust hybrid maize variety suitable for grain, poultry feed and fodder purposes, tolerant to common leaf blight.',
    'howtouse': 'Sow at 60x20cm spacing, 3-4cm depth. Apply basal fertilizer at sowing time.',
    'delCharge': '60',
    'attributes': {'Pack Size': ['2kg', '5kg'], 'Duration': '90-100 days'},
  },
  {
    'id': 'p017',
    'title': 'Manual Wheel Hoe Weeder',
    'price': '1450',
    'retailer': 'AgroMax',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p017.png'],
    'rating': 4.2,
    'type': 'tool',
    'shortDesc': 'Push-type manual weeder for row crops.',
    'longDesc': 'A lightweight, ergonomic wheel hoe that makes inter-row weeding faster and less strenuous than hand weeding. Adjustable blade depth for different soil types.',
    'howtouse': 'Push along crop rows keeping the blade just below the soil surface to cut weed roots.',
    'delCharge': '80',
    'attributes': {'Material': 'Mild Steel'},
  },
  {
    'id': 'p018',
    'title': 'Pruning Shears (Set of 2)',
    'price': '550',
    'retailer': 'GreenEarth Organics',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p018.png'],
    'rating': 4.6,
    'type': 'tool',
    'shortDesc': 'Sharp bypass pruners for orchard & garden maintenance.',
    'longDesc': 'High-carbon steel bypass pruning shears for clean cuts on branches up to 2cm thick. Includes one heavy-duty and one precision pair.',
    'howtouse': 'Sanitize blades between plants to prevent disease spread. Oil the pivot joint monthly.',
    'delCharge': '40',
    'attributes': {'Pack Size': ['Set of 2']},
  },
  {
    'id': 'p019',
    'title': 'Soil pH & Moisture Meter (3-in-1)',
    'price': '699',
    'retailer': 'Krishi Kendra',
    'availability': 'In Stock',
    'imageUrl': ['asset:assets/images/products/p019.png'],
    'rating': 4.1,
    'type': 'tool',
    'shortDesc': 'No-battery analog meter for pH, moisture & light.',
    'longDesc': 'A simple probe-based meter that helps decide irrigation timing and identify soil acidity/alkalinity issues without needing a lab test.',
    'howtouse': 'Insert probe 10cm into moist soil, wait 60 seconds, then read the corresponding dial.',
    'delCharge': '40',
    'attributes': {'Battery Required': 'No'},
  },  ];

  // ---------------------------------------------------------------------
  // Fruit articles (from seed/data/articles.js)
  // ---------------------------------------------------------------------
  static List<Article> fruitArticles() =>
      _rawFruitArticles.map((e) => Article.fromJson(e, category: 'fruit')).toList();

  static final List<Map<String, dynamic>> _rawFruitArticles = [
  {
    'title': 'Mango',
    'description': 'Mango is a tropical stone fruit prized for its sweet flavour and aroma. India is the world\'s largest producer, with varieties like Alphonso, Kesar and Dasheri grown widely across Maharashtra, Gujarat and Uttar Pradesh.',
    'process': 'Propagated mainly through grafting on to rootstock for faster, true-to-type fruiting. Grafted saplings begin bearing fruit within 3-4 years, compared to 6-8 years for seed-grown trees.',
    'soil': 'Deep, well-drained alluvial or laterite loam soil with pH 5.5-7.5.',
    'state': 'Maharashtra, Uttar Pradesh, Andhra Pradesh, Gujarat, Karnataka',
    'images': ['asset:assets/images/articles/mango.png'],
    'attributes': {'Temperature': '24°C - 30°C', 'Time': 'June - July (main harvest)', 'Weight': '150g - 300g per fruit', 'Vitamins': 'Vitamin A, C', 'Tree Height': '10 - 15 m', 'growthTime': '3-4 years to first fruiting'},
    'diseases': ['Anthracnose', 'Powdery Mildew', 'Mango Malformation', 'Fruit Fly Infestation'],
  },
  {
    'title': 'Banana',
    'description': 'Banana is a fast-growing, year-round fruit crop grown across tropical India. It\'s a major source of farmer income due to short crop duration and steady market demand.',
    'process': 'Propagated using tissue-culture plantlets or sword suckers for uniform growth and disease-free planting material.',
    'soil': 'Deep, fertile, well-drained loamy soil rich in organic matter, pH 6.5-7.5.',
    'state': 'Tamil Nadu, Maharashtra, Gujarat, Andhra Pradesh, Karnataka',
    'images': ['asset:assets/images/articles/banana.png'],
    'attributes': {'Temperature': '26°C - 30°C', 'Time': '10-12 months after planting', 'Weight': '100g - 150g per fruit', 'Vitamins': 'Vitamin B6, C, Potassium', 'Tree Height': '2 - 9 m', 'growthTime': '10-12 months'},
    'diseases': ['Panama Wilt', 'Sigatoka Leaf Spot', 'Bunchy Top Virus'],
  },
  {
    'title': 'Pomegranate',
    'description': 'Pomegranate is a hardy, drought-tolerant fruit crop increasingly popular for its high market value and long shelf life, well suited to semi-arid regions.',
    'process': 'Propagated through hardwood cuttings or air-layering (gootee) for true-to-type plants.',
    'soil': 'Well-drained sandy loam to medium black soil, pH 6.5-7.5. Tolerates mild salinity.',
    'state': 'Maharashtra, Karnataka, Gujarat, Andhra Pradesh, Rajasthan',
    'images': ['asset:assets/images/articles/pomegranate.png'],
    'attributes': {'Temperature': '25°C - 35°C', 'Time': '5-7 months after flowering', 'Weight': '200g - 350g per fruit', 'Vitamins': 'Vitamin C, K, Folate', 'Tree Height': '3 - 5 m', 'growthTime': '2-3 years to first fruiting'},
    'diseases': ['Bacterial Blight', 'Wilt', 'Fruit Borer', 'Fruit Spot'],
  },
  {
    'title': 'Papaya',
    'description': 'Papaya is a fast-maturing fruit crop that bears fruit within a year of planting, making it a favourite for quick returns among small and marginal farmers.',
    'process': 'Propagated by seed, sown directly in poly bags before transplanting.',
    'soil': 'Well-drained sandy loam soil rich in organic matter, pH 6.0-6.5.',
    'state': 'Andhra Pradesh, Karnataka, Gujarat, Maharashtra, West Bengal',
    'images': ['asset:assets/images/articles/papaya.png'],
    'attributes': {'Temperature': '22°C - 32°C', 'Time': '9-11 months after sowing', 'Weight': '1kg - 2.5kg per fruit', 'Vitamins': 'Vitamin A, C, Folate', 'Tree Height': '2 - 3 m', 'growthTime': '9-11 months'},
    'diseases': ['Papaya Ring Spot Virus', 'Powdery Mildew', 'Root Rot'],
  },
  {
    'title': 'Guava',
    'description': 'Guava is a hardy, high-yielding fruit tree that grows well even in marginal soils, valued for its high vitamin C content and long harvesting window.',
    'process': 'Propagated by air-layering, softwood grafting or seed for rootstock.',
    'soil': 'Wide soil adaptability; performs best in well-drained loamy soil, pH 6.0-7.5.',
    'state': 'Uttar Pradesh, Bihar, Madhya Pradesh, Karnataka, Maharashtra',
    'images': ['asset:assets/images/articles/guava.png'],
    'attributes': {'Temperature': '23°C - 28°C', 'Time': 'Twice a year (rainy & winter crop)', 'Weight': '100g - 250g per fruit', 'Vitamins': 'Vitamin C, A', 'Tree Height': '3 - 10 m', 'growthTime': '2-3 years to first fruiting'},
    'diseases': ['Wilt', 'Anthracnose', 'Fruit Fly', 'Canker'],
  },  ];

  // ---------------------------------------------------------------------
  // Machine articles (original app's "article_machines" collection had no
  // seed data supplied, so a small curated set is included here in the
  // same shape so the Machines tab isn't empty).
  // ---------------------------------------------------------------------
  static List<Article> machineArticles() =>
      _rawMachineArticles.map((e) => Article.fromJson(e, category: 'machine')).toList();

  static final List<Map<String, dynamic>> _rawMachineArticles = [
    {
      'title': 'Power Tiller',
      'description':
          'A power tiller is a compact, engine-driven implement used to plough, till and prepare soil for sowing on small and medium landholdings, replacing traditional bullock-drawn ploughs.',
      'process':
          'Attach the rotary blade assembly, start the engine, and walk behind the machine guiding it along the field in straight, overlapping passes at a steady pace.',
      'soil': 'Works well on most loamy and clay-loam soils; less effective on heavily waterlogged fields.',
      'state': 'Used nationwide, especially Punjab, Haryana, Uttar Pradesh, Karnataka, Tamil Nadu',
      'images': ['asset:assets/images/articles/power_tiller.png'],
      'attributes': {
        'Engine Power': '5 HP - 12 HP',
        'Fuel Type': 'Diesel / Petrol',
        'Working Width': '600 - 900 mm',
        'Best For': 'Small & medium farms',
      },
      'diseases': ['Check air filter every 50 hours', 'Change engine oil every 100 hours', 'Inspect blades for wear before each season'],
    },
    {
      'title': 'Combine Harvester',
      'description':
          'A combine harvester performs reaping, threshing and winnowing in a single pass, dramatically cutting the time and labour needed to harvest cereal crops like wheat and paddy.',
      'process':
          'The header cuts and feeds crop into the threshing drum, which separates grain from straw; cleaned grain is collected in a tank while straw/chaff is discharged behind the machine.',
      'soil': 'Best suited to flat, well-drained fields with minimal stones or waterlogging.',
      'state': 'Punjab, Haryana, Madhya Pradesh, Uttar Pradesh, Andhra Pradesh',
      'images': ['asset:assets/images/articles/combine_harvester.png'],
      'attributes': {
        'Type': 'Self-propelled / Tractor-mounted',
        'Ideal Crops': 'Wheat, Paddy, Soybean',
        'Booking': 'Available per-day via Custom Hiring Centres',
      },
      'diseases': ['Clean threshing drum after each field to avoid grain mixing', 'Sharpen cutter bar blades regularly', 'Check belts and chains before season start'],
    },
    {
      'title': 'Solar Water Pump',
      'description':
          'A solar-powered irrigation pump draws water from a borewell, canal or open well using energy from photovoltaic panels, removing dependency on grid electricity or diesel.',
      'process':
          'Solar panels convert sunlight to DC power, which drives the submersible or surface pump motor directly or through a controller; output scales with available sunlight through the day.',
      'soil': 'Not soil-dependent — chosen based on water source depth and required irrigation area.',
      'state': 'Widely subsidised nationwide under PM-KUSUM scheme',
      'images': ['asset:assets/images/articles/solar_water_pump.png'],
      'attributes': {
        'Capacity': '1 HP - 10 HP',
        'Power Source': 'Solar (off-grid)',
        'Subsidy': 'Available under PM-KUSUM',
      },
      'diseases': ['Clean panels monthly to maintain output', 'Check cable connections before monsoon', 'Avoid dry-running the pump'],
    },
    {
      'title': 'Knapsack Sprayer',
      'description':
          'A backpack-mounted sprayer used for applying pesticides, fungicides and foliar fertilizers evenly across crops, available in manual, battery and engine-powered variants.',
      'process':
          'Fill the tank with the diluted spray solution, pressurise (manually or via battery pump), and sweep the nozzle across foliage at a steady walking pace, maintaining consistent height.',
      'soil': 'Not soil-dependent — applicable across all crop and field types.',
      'state': 'Used nationwide across all farm sizes',
      'images': ['asset:assets/images/articles/knapsack_sprayer.png'],
      'attributes': {
        'Capacity': '12 - 20 Litres',
        'Power Source': 'Manual / Battery / Engine',
        'Best For': 'Orchards, vegetables, greenhouses',
      },
      'diseases': ['Rinse tank thoroughly after each use', 'Wear protective gear while spraying', 'Store away from direct sunlight'],
    },
  ];

  // ---------------------------------------------------------------------
  // Community feed seed posts (from seed/data/posts.js)
  // ---------------------------------------------------------------------
  static List<Post> seedPosts() {
    final now = DateTime.now();
    return _rawPosts.map((e) {
      final hoursAgo = (e['hoursAgo'] as num).toInt();
      return Post(
        id: e['id'] as String,
        name: e['name'] as String,
        userID: e['userID'] as String,
        title: e['title'] as String,
        description: e['description'] as String,
        uploadType: e['uploadType'] as String,
        imageUrl: (e['imageUrl'] as List).map((x) => x.toString()).toList(),
        timeStamp: now.subtract(Duration(hours: hoursAgo)),
        likes: (hoursAgo % 5) * 3 + 2,
      );
    }).toList();
  }

  static final List<Map<String, dynamic>> _rawPosts = [
  {
    'id': 'seed_post_1',
    'name': 'Ramesh Gowda',
    'userID': 'sample.ramesh@farmingapp.demo',
    'title': 'Great yield with drip irrigation this season',
    'description': 'Switched to drip irrigation for my tomato field 3 months ago and I\'m seeing much better fruit size with 30% less water usage. Happy to answer questions if anyone\'s considering the switch!',
    'uploadType': 'image',
    'imageUrl': ['asset:assets/images/community/drip_irrigation.png'],
    'hoursAgo': 3,
  },
  {
    'id': 'seed_post_2',
    'name': 'Lakshmi Devi',
    'userID': 'sample.lakshmi@farmingapp.demo',
    'title': 'Dealing with whitefly on brinjal — what\'s working for you?',
    'description': 'Whitefly infestation is getting bad on my brinjal crop this week. Tried neem oil spray but need something stronger. What\'s everyone using this season?',
    'uploadType': 'image',
    'imageUrl': ['asset:assets/images/community/whitefly_brinjal.png'],
    'hoursAgo': 9,
  },
  {
    'id': 'seed_post_3',
    'name': 'Suresh Patil',
    'userID': 'sample.suresh@farmingapp.demo',
    'title': 'Sona Masuri paddy — harvest photos from this week',
    'description': 'Finished harvesting 4 acres of Sona Masuri paddy. Good yield this year thanks to timely monsoon. Sharing some photos from the field.',
    'uploadType': 'image',
    'imageUrl': ['asset:assets/images/community/paddy_harvest.png'],
    'hoursAgo': 20,
  },
  {
    'id': 'seed_post_4',
    'name': 'Anjali Sharma',
    'userID': 'sample.anjali@farmingapp.demo',
    'title': 'Anyone tried vermicompost for chilli crop?',
    'description': 'Thinking of switching from chemical fertilizer to vermicompost for my chilli plants this season. Would love to hear from anyone with experience — did it affect yield or fruit size?',
    'uploadType': '',
    'imageUrl': [],
    'hoursAgo': 30,
  },
  {
    'id': 'seed_post_5',
    'name': 'Manoj Kumar',
    'userID': 'sample.manoj@farmingapp.demo',
    'title': 'Booked a mini harvester through the app — quick and easy!',
    'description': 'Just used the Machines section to book a mini combine harvester for next week\'s wheat harvest. Really convenient not having to arrange it through a middleman this time.',
    'uploadType': 'image',
    'imageUrl': ['asset:assets/images/community/combine_harvester.png'],
    'hoursAgo': 48,
  },
  {
    'id': 'seed_post_6',
    'name': 'Priya Reddy',
    'userID': 'sample.priya@farmingapp.demo',
    'title': 'First mango harvest from my 4-year-old Alphonso trees!',
    'description': 'So excited — my Alphonso mango trees gave their first proper harvest this year. The article on the app about grafting really helped me choose the right rootstock back when I planted them.',
    'uploadType': 'image',
    'imageUrl': ['asset:assets/images/community/mango_harvest.png'],
    'hoursAgo': 72,
  },  ];

  // ---------------------------------------------------------------------
  // Government schemes ("Krishi Yojna")
  // ---------------------------------------------------------------------
  static List<Yojna> yojnas() => _rawYojnas.map(Yojna.fromJson).toList();

  static final List<Map<String, dynamic>> _rawYojnas = [
    {
      'name': 'PM-KISAN (Pradhan Mantri Kisan Samman Nidhi)',
      'description':
          'An income support scheme providing direct cash transfers to landholding farmer families to help meet agricultural and household needs.',
      'eligibility': 'All landholding farmer families, subject to exclusion criteria for higher-income categories.',
      'benefits': '₹6,000 per year, paid in three equal instalments of ₹2,000 directly to bank accounts.',
      'howToApply': 'Register online at pmkisan.gov.in or through the local Common Service Centre (CSC) with land records and Aadhaar.',
      'ministry': 'Ministry of Agriculture & Farmers Welfare',
      'imageUrl': 'asset:assets/images/schemes/scheme_1.png',
    },
    {
      'name': 'Pradhan Mantri Fasal Bima Yojana (PMFBY)',
      'description':
          'A crop insurance scheme protecting farmers against yield losses from natural calamities, pests and diseases at a low premium.',
      'eligibility': 'All farmers growing notified crops in notified areas, including sharecroppers and tenant farmers.',
      'benefits': 'Low uniform premium (2% Kharif, 1.5% Rabi, 5% commercial/horticulture crops); balance subsidised by government.',
      'howToApply': 'Apply through banks, insurance companies, CSCs or the pmfby.gov.in portal before the cut-off date each season.',
      'ministry': 'Ministry of Agriculture & Farmers Welfare',
      'imageUrl': 'asset:assets/images/schemes/scheme_2.png',
    },
    {
      'name': 'Kisan Credit Card (KCC)',
      'description':
          'Provides farmers with timely access to short-term formal credit for crop production, post-harvest expenses and farm asset maintenance.',
      'eligibility': 'Farmers, tenant farmers, sharecroppers and self-help groups engaged in agriculture or allied activities.',
      'benefits': 'Flexible credit limit, low interest rate (with interest subvention), coverage for allied activities like dairy and fisheries.',
      'howToApply': 'Apply at any nationalised bank, cooperative bank or regional rural bank with land and identity documents.',
      'ministry': 'Ministry of Agriculture & Farmers Welfare / RBI',
      'imageUrl': 'asset:assets/images/schemes/scheme_3.png',
    },
    {
      'name': 'PM-KUSUM (Solar Pump & Grid-Connected Solar)',
      'description':
          'Promotes solarisation of agricultural pumps and installation of small solar power plants on farm land to reduce diesel/grid dependence.',
      'eligibility': 'Individual farmers, farmer groups, cooperatives, panchayats and water user associations.',
      'benefits': 'Up to 60% subsidy on solar pump cost, plus additional income potential from surplus solar power generation.',
      'howToApply': 'Apply through the state renewable energy development agency portal or nearest agriculture office.',
      'ministry': 'Ministry of New and Renewable Energy',
      'imageUrl': 'asset:assets/images/schemes/scheme_4.png',
    },
    {
      'name': 'Soil Health Card Scheme',
      'description':
          "Provides farmers with a report on their soil's nutrient status along with recommendations on the right dosage of nutrients to improve productivity.",
      'eligibility': 'All farmers; soil samples collected periodically from farm plots across the country.',
      'benefits': 'Free soil testing every 2 years with crop-wise fertilizer and nutrient recommendations.',
      'howToApply': 'Contact the local agriculture department or Krishi Vigyan Kendra to have soil samples collected and tested.',
      'ministry': 'Ministry of Agriculture & Farmers Welfare',
      'imageUrl': 'asset:assets/images/schemes/scheme_5.png',
    },
    {
      'name': 'National Mission on Natural Farming',
      'description':
          'Encourages chemical-free, natural farming practices to reduce input costs, improve soil health and promote sustainable agriculture.',
      'eligibility': 'All farmers willing to adopt natural/organic farming practices on part or all of their land.',
      'benefits': 'Training, certification support, and financial assistance for inputs like bio-fertilizers during the transition period.',
      'howToApply': 'Register through the state agriculture department or local Krishi Vigyan Kendra outreach programs.',
      'ministry': 'Ministry of Agriculture & Farmers Welfare',
      'imageUrl': 'asset:assets/images/schemes/scheme_6.png',
    },
  ];
}
