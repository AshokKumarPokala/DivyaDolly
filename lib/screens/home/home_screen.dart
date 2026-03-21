import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import '../../navigation/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';

// ── Service Category Model ─────────────────────────────────────────────────────

class _ServiceCategory {
  final String emoji;
  final String name;
  final Color? cardColor;
  const _ServiceCategory(this.emoji, this.name, {this.cardColor});
}

const _categories = [
  _ServiceCategory('🍛', 'Food'),
  _ServiceCategory('🥦', 'Vegetables\nFruits & Flowers'),
  _ServiceCategory('🛒', 'Groceries'),
  _ServiceCategory('🏍', 'Bike & Car\nServices'),
  _ServiceCategory('🥩', 'Fresh Meat\n& Dairy'),
  _ServiceCategory('⚡', 'Electrician\nServices'),
  _ServiceCategory('🔧', 'Plumber\nServices'),
  _ServiceCategory('📺', 'Electronics\nRepair'),
  _ServiceCategory('🪑', 'Carpenter\nServices'),
  _ServiceCategory('🧹', 'Cleaning\nServices'),
  _ServiceCategory('👴', 'Elder\nServices'),
  _ServiceCategory('💻', 'Digital Services\n& Social Media Ads',
      cardColor: AppColors.digitalServicesRed),
  _ServiceCategory('📦', 'Carriage Box\nDelivery'),
  _ServiceCategory('🖌', 'Painting\nServices'),
  _ServiceCategory('🚚', 'Delivery &\nParcel Services'),
  _ServiceCategory('🐔', 'Natukollu'),
  _ServiceCategory('🎉', 'Events\nManagement'),
  _ServiceCategory('📞', 'Important\nContacts'),
];

// ── Banners ────────────────────────────────────────────────────────────────────

const _banners = [
  _BannerData(
    title: 'Fast Delivery\nto Your Door',
    subtitle: 'Food • Groceries • Services',
    telugu: 'మీ ఇంటికి వేగంగా డెలివరీ',
    gradient: [Color(0xFF1A1A2E), Color(0xFF16213E)],
  ),
  _BannerData(
    title: 'All Services\nAt One Place',
    subtitle: '18+ Categories • Singarayakonda',
    telugu: 'అన్ని సేవలు ఒకే చోట',
    gradient: [Color(0xFF2D6A4F), Color(0xFF1B4332)],
  ),
  _BannerData(
    title: 'Order Now,\nGet It Fast',
    subtitle: 'Cash on Delivery • PhonePe',
    telugu: 'ఇప్పుడే ఆర్డర్ చేయండి',
    gradient: [Color(0xFF7B2D8B), Color(0xFF4A1060)],
  ),
];

class _BannerData {
  final String title;
  final String subtitle;
  final String telugu;
  final List<Color> gradient;
  const _BannerData({
    required this.title,
    required this.subtitle,
    required this.telugu,
    required this.gradient,
  });
}

// ── Home Screen ────────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _pageController = PageController();
  final _searchController = TextEditingController();
  int _currentBanner = 0;
  Timer? _bannerTimer;

  @override
  void initState() {
    super.initState();
    _startBannerTimer();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    _bannerTimer?.cancel();
    super.dispose();
  }

  void _startBannerTimer() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_currentBanner + 1) % _banners.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse('https://wa.me/918328093378');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _callOwner() async {
    final uri = Uri.parse('tel:+918328093378');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final firstName = user?.firstName ?? 'there';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ────────────────────────────────────────────────────────
            SliverToBoxAdapter(child: _buildHeader(firstName)),

            // ── Search Bar ────────────────────────────────────────────────────
            SliverToBoxAdapter(child: _buildSearchBar()),

            // ── Banner Carousel ───────────────────────────────────────────────
            SliverToBoxAdapter(child: _buildBannerCarousel()),

            // ── Services Heading ──────────────────────────────────────────────
            SliverToBoxAdapter(child: _buildSectionTitle('Our Services')),

            // ── Services Grid ─────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.55,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _ServiceCard(category: _categories[i]),
                  childCount: _categories.length,
                ),
              ),
            ),

            // ── WhatsApp Contact ─────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _buildWhatsAppSection(),
            ),

            // ── Footer ────────────────────────────────────────────────────────
            SliverToBoxAdapter(child: _buildFooter()),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────

  Widget _buildHeader(String firstName) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $firstName 👋',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Singarayakonda, Andhra Pradesh',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.notifications_outlined, size: 20),
          ),
        ],
      ),
    );
  }

  // ── Search Bar ─────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search for food, groceries, services...',
          hintStyle: const TextStyle(
            fontSize: 14,
            color: AppColors.textHint,
          ),
          prefixIcon: const Icon(Icons.search_rounded,
              color: AppColors.textHint, size: 20),
          filled: true,
          fillColor: AppColors.cardBackground,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppColors.textPrimary, width: 1.5),
          ),
        ),
      ),
    );
  }

  // ── Banner Carousel ────────────────────────────────────────────────────────

  Widget _buildBannerCarousel() {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _currentBanner = i),
            itemBuilder: (context, i) => _BannerCard(banner: _banners[i]),
          ),
        ),
        const SizedBox(height: 10),
        // Dot indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _currentBanner ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == _currentBanner
                    ? AppColors.textPrimary
                    : AppColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  // ── Section Title ─────────────────────────────────────────────────────────

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  // ── WhatsApp Section ──────────────────────────────────────────────────────

  Widget _buildWhatsAppSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Need Help? Contact Us',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Chat with us on WhatsApp or call directly',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _openWhatsApp,
                    icon: const Text('💬', style: TextStyle(fontSize: 16)),
                    label: const Text(
                      'WhatsApp',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whatsappGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _callOwner,
                    icon: const Icon(Icons.call_rounded, size: 16),
                    label: const Text(
                      'Call Us',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Footer ────────────────────────────────────────────────────────────────

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        children: [
          const Divider(color: AppColors.border),
          const SizedBox(height: 12),
          const Text(
            'Singarayakonda Boys',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Owner: Delivery Boys  •  8328 093378',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Singarayakonda, Andhra Pradesh',
            style: TextStyle(fontSize: 12, color: AppColors.textHint),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ── Banner Card Widget ─────────────────────────────────────────────────────────

class _BannerCard extends StatelessWidget {
  final _BannerData banner;
  const _BannerCard({required this.banner});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: banner.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            banner.telugu,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white60,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            banner.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              banner.subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Service Card Widget ────────────────────────────────────────────────────────

class _ServiceCard extends StatelessWidget {
  final _ServiceCategory category;
  const _ServiceCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final isSpecial = category.cardColor != null;

    return GestureDetector(
      onTap: () {
        context.push(AppRoutes.category, extra: {
          'name': category.name.replaceAll('\n', ' '),
          'emoji': category.emoji,
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSpecial ? category.cardColor : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSpecial ? Colors.transparent : AppColors.border,
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Text(
              category.emoji,
              style: const TextStyle(fontSize: 32),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                category.name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSpecial ? Colors.white : AppColors.textPrimary,
                  height: 1.3,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
