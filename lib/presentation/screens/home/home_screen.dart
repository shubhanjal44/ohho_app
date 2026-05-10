import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/app_controllers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../widgets/cards/ohho_cards.dart';
import '../../widgets/common/ohho_widgets.dart';
import '../../../models/models.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final franchiseController = Get.put(FranchiseController());
  final TextEditingController _searchController = TextEditingController();

  late TabController _tabController;

  bool _nearbyOnly = false;
  bool _openNowOnly = false;
  bool _isLocating = false;
  String _locationLabel = 'Nearby filter off';
  String _selectedCuisine = 'All';
  double _minRating = 0;
  double _maxDistanceKm = 10;
  RangeValues _deliveryRange = const RangeValues(15, 60);
  RangeValues _deliveryFeeRange = const RangeValues(0, 100);

List<Franchise> _nearbyFranchises = [
  Franchise(
    id: '1',
    name: 'Burger Hub',
    address: 'Main Street',
    latitude: 28.6139,
    longitude: 77.2090,
    phone: '9876543210',
    isOpen: true,
    imageUrl:
        'https://images.unsplash.com/photo-1568901346375-23c9450c58cd',
    rating: 4.5,
    reviews: 120,
    cuisines: ['Fast Food', 'Burger'],
    minDeliveryTime: 20,
    maxDeliveryTime: 35,
    deliveryFee: 40,
    prepareTimeMultiplier: 1,
  ),

];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleNearbyFilter(bool value) async {
    if (!value) {
      setState(() {
        _nearbyOnly = false;
        _locationLabel = 'Nearby filter off';
      });
      return;
    }

    setState(() {
      _isLocating = true;
      _locationLabel = 'Fetching nearby franchises...';
    });

    try {
      final nearby = await franchiseController.getNearbyFranchises(
        maxDistanceKm: _maxDistanceKm,
      );
      setState(() {
        _nearbyFranchises = nearby;
        _nearbyOnly = true;
        _locationLabel = '${nearby.length} nearby within ${_maxDistanceKm.toStringAsFixed(0)} km';
      });
    } catch (error) {
      setState(() {
        _nearbyOnly = false;
        _locationLabel = 'Location unavailable';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not get location: $error'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  Future<void> _openFilters() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.darkCharcoal,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXL),
        ),
      ),
      builder: (context) {
        final cuisines = _availableCuisines();
        return StatefulBuilder(
          builder: (context, setBottomState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Filters', style: AppTextStyles.heading2),
                      const SizedBox(height: 16),
                      SwitchListTile(
                        value: _openNowOnly,
                        onChanged: (value) {
                          setState(() => _openNowOnly = value);
                          setBottomState(() {});
                        },
                        title: Text('Open now', style: AppTextStyles.bodyLarge),
                        activeColor: AppColors.neonOrange,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Minimum rating: ${_minRating.toStringAsFixed(1)}+',
                        style: AppTextStyles.bodyMedium,
                      ),
                      Slider(
                        min: 0,
                        max: 5,
                        divisions: 10,
                        value: _minRating,
                        activeColor: AppColors.neonOrange,
                        onChanged: (value) {
                          setState(() => _minRating = value);
                          setBottomState(() {});
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Delivery time: ${_deliveryRange.start.round()}-${_deliveryRange.end.round()} mins',
                        style: AppTextStyles.bodyMedium,
                      ),
                      RangeSlider(
                        min: 10,
                        max: 90,
                        divisions: 16,
                        values: _deliveryRange,
                        activeColor: AppColors.neonOrange,
                        onChanged: (value) {
                          setState(() => _deliveryRange = value);
                          setBottomState(() {});
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Delivery fee: Rs ${_deliveryFeeRange.start.round()}-Rs ${_deliveryFeeRange.end.round()}',
                        style: AppTextStyles.bodyMedium,
                      ),
                      RangeSlider(
                        min: 0,
                        max: 150,
                        divisions: 15,
                        values: _deliveryFeeRange,
                        activeColor: AppColors.neonOrange,
                        onChanged: (value) {
                          setState(() => _deliveryFeeRange = value);
                          setBottomState(() {});
                        },
                      ),
                      const SizedBox(height: 8),
                      Text('Cuisine', style: AppTextStyles.bodyLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: cuisines.map((cuisine) {
                          final selected = cuisine == _selectedCuisine;
                          return ChoiceChip(
                            label: Text(cuisine),
                            selected: selected,
                            selectedColor: AppColors.neonOrange,
                            labelStyle: AppTextStyles.bodySmall.copyWith(
                              color: selected
                                  ? AppColors.white
                                  : AppColors.mediumGrey,
                            ),
                            onSelected: (_) {
                              setState(() => _selectedCuisine = cuisine);
                              setBottomState(() {});
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Nearby radius: ${_maxDistanceKm.toStringAsFixed(0)} km',
                        style: AppTextStyles.bodyMedium,
                      ),
                      Slider(
                        min: 2,
                        max: 25,
                        divisions: 23,
                        value: _maxDistanceKm,
                        activeColor: AppColors.neonOrange,
                        onChanged: (value) {
                          setState(() => _maxDistanceKm = value);
                          setBottomState(() {});
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Apply Filters'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<String> _availableCuisines() {
    final cuisines = <String>{'All'};
    for (final franchise in franchiseController.franchises) {
      cuisines.addAll(franchise.cuisines);
    }
    return cuisines.toList()..sort();
  }

  List<Franchise> _filteredFranchises() {
    final base = _nearbyOnly ? _nearbyFranchises : franchiseController.franchises;
    final query = _searchController.text.trim().toLowerCase();

    return base.where((franchise) {
      final matchesSearch = query.isEmpty ||
          franchise.name.toLowerCase().contains(query) ||
          franchise.address.toLowerCase().contains(query) ||
          franchise.cuisines.any((c) => c.toLowerCase().contains(query));

      final matchesOpen = !_openNowOnly || franchise.isOpen;
      final matchesCuisine =
          _selectedCuisine == 'All' || franchise.cuisines.contains(_selectedCuisine);
      final matchesRating = franchise.rating >= _minRating;
      final matchesDeliveryTime =
          franchise.minDeliveryTime >= _deliveryRange.start &&
          franchise.maxDeliveryTime <= _deliveryRange.end;
      final matchesFee =
          franchise.deliveryFee >= _deliveryFeeRange.start &&
          franchise.deliveryFee <= _deliveryFeeRange.end;

      return matchesSearch &&
          matchesOpen &&
          matchesCuisine &&
          matchesRating &&
          matchesDeliveryTime &&
          matchesFee;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        backgroundColor: AppColors.darkCharcoal,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Location',
              style: AppTextStyles.caption.copyWith(color: AppColors.mediumGrey),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(
                  Icons.location_on,
                  color: AppColors.neonOrange,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _locationLabel,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: _isLocating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    _nearbyOnly ? Icons.my_location : Icons.location_searching,
                  ),
            color: AppColors.neonOrange,
            onPressed: _isLocating ? null : () => _toggleNearbyFilter(!_nearbyOnly),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            color: AppColors.neonOrange,
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      style: AppTextStyles.bodyLarge,
                      decoration: InputDecoration(
                        hintText: 'Search food or restaurant',
                        prefixIcon: const Icon(Icons.search),
                        prefixIconColor: AppColors.mediumGrey,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _openFilters,
                    icon: const Icon(Icons.tune),
                    color: AppColors.neonOrange,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/franchise-select'),
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                    gradient: AppColors.cyberpunkGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neonOrange.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -30,
                        top: -30,
                        child: Opacity(
                          opacity: 0.1,
                          child: Icon(
                            Icons.restaurant_menu,
                            size: 200,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Special Offer',
                                  style: AppTextStyles.label.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Get 30% OFF',
                                  style: AppTextStyles.displayMedium.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Order Now',
                                style: AppTextStyles.buttonMedium.copyWith(
                                  color: AppColors.neonOrange,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: TabBar(
                controller: _tabController,
                labelColor: AppColors.neonOrange,
                unselectedLabelColor: AppColors.mediumGrey,
                indicator: UnderlineTabIndicator(
                  borderSide: const BorderSide(
                    color: AppColors.neonOrange,
                    width: 3,
                  ),
                  insets: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                ),
                tabs: const [
                  Tab(child: Text('Near You', style: AppTextStyles.bodyLarge)),
                  Tab(child: Text('Featured', style: AppTextStyles.bodyLarge)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Obx(() {
              if (franchiseController.isLoading.value) {
                return const OhhoLoadingIndicator();
              }

              final franchises = _filteredFranchises();
              if (franchises.isEmpty) {
                return OhhoEmptyState(
                  icon: Icons.storefront_outlined,
                  title: 'No matches found',
                  subtitle: 'Adjust search or filters to see franchises',
                );
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: franchises.length,
                  itemBuilder: (context, index) {
                    final franchise = franchises[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: FranchiseCard(
                        imageUrl: franchise.imageUrl,
                        name: franchise.name,
                        address: franchise.address,
                        rating: franchise.rating,
                        minTime: '${franchise.minDeliveryTime}',
                        maxTime: '${franchise.maxDeliveryTime}',
                        isOpen: franchise.isOpen,
                        onTap: () {
                          franchiseController.selectFranchise(franchise);
                          Navigator.pushNamed(
                            context,
                            '/menu',
                            arguments: franchise,
                          );
                        },
                      ),
                    );
                  },
                ),
              );
            }),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
