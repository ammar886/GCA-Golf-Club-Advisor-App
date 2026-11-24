import 'package:flutter/material.dart';

class ClubBrandAsset {
  const ClubBrandAsset(this.assetPath, {this.fit = BoxFit.cover});

  final String assetPath;
  final BoxFit fit;
}

/// Shared catalog of golf club brands and their local asset logos.
class ClubBrandCatalog {
  ClubBrandCatalog._();

  static const List<String> dropdownOptions = [
    'TAYLORMADE',
    'TITLEIST',
    'PING',
    'ODYSSEY',
    'COBRA GOLF',
    'CALLAWAY GOLF',
    'WILSON',
    'BENROSS',
    'MIZUNO GOLF',
    'BETTINARD',
    'TOUR EDGE',
    'FAZER',
    'CLEVELAND GOLF',
    'RIFE',
    'LA GOLF',
    'SRIXON',
    'INDI GOLF',
    'MACGREGOR',
    'SKYMAX',
    'LAB GOLF',
    'ELEVEN',
  ];

  static const Map<String, ClubBrandAsset> brandAssets = {
    'TAYLORMADE': ClubBrandAsset('assets/images/TAYLORMADW.jpeg'),
    'TITLEIST': ClubBrandAsset('assets/images/TITLEIST.jpeg'),
    'PING': ClubBrandAsset('assets/images/PING.jpeg'),
    'ODYSSEY': ClubBrandAsset('assets/images/ODYSSEY.jpeg'),
    'COBRA GOLF':
        ClubBrandAsset('assets/images/COBRA.jpeg', fit: BoxFit.contain),
    'CALLAWAY GOLF':
        ClubBrandAsset('assets/images/CALAWAY.jpeg', fit: BoxFit.contain),
    'WILSON': ClubBrandAsset('assets/images/WILSON.jpeg'),
    'BENROSS': ClubBrandAsset('assets/images/BENROSS.jpeg'),
    'MIZUNO GOLF':
        ClubBrandAsset('assets/images/MIZUNO.jpeg', fit: BoxFit.contain),
    'BETTINARD':
        ClubBrandAsset('assets/images/B_HEX.jpeg', fit: BoxFit.contain),
    'TOUR EDGE': ClubBrandAsset('assets/images/TE.jpeg', fit: BoxFit.contain),
    'FAZER': ClubBrandAsset('assets/images/FAZER.jpeg'),
    'CLEVELAND GOLF': ClubBrandAsset(
        'assets/images/CleveLandGolf.jpeg', fit: BoxFit.contain),
    'RIFE': ClubBrandAsset('assets/images/RIFE.jpeg'),
    'LA GOLF': ClubBrandAsset('assets/images/LAgolf.jpeg'),
    'SRIXON': ClubBrandAsset('assets/images/SRIXON.jpeg'),
    'INDI GOLF':
        ClubBrandAsset('assets/images/IndiGolf.jpeg', fit: BoxFit.contain),
    'MACGREGOR': ClubBrandAsset('assets/images/MacGregor.jpeg'),
    'SKYMAX': ClubBrandAsset(
      'assets/images/WhatsApp_Image_2026-09-12_at_1.40.35_AM.jpeg',
      fit: BoxFit.contain,
    ),
    'LAB GOLF': ClubBrandAsset(
      'assets/images/WhatsApp_Image_2026-09-12_at_1.40.32_AM.jpeg',
      fit: BoxFit.contain,
    ),
    'ELEVEN':
        ClubBrandAsset('assets/images/ELEVEN.jpg', fit: BoxFit.contain),
  };

  static ClubBrandAsset? assetForBrand(String? brand) {
    if (brand == null) return null;
    final normalized = brand.trim().toUpperCase();
    return brandAssets[normalized];
  }
}
