const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

const sampleProducts = [
  // 1. Cricket Equipment
  {
    name: 'SS Master 7000 English Willow Cricket Bat',
    slug: 'ss-master-7000-cricket-bat',
    category: 'Cricket',
    brand: 'SS Ton',
    sku: 'SS-BAT-7000',
    price: 6499,
    originalPrice: 8999,
    discountPercentage: 28,
    stock: 24,
    imageUrl: 'https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?auto=format&fit=crop&w=800&q=80',
    ],
    description: 'Handcrafted Grade 1 air-dried English Willow cricket bat with huge contoured edges, lightweight pickup, and multi-piece cane handle for maximum shock absorption.',
    specifications: {
      'Willow Grade': 'Grade 1 English Willow',
      'Weight': '1160 - 1190 grams',
      'Sweet Spot': 'Mid to Low',
      'Grip Type': 'Chevron Scale Texture',
      'Warranty': '1 Year Manufacturer Warranty'
    },
    variants: [
      { id: 'v_sh', name: 'Short Handle (SH)', sku: 'SS-BAT-7000-SH', attributes: { Size: 'Short Handle' }, price: 6499, stock: 18, isAvailable: true },
      { id: 'v_lh', name: 'Long Handle (LH)', sku: 'SS-BAT-7000-LH', attributes: { Size: 'Long Handle' }, price: 6799, stock: 6, isAvailable: true },
    ],
    warrantyMonths: 12,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Cricket Pro Store',
    rating: 4.9,
    reviewCount: 38,
    status: 'ACTIVE',
  },
  {
    name: 'SG Club Leather Cricket Ball (Box of 4)',
    slug: 'sg-club-leather-cricket-ball',
    category: 'Cricket',
    brand: 'SG',
    sku: 'SG-BALL-4PK',
    price: 1850,
    originalPrice: 2400,
    discountPercentage: 23,
    stock: 50,
    imageUrl: 'https://images.unsplash.com/photo-1587385789097-0197a7fbd179?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1587385789097-0197a7fbd179?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Four-piece alum tanned high-grade leather ball with Portuguese cork center, linen wound core, and wax-finished seam for superior durability in club matches.',
    specifications: {
      'Material': 'Alum-tanned genuine leather',
      'Construction': '4-Piece',
      'Center': 'Portuguese pure cork',
      'Pack Size': '4 Balls',
      'Color': 'Cherry Red'
    },
    variants: [
      { id: 'v_red', name: 'Red', sku: 'SG-BALL-RED', attributes: { Color: 'Red' }, price: 1850, stock: 35, isAvailable: true },
      { id: 'v_white', name: 'White', sku: 'SG-BALL-WHT', attributes: { Color: 'White' }, price: 1950, stock: 15, isAvailable: true },
    ],
    warrantyMonths: 3,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Cricket Pro Store',
    rating: 4.7,
    reviewCount: 29,
    status: 'ACTIVE',
  },

  // 2. Football Equipment
  {
    name: 'Nivia Premier League FIFA Pro Match Football',
    slug: 'nivia-premier-league-football',
    category: 'Football',
    brand: 'Nivia',
    sku: 'NIV-FB-PRO5',
    price: 1399,
    originalPrice: 1999,
    discountPercentage: 30,
    stock: 40,
    imageUrl: 'https://images.unsplash.com/photo-1511886929837-354d827aae26?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1511886929837-354d827aae26?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'FIFA Quality certified thermally bonded 32-panel match ball with micro-textured PU outer cover for zero water absorption, laser trajectory, and true rebound.',
    specifications: {
      'Size': 'Official Size 5',
      'Panel Construction': '32 Thermally Bonded Panels',
      'Cover Material': 'Micro-Textured Composite PU',
      'Bladder': 'Reinforced Air-Lock Butyl Bladder'
    },
    variants: [
      { id: 'v_s5', name: 'Size 5 (Official)', sku: 'NIV-FB-S5', attributes: { Size: 'Size 5' }, price: 1399, stock: 30, isAvailable: true },
      { id: 'v_s4', name: 'Size 4 (Youth)', sku: 'NIV-FB-S4', attributes: { Size: 'Size 4' }, price: 1249, stock: 10, isAvailable: true },
    ],
    warrantyMonths: 6,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Sports Official',
    rating: 4.8,
    reviewCount: 45,
    status: 'ACTIVE',
  },
  {
    name: 'Puma Ultra Grip 1 Professional Goalkeeper Gloves',
    slug: 'puma-ultra-grip-gloves',
    category: 'Football',
    brand: 'Puma',
    sku: 'PUM-GK-GLV',
    price: 2499,
    originalPrice: 3499,
    discountPercentage: 28,
    stock: 25,
    imageUrl: 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80'
    ],
    description: '4mm Superior Grip latex palm providing ultimate grip in both wet and dry playing conditions. Features embossed latex backhand and full-length elastic wrist wrap.',
    specifications: {
      'Palm Latex': '4mm German Superior Grip',
      'Cut': 'Negative Cut',
      'Backhand': 'Latex with Airprene Body',
      'Wrist Closure': 'Full Wrap Wristband'
    },
    variants: [
      { id: 'v_g8', name: 'Size 8', sku: 'PUM-GK-8', attributes: { Size: 'Size 8' }, price: 2499, stock: 8, isAvailable: true },
      { id: 'v_g9', name: 'Size 9', sku: 'PUM-GK-9', attributes: { Size: 'Size 9' }, price: 2499, stock: 12, isAvailable: true },
      { id: 'v_g10', name: 'Size 10', sku: 'PUM-GK-10', attributes: { Size: 'Size 10' }, price: 2499, stock: 5, isAvailable: true },
    ],
    warrantyMonths: 3,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Sports Official',
    rating: 4.7,
    reviewCount: 19,
    status: 'ACTIVE',
  },

  // 3. Badminton & Tennis
  {
    name: 'Yonex Astrox 99 Pro Carbon Badminton Racket',
    slug: 'yonex-astrox-99-pro',
    category: 'Badminton',
    brand: 'Yonex',
    sku: 'YNX-AX99-PRO',
    price: 7999,
    originalPrice: 10999,
    discountPercentage: 27,
    stock: 20,
    imageUrl: 'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1613918108466-292b78a8ef95?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Designed in Japan with Rotational Generator System and Namd graphite for explosive power smashes. Preferred weapon of international championship players.',
    specifications: {
      'Flex': 'Extra Stiff',
      'Frame': 'HM Graphite + Namd + Tungsten',
      'Shaft': 'HM Graphite + Namd',
      'Weight/Grip': '4U (Avg. 83g) G5',
      'Max String Tension': '28 lbs'
    },
    variants: [
      { id: 'v_4u', name: '4U (83g) G5', sku: 'YNX-AX99-4U', attributes: { Weight: '4U (83g)' }, price: 7999, stock: 14, isAvailable: true },
      { id: 'v_3u', name: '3U (88g) G4', sku: 'YNX-AX99-3U', attributes: { Weight: '3U (88g)' }, price: 8199, stock: 6, isAvailable: true },
    ],
    warrantyMonths: 12,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Racket Hub',
    rating: 4.9,
    reviewCount: 52,
    status: 'ACTIVE',
  },
  {
    name: 'Yonex Aerosensa 30 Feather Shuttlecock (Tube of 12)',
    slug: 'yonex-aerosensa-30-shuttlecock',
    category: 'Badminton',
    brand: 'Yonex',
    sku: 'YNX-AS30-12',
    price: 2150,
    originalPrice: 2800,
    discountPercentage: 23,
    stock: 60,
    imageUrl: 'https://images.unsplash.com/photo-1613918108466-292b78a8ef95?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1613918108466-292b78a8ef95?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Tour-grade 100% natural duck feathers with 100% solid cork head for consistent flight stability and unmatched smash response.',
    specifications: {
      'Feather Material': 'Duck Feather Grade A',
      'Base': '100% Solid Natural Cork',
      'Speed': 'Speed 77 (Ideal for standard temp)',
      'Quantity': '12 Shuttles per tube'
    },
    variants: [
      { id: 'v_sp77', name: 'Speed 77', sku: 'YNX-AS30-S77', attributes: { Speed: 'Speed 77' }, price: 2150, stock: 45, isAvailable: true },
      { id: 'v_sp78', name: 'Speed 78', sku: 'YNX-AS30-S78', attributes: { Speed: 'Speed 78' }, price: 2150, stock: 15, isAvailable: true },
    ],
    warrantyMonths: 1,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Racket Hub',
    rating: 4.8,
    reviewCount: 34,
    status: 'ACTIVE',
  },

  // 4. Sports Shoes & Footwear
  {
    name: 'Nike Zoom Pegasus Pro High-Performance Running Shoes',
    slug: 'nike-zoom-pegasus-pro-running-shoes',
    category: 'Sports Shoes',
    brand: 'Nike',
    sku: 'NKE-PEG-PRO',
    price: 4999,
    originalPrice: 7999,
    discountPercentage: 37,
    stock: 35,
    imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1551107696-a4b085a6d91a?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Engineered mesh upper with responsive Nike React foam cushioning and dual Zoom Air units for effortless energy return on tracks, turf, and asphalt.',
    specifications: {
      'Cushioning': 'Nike React Foam + Zoom Air',
      'Upper Material': 'Engineered Breathable Mesh',
      'Outsole': 'Waffle-inspired High-Traction Rubber',
      'Arch Support': 'Neutral'
    },
    variants: [
      { id: 'v_uk7', name: 'UK 7', sku: 'NKE-PEG-UK7', attributes: { Size: 'UK 7', Color: 'Crimson Red' }, price: 4999, stock: 8, isAvailable: true },
      { id: 'v_uk8', name: 'UK 8', sku: 'NKE-PEG-UK8', attributes: { Size: 'UK 8', Color: 'Crimson Red' }, price: 4999, stock: 12, isAvailable: true },
      { id: 'v_uk9', name: 'UK 9', sku: 'NKE-PEG-UK9', attributes: { Size: 'UK 9', Color: 'Crimson Red' }, price: 4999, stock: 10, isAvailable: true },
      { id: 'v_uk10', name: 'UK 10', sku: 'NKE-PEG-UK10', attributes: { Size: 'UK 10', Color: 'Crimson Red' }, price: 4999, stock: 5, isAvailable: true },
    ],
    warrantyMonths: 6,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Footwear Hub',
    rating: 4.9,
    reviewCount: 68,
    status: 'ACTIVE',
  },

  // 5. Jerseys & Sportswear
  {
    name: 'India Official Dry-Fit Cricket Fan Jersey 2026',
    slug: 'india-official-cricket-jersey-2026',
    category: 'Jerseys & Sportswear',
    brand: 'Playxera Sportswear',
    sku: 'PLX-JRS-IND26',
    price: 1199,
    originalPrice: 1999,
    discountPercentage: 40,
    stock: 55,
    imageUrl: 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?auto=format&fit=crop&w=800&q=80'
    ],
    description: '100% recycled micro-polyester athletic jersey engineered with anti-odor sweat-wicking technology, ribbed collar, and heat-pressed national crest.',
    specifications: {
      'Fabric': '100% Recycled Polyester (Dry-FIT)',
      'Fit': 'Athletic Slim Fit',
      'Wash Care': 'Machine wash cold, gentle cycle',
      'Features': 'Anti-bacterial, Quick-drying, Anti-static'
    },
    variants: [
      { id: 'v_s', name: 'Small (S)', sku: 'PLX-JRS-S', attributes: { Size: 'S' }, price: 1199, stock: 12, isAvailable: true },
      { id: 'v_m', name: 'Medium (M)', sku: 'PLX-JRS-M', attributes: { Size: 'M' }, price: 1199, stock: 20, isAvailable: true },
      { id: 'v_l', name: 'Large (L)', sku: 'PLX-JRS-L', attributes: { Size: 'L' }, price: 1199, stock: 15, isAvailable: true },
      { id: 'v_xl', name: 'Extra Large (XL)', sku: 'PLX-JRS-XL', attributes: { Size: 'XL' }, price: 1199, stock: 8, isAvailable: true },
    ],
    warrantyMonths: 3,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Official Store',
    rating: 4.8,
    reviewCount: 41,
    status: 'ACTIVE',
  },

  // 6. Gym & Fitness Equipment
  {
    name: 'Rubber Encased Hex Dumbbells (Pair of 10 KG)',
    slug: 'rubber-encased-hex-dumbbells-10kg',
    category: 'Gym & Fitness',
    brand: 'Playxera Fit',
    sku: 'PLX-HEX-10KG',
    price: 2999,
    originalPrice: 4500,
    discountPercentage: 33,
    stock: 25,
    imageUrl: 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Cast iron core encased in heavy-duty virgin rubber with anti-roll hexagonal design and knurled ergonomic chrome handles for maximum grip safety.',
    specifications: {
      'Weight': '10 KG each (Total 20 KG Pair)',
      'Handle': 'Ergonomic Chrome Knurled Steel',
      'Coating': 'Virgin Low-Odor Rubber',
      'Design': 'Anti-Roll Hexagonal'
    },
    variants: [
      { id: 'v_10kg', name: '10 KG Pair', sku: 'PLX-DMB-10', attributes: { Weight: '10 KG Pair' }, price: 2999, stock: 15, isAvailable: true },
      { id: 'v_15kg', name: '15 KG Pair', sku: 'PLX-DMB-15', attributes: { Weight: '15 KG Pair' }, price: 4299, stock: 10, isAvailable: true },
    ],
    warrantyMonths: 24,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Fitness Direct',
    rating: 4.9,
    reviewCount: 31,
    status: 'ACTIVE',
  },
  {
    name: 'Eco-Friendly TPE Anti-Skid Yoga & Workout Mat (8mm)',
    slug: 'eco-friendly-anti-skid-yoga-mat',
    category: 'Gym & Fitness',
    brand: 'Playxera Fit',
    sku: 'PLX-YOGA-8MM',
    price: 899,
    originalPrice: 1599,
    discountPercentage: 44,
    stock: 45,
    imageUrl: 'https://images.unsplash.com/photo-1545205597-3d9d02c29597?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1545205597-3d9d02c29597?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'High-density closed-cell TPE material with dual-sided non-slip texture, posture alignment guides, and carrying strap included.',
    specifications: {
      'Thickness': '8mm High Density Cushion',
      'Dimensions': '183 cm x 61 cm (6ft x 2ft)',
      'Material': '100% Recyclable TPE (PVC-Free)',
      'Includes': 'Carry strap & breathable mesh bag'
    },
    variants: [
      { id: 'v_teal', name: 'Teal Blue', sku: 'PLX-MAT-TEL', attributes: { Color: 'Teal Blue' }, price: 899, stock: 25, isAvailable: true },
      { id: 'v_purple', name: 'Midnight Purple', sku: 'PLX-MAT-PUR', attributes: { Color: 'Midnight Purple' }, price: 899, stock: 20, isAvailable: true },
    ],
    warrantyMonths: 12,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Fitness Direct',
    rating: 4.7,
    reviewCount: 56,
    status: 'ACTIVE',
  },

  // 7. Sports Bags & Accessories
  {
    name: 'Playxera Pro Gear 45L Water-Resistant Sports Duffle Bag',
    slug: 'playxera-pro-gear-duffle-bag-45l',
    category: 'Bags & Accessories',
    brand: 'Playxera',
    sku: 'PLX-BAG-45L',
    price: 1499,
    originalPrice: 2499,
    discountPercentage: 40,
    stock: 35,
    imageUrl: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Waterproof 900D Oxford fabric sport bag with dedicated ventilated shoe compartment, wet pocket for towels/swimwear, and padded shoulder strap.',
    specifications: {
      'Capacity': '45 Litres',
      'Material': '900D Water-Repellent Oxford Polyester',
      'Compartments': 'Main chamber + Shoe tunnel + Wet pocket + 3 Zipper slots',
      'Color': 'Obsidian Black / Sport Green'
    },
    variants: [
      { id: 'v_blk', name: 'Obsidian Black', sku: 'PLX-BAG-BLK', attributes: { Color: 'Obsidian Black' }, price: 1499, stock: 22, isAvailable: true },
      { id: 'v_nvy', name: 'Navy Blue', sku: 'PLX-BAG-NVY', attributes: { Color: 'Navy Blue' }, price: 1499, stock: 13, isAvailable: true },
    ],
    warrantyMonths: 12,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Official Store',
    rating: 4.8,
    reviewCount: 27,
    status: 'ACTIVE',
  },

  // 8. Protective Gear
  {
    name: 'Playxera Elite Knee Compression Sleeve (Pair)',
    slug: 'playxera-elite-knee-compression-sleeve',
    category: 'Protective Gear',
    brand: 'Playxera Pro',
    sku: 'PLX-KNEE-PAIR',
    price: 799,
    originalPrice: 1299,
    discountPercentage: 38,
    stock: 50,
    imageUrl: 'https://images.unsplash.com/photo-1584824486509-112e4181ff6b?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1584824486509-112e4181ff6b?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Medical-grade 3D circular knit with silicone anti-slip grip and gel patella support. Reduces joint pressure, meniscus strain, and accelerates recovery.',
    specifications: {
      'Compression': '20-30 mmHg Gradient Compression',
      'Material': 'Spandex, Nylon & Silicone Gel',
      'Suitable For': 'Running, Basketball, Cricket, Weightlifting'
    },
    variants: [
      { id: 'v_m_kn', name: 'Medium (M)', sku: 'PLX-KN-M', attributes: { Size: 'M' }, price: 799, stock: 20, isAvailable: true },
      { id: 'v_l_kn', name: 'Large (L)', sku: 'PLX-KN-L', attributes: { Size: 'L' }, price: 799, stock: 22, isAvailable: true },
      { id: 'v_xl_kn', name: 'Extra Large (XL)', sku: 'PLX-KN-XL', attributes: { Size: 'XL' }, price: 799, stock: 8, isAvailable: true },
    ],
    warrantyMonths: 6,
    returnWindowDays: 7,
    isReturnable: true,
    sellerName: 'Playxera Medical & Protection',
    rating: 4.9,
    reviewCount: 63,
    status: 'ACTIVE',
  }
];

async function seed() {
  console.log(`Seeding ${sampleProducts.length} rich sports products...`);
  let count = 0;
  for (const p of sampleProducts) {
    await prisma.product.upsert({
      where: { slug: p.slug },
      update: {
        name: p.name,
        category: p.category,
        brand: p.brand,
        sku: p.sku,
        price: p.price,
        originalPrice: p.originalPrice,
        discountPercentage: p.discountPercentage,
        stock: p.stock,
        imageUrl: p.imageUrl,
        images: p.images,
        description: p.description,
        specifications: p.specifications,
        variants: p.variants,
        warrantyMonths: p.warrantyMonths,
        returnWindowDays: p.returnWindowDays,
        isReturnable: p.isReturnable,
        sellerName: p.sellerName,
        rating: p.rating,
        reviewCount: p.reviewCount,
        status: p.status,
      },
      create: p,
    });
    count++;
  }
  console.log(`Successfully seeded ${count} products in database!`);
  process.exit(0);
}

seed().catch((err) => {
  console.error('Failed seeding products:', err);
  process.exit(1);
});
