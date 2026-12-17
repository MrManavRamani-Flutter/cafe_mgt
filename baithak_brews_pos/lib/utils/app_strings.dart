import '../models/cafe_models.dart';

class AppStrings {
  static const Map<String, String> _guMenuNames = {
    'm1': 'સુરતી આદુ-એલચી કુલ્હડ ચા',
    'm2': 'રોઝ-કેસર શાહી કુલ્હડ ચા',
    'm3': 'મસાલા બન મસ્કા (ક્લાસિક)',
    'm4': 'ચીઝ ચીલી ગાર્લિક બન મસ્કા',
    'm5': 'ક્લાસિક હોટ કેપુચીનો',
    'm6': 'હેઝલનટ / કેરામેલ હોટ લાટે',
    'm7': 'ક્લાસિક આઈસ્ડ અમેરિકાનો',
    'm8': 'બેઠક સિગ્નેચર કોલ્ડ કોફી',
    'm9': 'હેઝલનટ કોલ્ડ કોફી',
    'm10': 'નુટેલા / બિસ્કોફ મોચા ફ્રેપે',
    'm11': 'ઓરીઓ ક્રમ્બલ થીક શેક',
    'm12': 'કિટકેટ ક્રંચ થીક શેક',
    'm13': 'સુરતી કેસર-મેંગો થીક શેક',
    'm14': 'સુરતી કાલા ખટ્ટા મોજીટો',
    'm15': 'મિન્ટ લેમન આઈસ્ડ ટી',
    'm16': 'સુરતી કુલ્હડ પિઝા (ચીઝ બર્સ્ટ)',
    'm17': 'ચીઝ ગાર્લિક ખાખરા મેલ્ટ',
    'm18': 'સુરતી તડકા મસાલા મેગી',
    'm19': 'ડબલ ચીઝ કોર્ન મેગી',
    'm20': 'પેરી-પેરી લોડેડ ચીઝ ફ્રાઈઝ',
    'm21': 'બોમ્બે-સુરતી ક્લબ ગ્રીલ્ડ સેન્ડવીચ',
    'm22': 'સિઝલિંગ બ્રાઉની વીથ વેનીલા આઈસ્ક્રીમ',
    'c1': 'ચા + ક્લાસિક બન મસ્કા કોમ્બો',
    'c2': 'સુરત નાઈટ અડ્ડા કોમ્બો',
    'c3': 'ફ્રેન્ડ્સ બેઠક કોમ્બો (૨ માટે)',
  };

  static const Map<String, String> _guCategories = {
    'All': 'બધું',
    'Combos': 'કોમ્બો',
    'Chai & Bun Maska': 'ચા અને બન મસ્કા',
    'Hot & Cold Coffee': 'હોટ અને કોલ્ડ કોફી',
    'Shakes & Coolers': 'શેક અને કુલર્સ',
    'Surti Fusion Bites': 'સુરતી નાસ્તો',
    'Dessert': 'ડેઝર્ટ',
  };

  static const Map<String, String> _guInventoryNames = {
    'inv1': 'અમૂલ ગોલ્ડ દૂધ',
    'inv2': 'મોઝરેલા ચીઝ',
    'inv3': 'માટીના કુલ્હડ',
    'inv4': 'મીઠા મસ્કા બન',
    'inv5': 'જીરા / મેથી ખાખરા',
    'inv6': 'આસામ CTC ચા',
    'inv7': 'કોફી પાવડર',
    'inv8': 'વેનીલા આઈસ્ક્રીમ',
  };

  static String dishName(MenuItemModel item, bool gu) =>
      gu ? (_guMenuNames[item.id] ?? item.name) : item.name;

  static String categoryName(String cat, bool gu) =>
      gu ? (_guCategories[cat] ?? cat) : cat;

  static String inventoryName(InventoryItem item, bool gu) =>
      gu ? (_guInventoryNames[item.id] ?? item.name) : item.name;

  static String tableName(String name, bool gu) {
    if (!gu) return name;
    if (name == 'Outdoor Bench') return 'બહારની બેન્ચ';
    if (name == 'Takeaway') return 'પાર્સલ';
    if (name.startsWith('Table ')) {
      return name.replaceFirst('Table ', 'ટેબલ ');
    }
    return name;
  }

  static String t(String en, String gu, bool isGu) => isGu ? gu : en;
}

