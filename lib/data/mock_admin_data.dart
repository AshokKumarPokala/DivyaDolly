// Mock data used exclusively by the admin panel.

class AdminMockOrder {
  final String orderNumber;
  final String customerName;
  final String service;
  final String serviceEmoji;
  final String date;
  final String status; // ordered | delivered | cancelled | processing
  final double amount;

  const AdminMockOrder({
    required this.orderNumber,
    required this.customerName,
    required this.service,
    required this.serviceEmoji,
    required this.date,
    required this.status,
    required this.amount,
  });
}

class AdminMockUser {
  final String id;
  final String name;
  final String phone;
  final String joinDate;
  final int orderCount;
  final bool isActive;

  const AdminMockUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.joinDate,
    required this.orderCount,
    required this.isActive,
  });
}

class AdminMockBanner {
  final String title;
  final String subtitle;
  final String gradient;
  final bool isActive;

  const AdminMockBanner({
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.isActive,
  });
}

// ── Stats ──────────────────────────────────────────────────────────────────────

const kAdminActiveUsers = 47;
const kAdminUsersGrowth = 8.2;
const kAdminRevenue = 24850.0;
const kAdminRevenueGrowth = 12.4;

const kAdminCategoryStats = <String, int>{
  'Food': 34,
  'Groceries': 28,
  'Meat & Fish': 22,
  'Vegetables': 18,
  'Digital Svcs': 14,
  'Electrician': 9,
};

// ── Mock Orders ────────────────────────────────────────────────────────────────

const kAdminMockOrders = <AdminMockOrder>[
  AdminMockOrder(orderNumber: 'SKM482910', customerName: 'Ramesh Kumar', service: 'Groceries', serviceEmoji: '🛒', date: '21 Mar', status: 'ordered', amount: 485),
  AdminMockOrder(orderNumber: 'SKM319045', customerName: 'Sunita Devi', service: 'Food', serviceEmoji: '🍛', date: '21 Mar', status: 'delivered', amount: 320),
  AdminMockOrder(orderNumber: 'SKM207381', customerName: 'Venkat Rao', service: 'Fresh Meat', serviceEmoji: '🥩', date: '20 Mar', status: 'ordered', amount: 650),
  AdminMockOrder(orderNumber: 'SKM193742', customerName: 'Lakshmi P', service: 'Vegetables', serviceEmoji: '🥦', date: '20 Mar', status: 'delivered', amount: 210),
  AdminMockOrder(orderNumber: 'SKM087463', customerName: 'Ravi Shankar', service: 'Electrician', serviceEmoji: '⚡', date: '19 Mar', status: 'cancelled', amount: 0),
  AdminMockOrder(orderNumber: 'SKM064291', customerName: 'Anitha S', service: 'Digital Svcs', serviceEmoji: '💻', date: '19 Mar', status: 'delivered', amount: 1200),
  AdminMockOrder(orderNumber: 'SKM051837', customerName: 'Naresh M', service: 'Groceries', serviceEmoji: '🛒', date: '18 Mar', status: 'delivered', amount: 375),
  AdminMockOrder(orderNumber: 'SKM038291', customerName: 'Kavitha R', service: 'Food', serviceEmoji: '🍛', date: '18 Mar', status: 'processing', amount: 280),
];

// ── Mock Users ─────────────────────────────────────────────────────────────────

const kAdminMockUsers = <AdminMockUser>[
  AdminMockUser(id: 'u1', name: 'Ramesh Kumar', phone: '+91 98765 43210', joinDate: '12 Jan 2025', orderCount: 8, isActive: true),
  AdminMockUser(id: 'u2', name: 'Sunita Devi', phone: '+91 87654 32109', joinDate: '18 Jan 2025', orderCount: 5, isActive: true),
  AdminMockUser(id: 'u3', name: 'Venkat Rao', phone: '+91 76543 21098', joinDate: '25 Jan 2025', orderCount: 12, isActive: true),
  AdminMockUser(id: 'u4', name: 'Lakshmi P', phone: '+91 65432 10987', joinDate: '02 Feb 2025', orderCount: 3, isActive: true),
  AdminMockUser(id: 'u5', name: 'Ravi Shankar', phone: '+91 54321 09876', joinDate: '10 Feb 2025', orderCount: 1, isActive: false),
  AdminMockUser(id: 'u6', name: 'Anitha S', phone: '+91 43210 98765', joinDate: '14 Feb 2025', orderCount: 7, isActive: true),
  AdminMockUser(id: 'u7', name: 'Naresh M', phone: '+91 32109 87654', joinDate: '20 Feb 2025', orderCount: 4, isActive: true),
  AdminMockUser(id: 'u8', name: 'Kavitha R', phone: '+91 21098 76543', joinDate: '01 Mar 2025', orderCount: 2, isActive: true),
];

// ── Mock Banners ───────────────────────────────────────────────────────────────

const kAdminMockBanners = <AdminMockBanner>[
  AdminMockBanner(title: 'Fast Delivery to Your Door', subtitle: 'Food • Groceries • Services', gradient: 'Dark Blue', isActive: true),
  AdminMockBanner(title: 'All Services At One Place', subtitle: '18+ Categories • Singarayakonda', gradient: 'Dark Green', isActive: true),
  AdminMockBanner(title: 'Order Now, Get It Fast', subtitle: 'Cash on Delivery • PhonePe', gradient: 'Purple', isActive: true),
];

// ── Service Categories ─────────────────────────────────────────────────────────

class AdminServiceCategory {
  final String emoji;
  final String name;
  final bool isActive;
  const AdminServiceCategory(this.emoji, this.name, {this.isActive = true});
}

const kAdminServiceCategories = <AdminServiceCategory>[
  AdminServiceCategory('🍛', 'Food'),
  AdminServiceCategory('🥦', 'Vegetables, Fruits & Flowers'),
  AdminServiceCategory('🛒', 'Groceries'),
  AdminServiceCategory('🏍', 'Bike & Car Services'),
  AdminServiceCategory('🥩', 'Fresh Meat & Dairy'),
  AdminServiceCategory('⚡', 'Electrician Services'),
  AdminServiceCategory('🔧', 'Plumber Services'),
  AdminServiceCategory('📺', 'Electronics Repair'),
  AdminServiceCategory('🪑', 'Carpenter Services'),
  AdminServiceCategory('🧹', 'Cleaning Services'),
  AdminServiceCategory('👴', 'Elder Services'),
  AdminServiceCategory('💻', 'Digital Services & Social Media Ads'),
  AdminServiceCategory('📦', 'Carriage Box Delivery'),
  AdminServiceCategory('🖌', 'Painting Services'),
  AdminServiceCategory('🚚', 'Delivery & Parcel Services'),
  AdminServiceCategory('🐔', 'Natukollu'),
  AdminServiceCategory('🎉', 'Events Management'),
  AdminServiceCategory('📞', 'Important Contacts'),
];

// ── App Settings ───────────────────────────────────────────────────────────────

class AdminSetting {
  final String key;
  final String label;
  final String value;
  final String subtitle;
  const AdminSetting({required this.key, required this.label, required this.value, required this.subtitle});
}

const kAdminSettings = <AdminSetting>[
  AdminSetting(key: 'delivery_fee', label: 'Delivery Fee', value: '₹0 (Free)', subtitle: 'Currently free for all orders'),
  AdminSetting(key: 'min_order', label: 'Minimum Order Amount', value: 'No minimum', subtitle: 'No minimum order required'),
  AdminSetting(key: 'business_hours', label: 'Business Hours', value: '8:00 AM – 10:00 PM', subtitle: 'Orders accepted during these hours'),
  AdminSetting(key: 'whatsapp', label: 'WhatsApp Support', value: '+91 83280 93378', subtitle: 'Customer support number'),
  AdminSetting(key: 'service_area', label: 'Service Area', value: 'Singarayakonda', subtitle: 'Prakasam District, Andhra Pradesh'),
  AdminSetting(key: 'app_version', label: 'App Version', value: '1.0.0 (Beta)', subtitle: 'Current build version'),
];
