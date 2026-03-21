import '../models/product_model.dart';
import '../models/store_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Products
// ─────────────────────────────────────────────────────────────────────────────

// Groceries — Raja General Store
const _rajaSteelRice = Product(
  id: 'rgs_rice', name: 'BPT Sona Masuri Rice', imageEmoji: '🌾',
  description: 'Premium quality Andhra sona masuri rice',
  variants: [ProductVariant(label: '1 kg', price: 60), ProductVariant(label: '5 kg', price: 285), ProductVariant(label: '10 kg', price: 560)],
);
const _rajaToorDal = Product(
  id: 'rgs_dal', name: 'Toor Dal', imageEmoji: '🫘',
  description: 'Fresh toor dal, double-polished',
  variants: [ProductVariant(label: '500 g', price: 65), ProductVariant(label: '1 kg', price: 125)],
);
const _rajaOil = Product(
  id: 'rgs_oil', name: 'Sunflower Oil', imageEmoji: '🫙',
  description: 'Refined sunflower cooking oil',
  variants: [ProductVariant(label: '1 L', price: 130), ProductVariant(label: '2 L', price: 255)],
);
const _rajaSugar = Product(
  id: 'rgs_sugar', name: 'Sugar', imageEmoji: '🍬',
  description: 'Fine granulated white sugar',
  variants: [ProductVariant(label: '1 kg', price: 45), ProductVariant(label: '5 kg', price: 210)],
);
const _rajaSalt = Product(
  id: 'rgs_salt', name: 'Iodised Salt', imageEmoji: '🧂',
  description: 'Tata Salt — iodised',
  variants: [ProductVariant(label: '1 kg', price: 22)],
);
const _rajaBiscuits = Product(
  id: 'rgs_biscuits', name: 'Parle-G Biscuits', imageEmoji: '🍪',
  description: 'Classic glucose biscuits',
  variants: [ProductVariant(label: '100 g', price: 10), ProductVariant(label: '400 g', price: 38)],
);
const _rajaAtta = Product(
  id: 'rgs_atta', name: 'Wheat Flour (Atta)', imageEmoji: '🌾',
  description: 'Whole wheat chakki atta',
  variants: [ProductVariant(label: '1 kg', price: 42), ProductVariant(label: '5 kg', price: 200)],
);
const _rajaTea = Product(
  id: 'rgs_tea', name: 'Red Label Tea', imageEmoji: '🍵',
  description: 'Brooke Bond Red Label tea powder',
  variants: [ProductVariant(label: '100 g', price: 55), ProductVariant(label: '250 g', price: 130)],
);

// Groceries — Sri Lakshmi Stores
const _lakshmiBriyaniRice = Product(
  id: 'sls_brice', name: 'Basmati Rice', imageEmoji: '🍚',
  description: 'Long grain premium basmati rice',
  variants: [ProductVariant(label: '1 kg', price: 85), ProductVariant(label: '5 kg', price: 400)],
);
const _lakshmiChillies = Product(
  id: 'sls_chilli', name: 'Red Chilli Powder', imageEmoji: '🌶️',
  description: 'Guntur red chilli powder',
  variants: [ProductVariant(label: '100 g', price: 35), ProductVariant(label: '500 g', price: 150)],
);
const _lakshmiTurmeric = Product(
  id: 'sls_turmeric', name: 'Turmeric Powder', imageEmoji: '🟡',
  description: 'Pure Erode turmeric powder',
  variants: [ProductVariant(label: '100 g', price: 25), ProductVariant(label: '500 g', price: 110)],
);

// Meat & Dairy — Balaji Fresh Meats
const _balajiChicken = Product(
  id: 'bfm_chicken', name: 'Country Chicken', imageEmoji: '🐔',
  description: 'Fresh country chicken, cleaned & cut',
  foodType: FoodType.nonVeg,
  variants: [ProductVariant(label: '500 g', price: 180), ProductVariant(label: '1 kg', price: 350)],
);
const _balajiMutton = Product(
  id: 'bfm_mutton', name: 'Mutton', imageEmoji: '🐑',
  description: 'Fresh mutton pieces with bone',
  foodType: FoodType.nonVeg,
  variants: [ProductVariant(label: '500 g', price: 350), ProductVariant(label: '1 kg', price: 690)],
);
const _balajiEggs = Product(
  id: 'bfm_eggs', name: 'Farm Fresh Eggs', imageEmoji: '🥚',
  description: 'White eggs, farm fresh',
  foodType: FoodType.egg,
  variants: [ProductVariant(label: '6 pcs', price: 45), ProductVariant(label: '12 pcs', price: 85), ProductVariant(label: '30 pcs', price: 210)],
);
const _balajiFish = Product(
  id: 'bfm_fish', name: 'Rohu Fish', imageEmoji: '🐟',
  description: 'Fresh Rohu fish, cleaned & cut',
  foodType: FoodType.nonVeg,
  variants: [ProductVariant(label: '500 g', price: 120), ProductVariant(label: '1 kg', price: 230)],
);
const _balajiPrawn = Product(
  id: 'bfm_prawn', name: 'Tiger Prawns', imageEmoji: '🦐',
  description: 'Fresh tiger prawns, cleaned',
  foodType: FoodType.nonVeg,
  variants: [ProductVariant(label: '250 g', price: 160), ProductVariant(label: '500 g', price: 300)],
);
const _balajiMilk = Product(
  id: 'bfm_milk', name: 'Fresh Cow Milk', imageEmoji: '🥛',
  description: 'Pure fresh cow milk, morning delivery',
  foodType: FoodType.veg,
  variants: [ProductVariant(label: '500 ml', price: 28), ProductVariant(label: '1 L', price: 55)],
);

// Medicals — Sai Medicals
const _saiParacetamol = Product(
  id: 'sm_para', name: 'Paracetamol 500mg', imageEmoji: '💊',
  description: 'Fever & pain relief tablets',
  variants: [ProductVariant(label: '10 tabs', price: 12), ProductVariant(label: '30 tabs', price: 32)],
);
const _saiVitC = Product(
  id: 'sm_vitc', name: 'Vitamin C 500mg', imageEmoji: '🟠',
  description: 'Immunity booster, effervescent tablets',
  variants: [ProductVariant(label: '10 tabs', price: 45)],
);
const _saiBandage = Product(
  id: 'sm_bandage', name: 'Crepe Bandage', imageEmoji: '🩹',
  description: '4-inch elastic crepe bandage',
  variants: [ProductVariant(label: '1 pc', price: 30)],
);
const _saiORS = Product(
  id: 'sm_ors', name: 'ORS Powder', imageEmoji: '🫗',
  description: 'Electrolyte oral rehydration salts',
  variants: [ProductVariant(label: '1 sachet', price: 10), ProductVariant(label: '10 sachets', price: 90)],
);
const _saiAntiseptic = Product(
  id: 'sm_anti', name: 'Dettol Antiseptic', imageEmoji: '🧴',
  description: 'Liquid antiseptic disinfectant',
  variants: [ProductVariant(label: '50 ml', price: 40), ProductVariant(label: '100 ml', price: 75)],
);

// Food — Hotel Sri Krishna
const _hotelIdli = Product(
  id: 'hsk_idli', name: 'Idli (2 pcs)', imageEmoji: '🫓',
  description: 'Soft steamed rice idli with sambar & chutney',
  foodType: FoodType.veg,
  variants: [ProductVariant(label: '1 plate', price: 30)],
);
const _hotelDosa = Product(
  id: 'hsk_dosa', name: 'Masala Dosa', imageEmoji: '🫔',
  description: 'Crispy dosa with potato masala & chutney',
  foodType: FoodType.veg,
  variants: [ProductVariant(label: '1 plate', price: 50)],
);
const _hotelBiryani = Product(
  id: 'hsk_biryani', name: 'Chicken Biryani', imageEmoji: '🍛',
  description: 'Andhra-style spicy chicken biryani',
  foodType: FoodType.nonVeg,
  variants: [ProductVariant(label: 'Half', price: 100), ProductVariant(label: 'Full', price: 180)],
);
const _hotelThali = Product(
  id: 'hsk_thali', name: 'Veg Meals', imageEmoji: '🍱',
  description: 'Full Andhra veg meals with rice, dal, curries',
  foodType: FoodType.veg,
  variants: [ProductVariant(label: '1 plate', price: 80)],
);
const _hotelCoffee = Product(
  id: 'hsk_coffee', name: 'Filter Coffee', imageEmoji: '☕',
  description: 'South Indian filter coffee',
  foodType: FoodType.veg,
  variants: [ProductVariant(label: '1 cup', price: 15)],
);

// Vegetables — Fresh Farms
const _vegTomato = Product(
  id: 'ff_tomato', name: 'Tomatoes', imageEmoji: '🍅',
  description: 'Fresh red tomatoes',
  foodType: FoodType.veg,
  variants: [ProductVariant(label: '250 g', price: 12), ProductVariant(label: '500 g', price: 22), ProductVariant(label: '1 kg', price: 40)],
);
const _vegOnion = Product(
  id: 'ff_onion', name: 'Onions', imageEmoji: '🧅',
  description: 'Red onions, medium size',
  foodType: FoodType.veg,
  variants: [ProductVariant(label: '500 g', price: 25), ProductVariant(label: '1 kg', price: 45)],
);
const _vegPotato = Product(
  id: 'ff_potato', name: 'Potatoes', imageEmoji: '🥔',
  description: 'Fresh potatoes',
  foodType: FoodType.veg,
  variants: [ProductVariant(label: '500 g', price: 20), ProductVariant(label: '1 kg', price: 38)],
);
const _vegSpinach = Product(
  id: 'ff_spinach', name: 'Palak (Spinach)', imageEmoji: '🥬',
  description: 'Fresh green spinach',
  foodType: FoodType.veg,
  variants: [ProductVariant(label: '1 bunch', price: 10)],
);
const _vegBanana = Product(
  id: 'ff_banana', name: 'Banana', imageEmoji: '🍌',
  description: 'Yelakki bananas, fresh',
  foodType: FoodType.veg,
  variants: [ProductVariant(label: '6 pcs', price: 30), ProductVariant(label: '12 pcs', price: 55)],
);

// ─────────────────────────────────────────────────────────────────────────────
// Stores
// ─────────────────────────────────────────────────────────────────────────────

final mockStores = <Store>[
  Store(
    id: 'rgs', name: 'Raja General Store', category: 'Groceries',
    address: 'Main Road, Singarayakonda', emoji: '🏪',
    isOpen: true, openTime: '8:00 AM', closeTime: '9:00 PM', rating: 4.5,
    products: [_rajaSteelRice, _rajaToorDal, _rajaOil, _rajaSugar, _rajaSalt, _rajaBiscuits, _rajaAtta, _rajaTea],
  ),
  Store(
    id: 'sls', name: 'Sri Lakshmi Stores', category: 'Groceries',
    address: 'Bus Stand Road, Singarayakonda', emoji: '🛒',
    isOpen: true, openTime: '7:30 AM', closeTime: '8:30 PM', rating: 4.2,
    products: [_lakshmiBriyaniRice, _lakshmiChillies, _lakshmiTurmeric, _rajaSugar, _rajaSalt, _rajaOil],
  ),
  Store(
    id: 'bfm', name: 'Balaji Fresh Meats', category: 'Fresh Meat & Dairy',
    address: 'Market Yard, Singarayakonda', emoji: '🥩',
    isOpen: true, openTime: '6:00 AM', closeTime: '7:00 PM', rating: 4.6,
    products: [_balajiChicken, _balajiMutton, _balajiEggs, _balajiFish, _balajiPrawn, _balajiMilk],
  ),
  Store(
    id: 'sc', name: 'Srinivas Chicken Center', category: 'Fresh Meat & Dairy',
    address: 'Temple Street, Singarayakonda', emoji: '🐔',
    isOpen: false, openTime: '6:00 AM', closeTime: '5:00 PM', rating: 4.1,
    products: [_balajiChicken, _balajiEggs],
  ),
  Store(
    id: 'sm', name: 'Sai Medicals', category: 'Electrician Services',
    address: 'Opposite SBI Bank, Singarayakonda', emoji: '💊',
    isOpen: true, openTime: '8:00 AM', closeTime: '10:00 PM', rating: 4.7,
    products: [_saiParacetamol, _saiVitC, _saiBandage, _saiORS, _saiAntiseptic],
  ),
  Store(
    id: 'hsk', name: 'Hotel Sri Krishna', category: 'Food',
    address: 'Gandhi Nagar, Singarayakonda', emoji: '🍛',
    isOpen: true, openTime: '7:00 AM', closeTime: '10:00 PM', rating: 4.4,
    products: [_hotelIdli, _hotelDosa, _hotelBiryani, _hotelThali, _hotelCoffee],
  ),
  Store(
    id: 'ntc', name: 'Nagalakshmi Tiffin Center', category: 'Food',
    address: 'Near Collectorate, Singarayakonda', emoji: '🫓',
    isOpen: false, openTime: '6:30 AM', closeTime: '11:00 AM', rating: 4.3,
    products: [_hotelIdli, _hotelDosa, _hotelCoffee],
  ),
  Store(
    id: 'ff', name: 'Fresh Farms', category: 'Vegetables Fruits & Flowers',
    address: 'Rythu Bazaar, Singarayakonda', emoji: '🥦',
    isOpen: true, openTime: '6:00 AM', closeTime: '8:00 PM', rating: 4.5,
    products: [_vegTomato, _vegOnion, _vegPotato, _vegSpinach, _vegBanana],
  ),
];

/// Returns stores for a given category name (partial match, case-insensitive).
List<Store> storesForCategory(String categoryName) {
  final q = categoryName.toLowerCase().replaceAll('\n', ' ').replaceAll('  ', ' ');
  return mockStores.where((s) {
    return s.category.toLowerCase().contains(q.split(' ').first) ||
        q.contains(s.category.toLowerCase().split(' ').first);
  }).toList();
}
