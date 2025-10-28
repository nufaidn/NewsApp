import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:news_app/controllers/news_controller.dart';
import 'package:news_app/routes/app_pages.dart';
import 'package:news_app/utils/app_colors.dart';
import 'package:news_app/widgets/news_card.dart';
import 'package:news_app/widgets/category_chip.dart';
import 'package:news_app/widgets/loading_shimmer.dart';

class HomeView extends GetView<NewsController> {
  // GlobalKey digunakan untuk mengakses Drawer State
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  HomeView({super.key});
  
  @override
  Widget build(BuildContext context) {
    // KOREKSI UTAMA: Panggil fetch saat build jika data kosong (untuk mengatasi error kembali dari halaman lain)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.articles.isEmpty && !controller.isLoading && controller.error.isEmpty) {
        controller.fetchTopHeadlines();
      }
    });

    return Scaffold(
      key: _scaffoldKey, // Kunci untuk membuka drawer
      backgroundColor: AppColors.background,
      drawer: _buildAppDrawer(), // Widget Drawer untuk menu samping
      
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.blueGradient,
        ),
        child: Column(
          children: [
            // Enhanced AppBar (Navbar) with Modern Styling
            _buildCustomAppBar(context),

            // Category Chips (Horizontal List) with Animation
            _buildCategoryChips(),

            // News List Area with Improved Spacing
            Expanded(
              child: Obx(() { // Obx untuk data Controller (loading/articles)
                if (controller.isLoading) {
                  return LoadingShimmer();
                }

                if (controller.error.isNotEmpty) {
                  return _buildErrorWidget(context); // Melewatkan context
                }

                if (controller.articles.isEmpty) {
                  // Jika articles kosong, kita sudah memicu fetch di atas.
                  // Tampilkan pesan kosong.
                  return _buildEmptyWidget(context);
                }

                return RefreshIndicator(
                  onRefresh: controller.refreshNews,
                  color: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    itemCount: controller.articles.length + (controller.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == controller.articles.length) {
                        // Load More Button
                        return Container(
                          margin: const EdgeInsets.only(top: 20, bottom: 20),
                          child: Obx(() => controller.isLoadingMore
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              )
                            : ElevatedButton(
                                onPressed: controller.loadMoreNews,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.onPrimary,
                                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  elevation: 4,
                                  shadowColor: AppColors.primary.withOpacity(0.3),
                                ),
                                child: const Text(
                                  'Lihat Berita Lainnya',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ),
                        );
                      }

                      final article = controller.articles[index];
                      return TweenAnimationBuilder(
                        duration: Duration(milliseconds: 300 + (index * 50)),
                        tween: Tween<double>(begin: 0.0, end: 1.0),
                        builder: (context, double value, child) {
                          return Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: Opacity(
                              opacity: value,
                              child: NewsCard(
                                article: article,
                                onTap: () =>
                                    Get.toNamed(Routes.NEWS_DETAIL, arguments: article),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET DRAWER (MENU Samping) ---

  Widget _buildAppDrawer() {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Modern Header with Gradient
          Container(
            padding: EdgeInsets.only(top: MediaQuery.of(Get.context!).padding.top + 20, bottom: 20, left: 20, right: 20),
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Main Menu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close, color: Colors.white, size: 24),
                        padding: EdgeInsets.all(8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Explore News Categories',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          
          // --- NEWS CATEGORIES SECTION ---
          _buildDrawerSection('NEWS CATEGORIES'),
          _buildDrawerItem('General', Icons.dvr, onTap: () => controller.selectCategory('general')),
          _buildDrawerItem('Technology', Icons.cloud_queue, onTap: () => controller.selectCategory('technology')),
          _buildDrawerItem('Sports', Icons.sports_soccer, onTap: () => controller.selectCategory('sports')),
          _buildDrawerItem('Health', Icons.favorite_border, onTap: () => controller.selectCategory('health')),
          _buildDrawerItem('Science', Icons.science, onTap: () => controller.selectCategory('science')),
          _buildDrawerItem('Business', Icons.home_work, onTap: () => controller.selectCategory('business')),
          _buildDrawerItem('Entertainment', Icons.theater_comedy, onTap: () => controller.selectCategory('entertainment')),

          const Divider(height: 1, thickness: 1, color: AppColors.divider),
          
          // --- REGIONAL NEWS SECTION ---
          _buildDrawerSection('REGIONAL NEWS'),
          _buildDrawerItem('Jakarta & West Java', Icons.location_on, color: AppColors.secondary),
          _buildDrawerItem('Central Java & DIY', Icons.location_on, color: AppColors.secondary),
          _buildDrawerItem('East Java & Bali', Icons.location_on, color: AppColors.secondary),
          _buildDrawerItem('North Sumatra', Icons.location_on, color: AppColors.secondary),
          _buildDrawerItem('New Kalimantan', Icons.location_on, color: AppColors.secondary, isNew: true),
          
          const Divider(height: 1, thickness: 1, color: AppColors.divider),
          
          // --- SERVICES SECTION ---
          _buildDrawerSection('SERVICES & ACCOUNT'),
          _buildDrawerItem('Live Broadcast', Icons.live_tv, color: AppColors.error),
          _buildDrawerItem('Premium Subscription', Icons.workspace_premium, color: AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildDrawerSection(String title) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withOpacity(0.3),
        border: Border(
          left: BorderSide(color: AppColors.primary, width: 3),
        ),
      ),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: 12,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildDrawerItem(String title, IconData icon, {VoidCallback? onTap, Color? color, bool isNew = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (color ?? AppColors.primary).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: color ?? AppColors.primary,
            size: 20,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (isNew)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.error, AppColors.error.withOpacity(0.8)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.error.withOpacity(0.3),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Text(
                  'NEW',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
          ],
        ),
        onTap: () {
          Get.back(); // Close drawer after selection
          onTap?.call();
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // --- TOP NAV BAR WIDGETS ---

  Widget _buildCustomAppBar(BuildContext context) {
    // Modern AppBar with Enhanced Styling
    const Color iconColor = AppColors.onPrimary;
    const Color textColor = AppColors.onPrimary;
    const Color bgColor = AppColors.primaryBlue;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // LEFT: Menu Icon & Logo with Better Spacing
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.menu, size: 24, color: AppColors.surface),
                    onPressed: () {
                      _scaffoldKey.currentState?.openDrawer();
                    },
                    padding: EdgeInsets.all(8),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.public,
                    size: 24,
                    color: AppColors.surface,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'IDN NEWS',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        offset: Offset(0, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // RIGHT: Notification, Profile, and Search Icons with Modern Containers
            Row(
              children: [
                // Notification Icon
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.notifications_none, size: 24, color: iconColor),
                    onPressed: () {
                      Get.toNamed(Routes.NOTIFICATION);
                    },
                    padding: EdgeInsets.all(8),
                  ),
                ),
                const SizedBox(width: 8),
                // Profile/Login Icon
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Obx(() => IconButton(
                    icon: Icon(
                      controller.isLoggedIn ? Icons.person : Icons.person_outline,
                      size: 24,
                      color: iconColor
                    ),
                    onPressed: () {
                      if (controller.isLoggedIn) {
                        Get.toNamed(Routes.ACCOUNT_CENTER);
                      } else {
                        Get.toNamed(Routes.AUTH);
                      }
                    },
                    padding: EdgeInsets.all(8),
                  )),
                ),
                const SizedBox(width: 8),
                // Search Icon
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.search, size: 24, color: iconColor),
                    onPressed: () {
                      Get.toNamed(Routes.SEARCH);
                    },
                    padding: EdgeInsets.all(8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    const Color bgColor = AppColors.surface;

    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: bgColor,
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        itemCount: controller.categories.length,
        itemBuilder: (context, index) {
          final category = controller.categories[index];
          return TweenAnimationBuilder(
            duration: Duration(milliseconds: 400 + (index * 100)),
            tween: Tween<double>(begin: 0.0, end: 1.0),
            builder: (context, double value, child) {
              return Transform.scale(
                scale: 0.8 + (0.2 * value),
                child: Opacity(
                  opacity: value,
                  child: Obx(
                    () => CategoryChip(
                      label: category.capitalize ?? category,
                      isSelected: controller.selectedCategory == category,
                      onTap: () => controller.selectCategory(category),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // --- Status Widgets & Search Dialog ---
  
  // Menerima BuildContext sebagai parameter untuk Theme.of()
  Widget _buildErrorWidget(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              'Oops! Failed to Load News',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please check your internet connection or try again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: controller.refreshNews,
              child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // Menerima BuildContext sebagai parameter untuk Theme.of()
  Widget _buildEmptyWidget(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.newspaper, size: 64, color: AppColors.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              'No News Available',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'No news found for this category. Try another.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    final TextEditingController searchController = TextEditingController();
    const Color dialogBg = AppColors.surface;
    const Color fieldBg = AppColors.surfaceVariant;
    const Color primaryColor = AppColors.primary;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: dialogBg,
        title: const Text(
          'Search News',
          style: TextStyle(color: AppColors.onSurface, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: searchController,
          style: const TextStyle(color: AppColors.onSurface),
          decoration: InputDecoration(
            hintText: 'Enter search keyword...',
            hintStyle: const TextStyle(color: AppColors.textHint),
            filled: true,
            fillColor: fieldBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            prefixIcon: const Icon(Icons.search, color: primaryColor),
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              controller.searchNews(value);
              Navigator.of(context).pop();
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: primaryColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: AppColors.onPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              if (searchController.text.isNotEmpty) {
                controller.searchNews(searchController.text);
                Navigator.of(context).pop();
              }
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }
}