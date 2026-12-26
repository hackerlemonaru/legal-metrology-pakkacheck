/// Packaged Commodity Product Entity
class Product {
  final String id;
  final String gtin;
  final String productName;
  final String genericName;
  final String sku;
  final String category;
  final double declaredNetQuantityValue;
  final String declaredNetQuantityUnit;
  final double nominalPdpAreaCm2;
  final double mrpInr;
  final String manufacturerName;
  final String manufacturerAddress;
  final String pinCode;
  final bool isImported;
  final String? countryOfOrigin;
  final bool hasPreviousViolations;
  final int previousViolationCount;

  const Product({
    required this.id,
    required this.gtin,
    required this.productName,
    required this.genericName,
    required this.sku,
    required this.category,
    required this.declaredNetQuantityValue,
    required this.declaredNetQuantityUnit,
    required this.nominalPdpAreaCm2,
    required this.mrpInr,
    required this.manufacturerName,
    required this.manufacturerAddress,
    required this.pinCode,
    this.isImported = false,
    this.countryOfOrigin,
    this.hasPreviousViolations = false,
    this.previousViolationCount = 0,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      gtin: json['gtin'] as String,
      productName: json['product_name'] as String,
      genericName: json['generic_name'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      category: json['category'] as String? ?? '',
      declaredNetQuantityValue: (json['declared_net_quantity_value'] as num?)?.toDouble() ?? 1.0,
      declaredNetQuantityUnit: json['declared_net_quantity_unit'] as String? ?? 'kg',
      nominalPdpAreaCm2: (json['nominal_pdp_area_cm2'] as num?)?.toDouble() ?? 180.0,
      mrpInr: (json['mrp_inr'] as num?)?.toDouble() ?? 0.0,
      manufacturerName: json['manufacturer_name'] as String? ?? '',
      manufacturerAddress: json['manufacturer_address'] as String? ?? '',
      pinCode: json['pin_code'] as String? ?? '',
      isImported: json['is_imported'] as bool? ?? false,
      countryOfOrigin: json['country_of_origin'] as String?,
      hasPreviousViolations: json['has_previous_violations'] as bool? ?? false,
      previousViolationCount: (json['previous_violation_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'gtin': gtin,
      'product_name': productName,
      'generic_name': genericName,
      'sku': sku,
      'category': category,
      'declared_net_quantity_value': declaredNetQuantityValue,
      'declared_net_quantity_unit': declaredNetQuantityUnit,
      'nominal_pdp_area_cm2': nominalPdpAreaCm2,
      'mrp_inr': mrpInr,
      'manufacturer_name': manufacturerName,
      'manufacturer_address': manufacturerAddress,
      'pin_code': pinCode,
      'is_imported': isImported,
      'country_of_origin': countryOfOrigin,
      'has_previous_violations': hasPreviousViolations,
      'previous_violation_count': previousViolationCount,
    };
  }

  /// Demo Product A — CLEAN / COMPLIANT (Aashirvaad Iodized Salt 1kg)
  factory Product.demoAashirvaadSalt() {
    return const Product(
      id: 'a1b2c3d4-0001-4000-8000-000000000001',
      gtin: '8901725016838',
      productName: 'AASHIRVAAD IODIZED SALT',
      genericName: 'Iodised Edible Salt',
      sku: 'AASH-SALT-1KG',
      category: 'Food / Edible Salt',
      declaredNetQuantityValue: 1.0,
      declaredNetQuantityUnit: 'kg',
      nominalPdpAreaCm2: 180.0,
      mrpInr: 28.00,
      manufacturerName: 'ITC Limited (Foods Division)',
      manufacturerAddress: 'Virginia House, 37 J.L. Nehru Road, Kolkata, West Bengal',
      pinCode: '700071',
      isImported: false,
      countryOfOrigin: 'India',
      hasPreviousViolations: false,
      previousViolationCount: 0,
    );
  }

  /// Demo Product B — INTENTIONAL VIOLATION (Uttam Sugar 1kg - Missing/Blackened MRP)
  factory Product.demoUttamSugar() {
    return const Product(
      id: 'a1b2c3d4-0002-4000-8000-000000000002',
      gtin: '8906008812190',
      productName: 'UTTAM SULPHURFREE SUGAR',
      genericName: 'Refined White Sugar',
      sku: 'UTTAM-SUGAR-1KG',
      category: 'Food / Sugar',
      declaredNetQuantityValue: 1.0,
      declaredNetQuantityUnit: 'kg',
      nominalPdpAreaCm2: 190.0,
      mrpInr: 60.00, // Reference registry price; scan observation detects missing MRP on physical pack
      manufacturerName: 'Uttam Sugar Mills Limited',
      manufacturerAddress: 'Village Libberheri, Roorkee, Haridwar, Uttarakhand',
      pinCode: '247667',
      isImported: false,
      countryOfOrigin: 'India',
      hasPreviousViolations: true,
      previousViolationCount: 2,
    );
  }

  /// Tata Salt Reference Product
  factory Product.demoTataSalt() {
    return const Product(
      id: 'a1b2c3d4-0003-4000-8000-000000000003',
      gtin: '8901030022180',
      productName: 'TATA SALT',
      genericName: 'Vacuum Evaporated Iodised Salt',
      sku: 'TS-1000G-PKT',
      category: 'Food / Edible Salt',
      declaredNetQuantityValue: 1.0,
      declaredNetQuantityUnit: 'kg',
      nominalPdpAreaCm2: 180.0,
      mrpInr: 28.00,
      manufacturerName: 'Tata Consumer Products Limited',
      manufacturerAddress: '1, Bishop Lefroy Road, Kolkata, West Bengal',
      pinCode: '700020',
      isImported: false,
      countryOfOrigin: 'India',
      hasPreviousViolations: false,
      previousViolationCount: 0,
    );
  }

  /// Demo Product D — Agropure Sooji 500 g (pre-fed compliant demo pack)
  factory Product.demoAgropureSooji() {
    return const Product(
      id: 'a1b2c3d4-0004-4000-8000-000000000004',
      gtin: '8906139071886',
      productName: 'AGROPURE SOOJI 500 g',
      genericName: 'Semolina (Sooji)',
      sku: 'AGRO-SOOJI-500G',
      category: 'Food / Semolina',
      declaredNetQuantityValue: 500.0,
      declaredNetQuantityUnit: 'g',
      nominalPdpAreaCm2: 228.0,
      mrpInr: 60.00,
      manufacturerName: 'GPA Foods Pvt. Ltd.',
      manufacturerAddress: '2262-2265, HSIIDC Food Park, Phase-II, Industrial Area, Rai, Sonipat, Haryana',
      pinCode: '131029',
      isImported: false,
      countryOfOrigin: 'India',
      hasPreviousViolations: false,
      previousViolationCount: 0,
    );
  }

  /// Demo Product E — Hari Dhan Jeera 100 g (pre-fed compliant demo pack)
  factory Product.demoHariDhanJeera() {
    return const Product(
      id: 'a1b2c3d4-0005-4000-8000-000000000005',
      gtin: '8908018077941',
      productName: 'HARI DHAN JEERA 100 g',
      genericName: 'Cumin Seeds (Jeera)',
      sku: 'HD-JEERA-100G',
      category: 'Food / Spices',
      declaredNetQuantityValue: 100.0,
      declaredNetQuantityUnit: 'g',
      nominalPdpAreaCm2: 170.0,
      mrpInr: 60.00,
      manufacturerName: 'Shivam Trading Company',
      manufacturerAddress: 'New Bus Stand Road, Hisar, Haryana - 125033',
      pinCode: '125033',
      isImported: false,
      countryOfOrigin: 'India',
      hasPreviousViolations: false,
      previousViolationCount: 0,
    );
  }

  /// Unassigned Commodity Placeholder (used for dynamic unscheduled barcode resolution)
  factory Product.unassignedPlaceholder({String gtin = 'BARCODE_PENDING'}) {
    return Product(
      id: 'prod-unassigned',
      gtin: gtin,
      productName: 'Unassigned Commodity',
      genericName: 'Packaged Retail Commodity',
      sku: 'SKU-PENDING',
      category: 'General FMCG',
      declaredNetQuantityValue: 1.0,
      declaredNetQuantityUnit: 'kg',
      nominalPdpAreaCm2: 180.0,
      mrpInr: 0.0,
      manufacturerName: 'Pending Identification',
      manufacturerAddress: 'Pending Identification',
      pinCode: '000000',
      isImported: false,
      countryOfOrigin: 'India',
      hasPreviousViolations: false,
      previousViolationCount: 0,
    );
  }
}
