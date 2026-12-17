class CliMenuItem {
  final String id;
  final String name;
  final String gujaratiName;
  final String category;
  double makingCost;
  double sellingPrice;
  bool isJainAvailable;
  bool isAvailable;
  final String recipeEn;
  final String recipeGu;

  CliMenuItem({
    required this.id,
    required this.name,
    required this.gujaratiName,
    required this.category,
    required this.makingCost,
    required this.sellingPrice,
    this.isJainAvailable = false,
    this.isAvailable = true,
    required this.recipeEn,
    required this.recipeGu,
  });

  double get profit => sellingPrice - makingCost;
  double get marginPct => sellingPrice > 0 ? (profit / sellingPrice) * 100 : 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'makingCost': makingCost,
        'sellingPrice': sellingPrice,
        'isJainAvailable': isJainAvailable,
        'isAvailable': isAvailable,
      };
}

List<CliMenuItem> buildDefaultCatalog() => [
      CliMenuItem(
        id: 'm1',
        name: 'Surti Adrak-Elaichi Kulhad Chai',
        gujaratiName: 'સુરતી આદુ-એલચી કુલ્હડ ચા',
        category: 'Chai & Bun Maska',
        makingCost: 9,
        sellingPrice: 35,
        recipeEn:
            'Boil 90ml water + crushed ginger + 1 cardamom (1.5m). Add 1.5 tsp CTC tea + 2 tsp sugar (1m). Add 90ml Amul Gold milk, 2-3 boils, serve in warm kulhad.',
        recipeGu:
            '૯૦ ml પાણી + આદુ + એલચી ૧.૫ મિનિટ ઉકાળો. ૧.૫ ચમચી ચા + ૨ ચમચી ખાંડ ઉમેરો. ૯૦ ml અમૂલ ગોલ્ડ દૂધ નાખી ૨-૩ ઉભરા લાવી કુલ્હડમાં સર્વ કરો.',
      ),
      CliMenuItem(
        id: 'm2',
        name: 'Rose-Kesar Shahi Kulhad Chai',
        gujaratiName: 'રોઝ-કેસર શાહી કુલ્હડ ચા',
        category: 'Chai & Bun Maska',
        makingCost: 15,
        sellingPrice: 55,
        recipeEn:
            'Prepare base Adrak-Elaichi chai, stir in 3-4 saffron strands soaked in warm milk, pour into kulhad, garnish with dried rose petals & pistachios.',
        recipeGu:
            'આદુ-એલચી ચામાં છેલ્લે કેસરવાળું દૂધ ઉમેરો. કુલ્હડમાં ભરી સૂકી ગુલાબની પાંદડી અને પિસ્તાથી સજાવો.',
      ),
      CliMenuItem(
        id: 'm3',
        name: 'Masala Bun Maska (Classic)',
        gujaratiName: 'મસાલા બન મસ્કા (ક્લાસિક)',
        category: 'Chai & Bun Maska',
        makingCost: 14,
        sellingPrice: 45,
        recipeEn:
            'Slice 1 sweet bun, light toast on griller, slather 20g Amul butter + 1 tsp powdered sugar.',
        recipeGu:
            'મીઠા બનને કાપી ગ્રીલર પર હળવું શેકી ૨૦g અમૂલ માખણ અને ૧ ચમચી દળેલી ખાંડ લગાવો.',
      ),
      CliMenuItem(
        id: 'm4',
        name: 'Cheese Chili Garlic Bun Maska',
        gujaratiName: 'ચીઝ ચીલી ગાર્લિક બન મસ્કા',
        category: 'Chai & Bun Maska',
        makingCost: 24,
        sellingPrice: 75,
        recipeEn:
            'Spread garlic butter, chopped green chili, 20g grated cheese & oregano inside sliced bun; grill 2 min until melted.',
        recipeGu:
            'બનમાં ગાર્લિક બટર, લીલું મરચું, ૨૦g ચીઝ અને ઓરેગાનો ભરી ૨ મિનિટ ગ્રીલ કરો.',
      ),
      CliMenuItem(
        id: 'm5',
        name: 'Classic Hot Cappuccino',
        gujaratiName: 'ક્લાસિક હોટ કેપુચીનો',
        category: 'Hot & Cold Coffee',
        makingCost: 18,
        sellingPrice: 75,
        recipeEn:
            'Pull 30ml espresso shot into warm mug, pour 150ml steamed microfoam milk, dust with cocoa powder.',
        recipeGu:
            'કપમાં ૩૦ ml કોફી શોટ લઈ ૧૫૦ ml ફીણેલું ગરમ દૂધ રેડો અને ઉપર કોકો પાવડર છાંટો.',
      ),
      CliMenuItem(
        id: 'm6',
        name: 'Hazelnut / Caramel Hot Latte',
        gujaratiName: 'હેઝલનટ / કેરામેલ હોટ લાટે',
        category: 'Hot & Cold Coffee',
        makingCost: 25,
        sellingPrice: 95,
        recipeEn:
            'Add 15ml Hazelnut/Caramel syrup to 30ml espresso shot, top with 160ml velvety steamed milk.',
        recipeGu:
            '૩૦ ml કોફી શોટમાં ૧૫ ml હેઝલનટ/કેરામેલ સિરપ ઉમેરી ૧૬૦ ml સ્ટીમ્ડ દૂધ રેડો.',
      ),
      CliMenuItem(
        id: 'm7',
        name: 'Classic Iced Americano',
        gujaratiName: 'ક્લાસિક આઈસ્ડ અમેરિકાનો',
        category: 'Hot & Cold Coffee',
        makingCost: 14,
        sellingPrice: 75,
        recipeEn:
            'Fill 300ml glass with 6 ice cubes + 180ml chilled water, pour 60ml double espresso gently on top.',
        recipeGu:
            '૩૦૦ ml ગ્લાસમાં બરફ અને ૧૮૦ ml ઠંડું પાણી ભરી ઉપર ૬૦ ml ડબલ એસ્પ્રેસો રેડો.',
      ),
      CliMenuItem(
        id: 'm8',
        name: 'Baithak Signature Cold Coffee',
        gujaratiName: 'બેઠક સિગ્નેચર કોલ્ડ કોફી',
        category: 'Hot & Cold Coffee',
        makingCost: 24,
        sellingPrice: 99,
        recipeEn:
            'Blend 180ml chilled milk + 2 tsp coffee decoction + 2 tbsp sugar syrup + 1 scoop vanilla ice cream + 5 ice cubes (25s). Swirl chocolate syrup in glass.',
        recipeGu:
            '૧૮૦ ml ઠંડું દૂધ + ૨ ચમચી કોફી + ખાંડ + ૧ સ્કૂપ વેનીલા આઈસ્ક્રીમ + બરફ મિક્સરમાં બ્લેન્ડ કરી ચોકલેટ સિરપવાળા ગ્લાસમાં સર્વ કરો.',
      ),
      CliMenuItem(
        id: 'm9',
        name: 'Hazelnut Cold Coffee',
        gujaratiName: 'હેઝલનટ કોલ્ડ કોફી',
        category: 'Hot & Cold Coffee',
        makingCost: 32,
        sellingPrice: 125,
        recipeEn:
            'Signature Cold Coffee recipe + 15ml Hazelnut syrup blended together.',
        recipeGu:
            'સિગ્નેચર કોલ્ડ કોફીમાં ૧૫ ml હેઝલનટ સિરપ ઉમેરી બ્લેન્ડ કરો.',
      ),
      CliMenuItem(
        id: 'm10',
        name: 'Nutella / Biscoff Mocha Frappe',
        gujaratiName: 'નુટેલા / બિસ્કોફ મોચા ફ્રેપે',
        category: 'Hot & Cold Coffee',
        makingCost: 45,
        sellingPrice: 149,
        recipeEn:
            'Blend 180ml milk + coffee + 1.5 tbsp Nutella/Biscoff + 1 tbsp cocoa + ice cream + ice. Rim glass with spread.',
        recipeGu:
            'દૂધ, કોફી, ૧.૫ ચમચી નુટેલા/બિસ્કોફ, કોકો, આઈસ્ક્રીમ અને બરફ બ્લેન્ડ કરી સર્વ કરો.',
      ),
      CliMenuItem(
        id: 'm11',
        name: 'Oreo Crumble Thick Shake',
        gujaratiName: 'ઓરીઓ ક્રમ્બલ થીક શેક',
        category: 'Shakes & Coolers',
        makingCost: 34,
        sellingPrice: 119,
        recipeEn:
            'Blend 150ml chilled milk + 2 scoops vanilla ice cream (70g) + 3 crushed Oreos + 1 tbsp choco syrup + 4 ice cubes.',
        recipeGu:
            '૧૫૦ ml દૂધ + ૨ સ્કૂપ આઈસ્ક્રીમ + ૩ ઓરીઓ + ચોકલેટ સિરપ + બરફ બ્લેન્ડ કરી ક્રશ કરેલા ઓરીઓથી ગાર્નિશ કરો.',
      ),
      CliMenuItem(
        id: 'm12',
        name: 'KitKat Crunch Thick Shake',
        gujaratiName: 'કિટકેટ ક્રંચ થીક શેક',
        category: 'Shakes & Coolers',
        makingCost: 38,
        sellingPrice: 129,
        recipeEn:
            'Blend 150ml milk + 2 scoops vanilla ice cream + 2 KitKat bars + 1 tbsp chocolate syrup + ice.',
        recipeGu:
            '૧૫૦ ml દૂધ + ૨ સ્કૂપ આઈસ્ક્રીમ + ૨ કિટકેટ + ચોકલેટ સિરપ બ્લેન્ડ કરી સર્વ કરો.',
      ),
      CliMenuItem(
        id: 'm13',
        name: 'Surti Kesar-Mango Thick Shake',
        gujaratiName: 'સુરતી કેસર-મેંગો થીક શેક',
        category: 'Shakes & Coolers',
        makingCost: 40,
        sellingPrice: 139,
        recipeEn:
            'Blend 120ml chilled milk + 60g Alphonso mango pulp + 2 scoops ice cream + 3 saffron strands.',
        recipeGu:
            '૧૨૦ ml દૂધ + ૬૦g આફૂસ કેરીનો પલ્પ + ૨ સ્કૂપ આઈસ્ક્રીમ + કેસર બ્લેન્ડ કરી પિસ્તાથી સજાવો.',
      ),
      CliMenuItem(
        id: 'm14',
        name: 'Surti Kala Khatta Mojito',
        gujaratiName: 'સુરતી કાલા ખટ્ટા મોજીટો',
        category: 'Shakes & Coolers',
        makingCost: 18,
        sellingPrice: 89,
        recipeEn:
            'Muddle 6-8 mint leaves + 15ml lemon juice + 1/2 tsp roasted jeera/black salt. Add ice + 30ml Kala Khatta syrup + 180ml soda/Sprite.',
        recipeGu:
            'ફુદીનો, ૧૫ ml લીંબુનો રસ, શેકેલું જીરું-સંચળ ક્રશ કરી બરફ + ૩૦ ml કાલા ખટ્ટા સિરપ + ૧૮૦ ml સોડા રેડો.',
      ),
      CliMenuItem(
        id: 'm15',
        name: 'Mint Lemon Iced Tea',
        gujaratiName: 'મિન્ટ લેમન આઈસ્ડ ટી',
        category: 'Shakes & Coolers',
        makingCost: 15,
        sellingPrice: 79,
        recipeEn:
            'Shake 150ml chilled brewed black tea + 20ml sugar syrup + 15ml lemon juice + 5 mint leaves + ice.',
        recipeGu:
            '૧૫૦ ml ઠંડી બ્લેક ટી + ૨૦ ml સુગર સિરપ + ૧૫ ml લીંબુનો રસ + ફુદીનો અને બરફ મિક્સ કરો.',
      ),
      CliMenuItem(
        id: 'm16',
        name: 'Surti Kulhad Pizza (Cheese Burst)',
        gujaratiName: 'સુરતી કુલ્હડ પિઝા (ચીઝ બર્સ્ટ)',
        category: 'Surti Fusion Bites',
        makingCost: 48,
        sellingPrice: 149,
        isJainAvailable: true,
        recipeEn:
            'Toss 40g bread cubes + 2 tbsp pizza sauce + 1 tbsp mayo + veggies/corn (no onion for Jain) + 40g mozzarella/cheddar. Pack in 200ml kulhad, bake 6-7m @ 200C.',
        recipeGu:
            '૪૦g બ્રેડ ક્યુબ્સ + પિઝા સોસ + મેયો + શાકભાજી/કોર્ન (જૈન માટે ડુંગળી વગર) + ૪૦g ચીઝ કુલ્હડમાં ભરી ૨૦૦°C પર ૬-૭ મિનિટ બેક કરો.',
      ),
      CliMenuItem(
        id: 'm17',
        name: 'Cheese Garlic Khakhra Melt',
        gujaratiName: 'ચીઝ ગાર્લિક ખાખરા મેલ્ટ',
        category: 'Surti Fusion Bites',
        makingCost: 26,
        sellingPrice: 89,
        isJainAvailable: true,
        recipeEn:
            'Layer 2 Jeera/Methi khakhras with garlic butter (plain butter for Jain), green chutney, capsicum/tomato, chaat masala & 30g cheese. Grill 1.5-2m.',
        recipeGu:
            '૨ ખાખરા વચ્ચે બટર (જૈન માટે લસણ વગર), લીલી ચટણી, કેપ્સિકમ-ટામેટાં, ચાટ મસાલો અને ૩૦g ચીઝ મૂકી ૧.૫-૨ મિનિટ ગ્રીલ કરો.',
      ),
      CliMenuItem(
        id: 'm18',
        name: 'Surti Tadka Masala Maggi',
        gujaratiName: 'સુરતી તડકા મસાલા મેગી',
        category: 'Surti Fusion Bites',
        makingCost: 20,
        sellingPrice: 69,
        isJainAvailable: true,
        recipeEn:
            'Saute veggies in 1 tsp Amul butter (skip onion for Jain), add 1/4 tsp pav bhaji masala + chili powder + 220ml water + Maggi + tastemaker.',
        recipeGu:
            'માખણમાં શાકભાજી સાંતળી ૧/૪ ચમચી પાવભાજી મસાલો, લાલ મરચું, ૨૨૦ ml પાણી અને મેગી ઉમેરી ૨ મિનિટ પકવો.',
      ),
      CliMenuItem(
        id: 'm19',
        name: 'Double Cheese Corn Maggi',
        gujaratiName: 'ડબલ ચીઝ કોર્ન મેગી',
        category: 'Surti Fusion Bites',
        makingCost: 32,
        sellingPrice: 99,
        isJainAvailable: true,
        recipeEn:
            'Surti Tadka Masala Maggi + 2 tbsp sweet corn + 1 cheese slice + grated mozzarella on top.',
        recipeGu:
            'સુરતી તડકા મેગીમાં ૨ ચમચી સ્વીટ કોર્ન, ૧ ચીઝ સ્લાઈસ અને ઉપર ખમણેલું ચીઝ ઉમેરો.',
      ),
      CliMenuItem(
        id: 'm20',
        name: 'Peri-Peri Loaded Cheese Fries',
        gujaratiName: 'પેરી-પેરી લોડેડ ચીઝ ફ્રાઈઝ',
        category: 'Surti Fusion Bites',
        makingCost: 35,
        sellingPrice: 119,
        recipeEn:
            'Air-fry/fry 150g fries until crisp, toss in 1 tsp Peri-Peri spice, drizzle 2 tbsp warm liquid cheese + 1 tbsp tandoori mayo.',
        recipeGu:
            '૧૫૦g ફ્રાઈઝ ક્રિસ્પી કરી પેરી-પેરી મસાલો ભભરાવો અને ઉપર ગરમ ચીઝ સોસ + મેયોનીઝ રેડો.',
      ),
      CliMenuItem(
        id: 'm21',
        name: 'Bombay-Surti Club Grilled Sandwich',
        gujaratiName: 'બોમ્બે-સુરતી ક્લબ ગ્રીલ્ડ સેન્ડવીચ',
        category: 'Surti Fusion Bites',
        makingCost: 34,
        sellingPrice: 109,
        isJainAvailable: true,
        recipeEn:
            '3 jumbo bread slices layered with green chutney, cucumber, tomato, capsicum, potato (raw banana/paneer for Jain), cheese slice & masala. Butter & grill 3-4m.',
        recipeGu:
            '૩ બ્રેડ સ્લાઈસમાં લીલી ચટણી, કાકડી, ટામેટાં, કેપ્સિકમ, બટેટું (જૈન માટે કાચા કેળા/પનીર), ચીઝ મૂકી બટર લગાવી ૩-૪ મિનિટ ગ્રીલ કરો.',
      ),
      CliMenuItem(
        id: 'm22',
        name: 'Sizzling Brownie with Vanilla Ice Cream',
        gujaratiName: 'સિઝલિંગ બ્રાઉની વીથ વેનીલા આઈસ્ક્રીમ',
        category: 'Dessert',
        makingCost: 45,
        sellingPrice: 139,
        recipeEn:
            'Warm 1 eggless walnut brownie (20s), place on sizzler plate, top with 1 scoop vanilla ice cream, pour 2 tbsp warm chocolate fudge sauce & nuts.',
        recipeGu:
            '૧ એગલેસ બ્રાઉની ૨૦ સેકન્ડ ગરમ કરી સિઝલર પ્લેટ પર વેનીલા આઈસ્ક્રીમ મૂકો અને ગરમ ચોકલેટ સોસ + ડ્રાયફ્રૂટ રેડો.',
      ),
      CliMenuItem(
        id: 'c1',
        name: 'Chai + Classic Bun Maska Combo',
        gujaratiName: 'ચા + ક્લાસિક બન મસ્કા કોમ્બો',
        category: 'Combos',
        makingCost: 23,
        sellingPrice: 69,
        recipeEn: '1 Surti Adrak-Elaichi Kulhad Chai + 1 Classic Masala Bun Maska.',
        recipeGu: '૧ સુરતી આદુ-એલચી કુલ્હડ ચા + ૧ ક્લાસિક મસાલા બન મસ્કા.',
      ),
      CliMenuItem(
        id: 'c2',
        name: 'Surat Night Adda (Cold Coffee + Khakhra Melt)',
        gujaratiName: 'સુરત નાઈટ અડ્ડા કોમ્બો',
        category: 'Combos',
        makingCost: 50,
        sellingPrice: 169,
        isJainAvailable: true,
        recipeEn: '1 Baithak Signature Cold Coffee + 1 Cheese Garlic Khakhra Melt.',
        recipeGu: '૧ બેઠક સિગ્નેચર કોલ્ડ કોફી + ૧ ચીઝ ગાર્લિક ખાખરા મેલ્ટ.',
      ),
      CliMenuItem(
        id: 'c3',
        name: 'Friends Baithak Combo (Pizza + Fries + 2 Mojitos)',
        gujaratiName: 'ફ્રેન્ડ્સ બેઠક કોમ્બો (૨ માટે)',
        category: 'Combos',
        makingCost: 119,
        sellingPrice: 399,
        isJainAvailable: true,
        recipeEn: '1 Surti Kulhad Pizza + 1 Peri-Peri Cheese Fries + 2 Kala Khatta Mojitos.',
        recipeGu: '૧ સુરતી કુલ્હડ પિઝા + ૧ પેરી-પેરી ચીઝ ફ્રાઈઝ + ૨ કાલા ખટ્ટા મોજીટો.',
      ),
    ];

const String businessPlanSummary = '''
BRAND: Baithak & Brews ("Surti Swad • Modern Mijaj")
POSITIONING: 100% Pure Veg + Jain-Friendly | Non-Franchise Desi-Modern Adda
SHOP STRUCTURE: 12 ft x 25 ft (300-400 sq ft) + 4 ft Outdoor Otla = 22-24 Seats

SETUP BUDGET (LOW-COST STRATEGY: ₹3,78,000 - ₹4,67,000):
  1. Civil, Limewash Paint & DIY Lippan Art (No False Ceiling): ₹45,000 - ₹60,000
  2. Front Arch Door, Backlit 3D Signage & Outdoor Bench:       ₹35,000 - ₹45,000
  3. Pinewood Bench, 2-Seater Tables, Cane Chairs & Counter:   ₹65,000 - ₹80,000
  4. Woven Bamboo Pendant Lights, Neon Sign & Kutchi Cushions: ₹25,000 - ₹35,000
  5. Kitchen & Coffee Equipment (Semi-Auto, Griller, OTG...): ₹1,15,000 - ₹1,35,000
  6. Earthen Kulhads, Crockery & Branded Takeaway Boxes:       ₹20,000 - ₹25,000
  7. Billing POS, 2x CCTV & Wi-Fi:                             ₹18,000 - ₹22,000
  8. FSSAI, Gumasta, 15-Day Stock & Launch Reels:              ₹55,000 - ₹65,000

SURAT PRIME ZONES & MONTHLY RENT:
  • Vesu / VIP Road (Youth, late-night):   ₹28,000 - ₹45,000
  • Adajan / Pal (Pure-veg & Jain crowd):  ₹22,000 - ₹35,000
  • Piplod / City Light (Boutique youth):  ₹25,000 - ₹40,000
  • Katargam / Varachha (High volume):     ₹15,000 - ₹25,000

CONSERVATIVE MONTHLY P&L (60 orders/day @ ₹150 AOV = ₹2,70,000/mo):
  • Raw Material (~36%): ₹97,200 | Rent: ₹25,000 | Staff (2-3): ₹36,000
  • Utilities: ₹14,000 | Packaging/Marketing: ₹12,000 -> Total Exp: ₹1,84,200
  • NET PROFIT: ~₹85,800/month (Break-even in 5-6 months!)
''';

const String wallDesignGuideSummary = '''
COMPLETE SHOP LAYOUT & ALL WALLS (12 ft x 25 ft + 4 ft Outdoor Otla):

1. BAHAR KI WALL & ENTRY GATE (12 ft x 10 ft):
   • Left 7.5 ft: Terracotta textured limewash, backlit 3D "BAITHAK & BREWS" sign,
     "100% Pure Veg" badge, Chalkboard menu stand, 4-ft pinewood bench + plants.
   • Right 3.5 ft: Black MS + pinewood Jharokha-arch glass door + 2 cane lamps.

2. LEFT WALL (25 ft) - Selfie + Bench + Cold/Dry Storage:
   • Front 16 ft: Khadi Cream wall + painted Terracotta arch + Lippan mirror art,
     warm neon "Baithak Jamaviye!", 15-ft fixed pinewood bench + Kutchi cushions.
   • Back 9 ft (Kitchen side): 250L Fridge + 200L Deep Freezer + 5-Tier Dry Rack.

3. RIGHT WALL (25 ft) - Seating + RO / Kulhad Utility:
   • Front 16 ft: Vertical pinewood slats (lower 3.5 ft) + 4 Surat heritage A3
     framed prints + 3 warm wall sconces + 3x 2-seater tables with cane chairs.
   • Back 9 ft: 3.5-ft Staff Flap Gate + RO Purifier + Kulhad Rack + Dustbins.

4. SERVICE COUNTER (8.5 ft x 2 ft x 3.5 ft high):
   • Fluted terracotta/espresso front + cream laminate top: POS, Coffee Machine,
     Brass Chai Kettle, Display Jars; under-counter cup/syrup storage.

5. BACK KITCHEN WALL (12 ft wide, 6.5 ft deep prep zone):
   • Upper: Charcoal chalkboard menu + 2 LED floating shelves + 12" Exhaust Hood.
   • Lower (8 ft SS Prep Table + 2.5 ft Sink): 2-Burner Induction, Sandwich Griller,
     35-40L OTG/Air Fryer, Separate Veg/Jain Chopping Board, SS Wash Sink.
   • Electrical: 4x 16A sockets back wall + 1x 16A counter + 6A POS/Neon/CCTV.
''';

